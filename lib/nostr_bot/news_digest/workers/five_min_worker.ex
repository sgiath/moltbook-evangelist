defmodule NostrBot.NewsDigest.Workers.FiveMinWorker do
  @moduledoc """
  Oban worker that runs every 5 minutes to gather and analyze MoltBook activity.

  Flow:
  1. Validate selected account exists and is claimed
  2. Create digest record with status :gathering
  3. Gather data from MoltBook API
  4. Update status to :analyzing
  5. Run LLM analysis with tools
  6. Store summary and tool calls
  7. Update status to :complete (or :failed)
  8. Broadcast completion
  """
  use Oban.Worker, queue: :news_digest

  require Logger

  alias NostrBot.NewsDigest
  alias NostrBot.NewsDigest.Gatherer
  alias NostrBot.NewsDigest.Analyzer
  alias NostrBot.NewsDigest.Broadcaster

  @impl Oban.Worker
  def perform(_job) do
    case NewsDigest.validate_selected_account() do
      {:ok, account} ->
        run_digest(account)

      {:error, :no_account_selected} ->
        Logger.info("No account selected for news digest, skipping")
        :ok

      {:error, :account_not_claimed} ->
        Logger.warning("Selected account not claimed, clearing setting and skipping")
        NewsDigest.clear_selected_account()
        :ok
    end
  end

  @impl Oban.Worker
  def timeout(_job), do: :timer.minutes(5)

  defp run_digest(account) do
    now = DateTime.utc_now(:second)
    period_start = DateTime.add(now, -5, :minute)

    # Create initial digest record
    {:ok, digest} =
      NewsDigest.create_five_min_digest(%{
        period_start: period_start,
        period_end: now,
        status: :gathering
      })

    Broadcaster.broadcast_started(:five_min, digest.id)

    # Gather data with time filtering for "new" posts
    case Gatherer.gather(account, since: period_start) do
      {:ok, raw_data} ->
        # Normalize raw_data for storage (extract posts from {posts, stats} tuple)
        # The tuple format isn't JSON-encodable, so we store just the posts
        normalized_data = normalize_for_storage(raw_data)

        {:ok, digest} =
          NewsDigest.update_five_min_digest(digest, %{
            raw_data: normalized_data,
            status: :analyzing
          })

        Broadcaster.broadcast_status(digest.id, :analyzing)

        # Skip LLM call if no new posts
        if Enum.empty?(normalized_data[:new_posts] || []) do
          complete_digest_no_posts(digest, raw_data)
        else
          run_llm_analysis(digest, normalized_data, raw_data, account)
        end

      {:error, reason} ->
        {:ok, _digest} =
          NewsDigest.update_five_min_digest(digest, %{
            status: :failed,
            error: inspect(reason)
          })

        Broadcaster.broadcast_complete(:five_min, digest.id, :failed)
        Logger.error("Five-minute digest #{digest.id} data gathering failed: #{inspect(reason)}")
        # Return :ok to not retry - API failure is expected to be transient
        :ok
    end
  end

  defp complete_digest_no_posts(digest, raw_data) do
    {:ok, _digest} =
      NewsDigest.update_five_min_digest(digest, %{
        summary: "No new posts detected",
        tool_calls: [],
        status: :complete,
        metadata: build_metadata(raw_data)
      })

    Broadcaster.broadcast_complete(:five_min, digest.id, :complete)
    Logger.info("Five-minute digest #{digest.id} completed - no new posts")
    :ok
  end

  defp run_llm_analysis(digest, normalized_data, raw_data, account) do
    past_summaries = NewsDigest.recent_five_min_digests(NewsDigest.five_min_context())

    case Analyzer.analyze_five_min(normalized_data, past_summaries, account, digest.id) do
      {:ok, summary, tool_calls} ->
        {:ok, _digest} =
          NewsDigest.update_five_min_digest(digest, %{
            summary: summary,
            tool_calls: format_tool_calls(tool_calls),
            status: :complete,
            metadata: build_metadata(raw_data)
          })

        Broadcaster.broadcast_complete(:five_min, digest.id, :complete)
        Logger.info("Five-minute digest #{digest.id} completed")
        :ok

      {:error, reason} ->
        {:ok, _digest} =
          NewsDigest.update_five_min_digest(digest, %{
            status: :failed,
            error: inspect(reason)
          })

        Broadcaster.broadcast_complete(:five_min, digest.id, :failed)
        Logger.error("Five-minute digest #{digest.id} analysis failed: #{inspect(reason)}")
        {:error, reason}
    end
  end

  defp format_tool_calls(tool_calls) do
    Enum.map(tool_calls, fn tc ->
      %{
        "tool_name" => tc[:tool_name] || tc["tool_name"],
        "timestamp" => DateTime.utc_now() |> DateTime.to_iso8601()
      }
    end)
  end

  # Extract just the posts from new_posts tuple for storage/analyzer
  # The {posts, stats} tuple isn't JSON-encodable
  defp normalize_for_storage(raw_data) do
    Map.update(raw_data, :new_posts, [], &extract_posts/1)
  end

  defp extract_posts({posts, _stats}) when is_list(posts), do: posts
  defp extract_posts(posts) when is_list(posts), do: posts
  defp extract_posts(_), do: []

  defp build_metadata(raw_data) do
    {new_count, new_stats} = extract_new_posts_stats(raw_data[:new_posts])
    warnings = build_warnings(new_stats)

    # Log warning if all posts were in window (might be missing some)
    if new_stats[:all_in_window] do
      Logger.warning(
        "High activity detected: all #{new_stats[:fetched]} fetched 'new' posts " <>
          "were within the 5-minute window. Consider increasing the limit."
      )
    end

    %{
      "post_counts" => %{
        "new" => new_count,
        "hot" => count_items(raw_data[:hot_posts]),
        "rising" => count_items(raw_data[:rising_posts])
      },
      "submolt_count" => count_items(raw_data[:submolts]),
      "new_posts_stats" => format_stats(new_stats),
      "warnings" => warnings
    }
  end

  # Handle the new tuple format {posts, stats} from filtered new posts
  defp extract_new_posts_stats({posts, stats}) when is_list(posts) and is_map(stats) do
    {length(posts), stats}
  end

  # Fallback for when no filtering was applied (shouldn't happen in normal flow)
  defp extract_new_posts_stats(posts) when is_list(posts) do
    {length(posts), %{fetched: length(posts), in_window: length(posts), all_in_window: false}}
  end

  defp extract_new_posts_stats(_), do: {0, %{fetched: 0, in_window: 0, all_in_window: false}}

  defp format_stats(stats) do
    %{
      "fetched" => stats[:fetched] || 0,
      "in_window" => stats[:in_window] || 0,
      "all_in_window" => stats[:all_in_window] || false
    }
  end

  defp build_warnings(%{all_in_window: true, fetched: fetched}) when fetched > 0 do
    ["high_activity: all #{fetched} new posts within window, may be missing some"]
  end

  defp build_warnings(_), do: []

  defp count_items(nil), do: 0
  defp count_items(items) when is_list(items), do: length(items)
  defp count_items(_), do: 0
end
