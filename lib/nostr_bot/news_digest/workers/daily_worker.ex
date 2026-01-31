defmodule NostrBot.NewsDigest.Workers.DailyWorker do
  @moduledoc """
  Oban worker that runs at midnight UTC to create daily summaries.

  Flow:
  1. Validate selected account exists and is claimed
  2. Fetch the 24 hourly summaries from the past day
  3. Create daily summary record with status :analyzing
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
        Logger.info("No account selected for daily summary, skipping")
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
    # Round down to midnight UTC
    period_end = %{now | hour: 0, minute: 0, second: 0}
    period_start = DateTime.add(period_end, -1, :day)

    # Get hourly summaries from the past day
    hourly_summaries = NewsDigest.hourly_summaries_in_range(period_start, period_end)

    if Enum.empty?(hourly_summaries) do
      Logger.info("No hourly summaries found for daily summary, skipping")
      :ok
    else
      # Create summary record
      {:ok, summary} =
        NewsDigest.create_daily_summary(%{
          period_start: period_start,
          period_end: period_end,
          status: :analyzing,
          source_summary_ids: Enum.map(hourly_summaries, & &1.id)
        })

      Broadcaster.broadcast_started(:daily, summary.id)

      # Get context from past daily summaries
      past_daily = NewsDigest.recent_daily_summaries(NewsDigest.daily_context())

      # Run analysis
      case Analyzer.analyze_daily(hourly_summaries, past_daily, account, summary.id) do
        {:ok, summary_text, tool_calls} ->
          {:ok, _summary} =
            NewsDigest.update_daily_summary(summary, %{
              summary: summary_text,
              tool_calls: format_tool_calls(tool_calls),
              status: :complete,
              metadata: build_metadata(hourly_summaries)
            })

          Broadcaster.broadcast_complete(:daily, summary.id, :complete)
          Logger.info("Daily summary #{summary.id} completed")
          :ok

        {:error, reason} ->
          {:ok, _summary} =
            NewsDigest.update_daily_summary(summary, %{
              status: :failed,
              error: inspect(reason)
            })

          Broadcaster.broadcast_complete(:daily, summary.id, :failed)
          Logger.error("Daily summary #{summary.id} failed: #{inspect(reason)}")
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

  defp build_metadata(hourly_summaries) do
    hourly_count = length(hourly_summaries)
    complete_count = Enum.count(hourly_summaries, &(&1.status == :complete))
    failed_count = Enum.count(hourly_summaries, &(&1.status == :failed))

    %{
      "hourly_count" => hourly_count,
      "complete_count" => complete_count,
      "failed_count" => failed_count,
      "coverage" => if(hourly_count > 0, do: complete_count / 24 * 100, else: 0)
    }
  end
end
