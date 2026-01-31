defmodule NostrBot.NewsDigest.Workers.HourlyWorker do
  @moduledoc """
  Oban worker that runs at the top of each hour to create hourly summaries.

  Flow:
  1. Validate selected account exists and is claimed
  2. Fetch the 12 five-minute digests from the past hour
  3. Create hourly summary record with status :analyzing
  4. Run LLM analysis
  5. Store summary and tool calls
  6. Update status to :complete (or :failed)
  7. Broadcast completion
  """
  use Oban.Worker, queue: :news_digest

  require Logger

  alias NostrBot.NewsDigest
  alias NostrBot.NewsDigest.Analyzer
  alias NostrBot.NewsDigest.Broadcaster

  @impl Oban.Worker
  def perform(_job) do
    case NewsDigest.validate_selected_account() do
      {:ok, account} ->
        run_summary(account)

      {:error, :no_account_selected} ->
        Logger.info("No account selected for hourly summary, skipping")
        :ok

      {:error, :account_not_claimed} ->
        Logger.warning("Selected account not claimed, clearing setting and skipping")
        NewsDigest.clear_selected_account()
        :ok
    end
  end

  @impl Oban.Worker
  def timeout(_job), do: :timer.minutes(5)

  defp run_summary(account) do
    now = DateTime.utc_now(:second)
    # Round down to the start of current hour
    period_end = %{now | minute: 0, second: 0}
    period_start = DateTime.add(period_end, -1, :hour)

    # Get five-minute digests from the past hour
    digests = NewsDigest.five_min_digests_in_range(period_start, period_end)

    if Enum.empty?(digests) do
      Logger.info("No five-minute digests found for hourly summary, skipping")
      :ok
    else
      # Create summary record
      {:ok, summary} =
        NewsDigest.create_hourly_summary(%{
          period_start: period_start,
          period_end: period_end,
          status: :analyzing,
          source_digest_ids: Enum.map(digests, & &1.id)
        })

      Broadcaster.broadcast_started(:hourly, summary.id)

      # Get context from past hourly summaries
      past_hourly = NewsDigest.recent_hourly_summaries(NewsDigest.hourly_context())

      # Run analysis
      case Analyzer.analyze_hourly(digests, past_hourly, account, summary.id) do
        {:ok, summary_text, tool_calls} ->
          {:ok, _summary} =
            NewsDigest.update_hourly_summary(summary, %{
              summary: summary_text,
              tool_calls: format_tool_calls(tool_calls),
              status: :complete,
              metadata: build_metadata(digests)
            })

          Broadcaster.broadcast_complete(:hourly, summary.id, :complete)
          Logger.info("Hourly summary #{summary.id} completed")
          :ok

        {:error, reason} ->
          {:ok, _summary} =
            NewsDigest.update_hourly_summary(summary, %{
              status: :failed,
              error: inspect(reason)
            })

          Broadcaster.broadcast_complete(:hourly, summary.id, :failed)
          Logger.error("Hourly summary #{summary.id} failed: #{inspect(reason)}")
          {:error, reason}
      end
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

  defp build_metadata(digests) do
    digest_count = length(digests)
    complete_count = Enum.count(digests, &(&1.status == :complete))
    failed_count = Enum.count(digests, &(&1.status == :failed))

    %{
      "digest_count" => digest_count,
      "complete_count" => complete_count,
      "failed_count" => failed_count,
      "coverage" => if(digest_count > 0, do: complete_count / 12 * 100, else: 0)
    }
  end
end
