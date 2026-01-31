defmodule NostrBot.NewsDigest.Tools.HistoryTools do
  @moduledoc """
  LangChain tools for querying historical digest data.

  These tools allow the LLM to access past summaries and compare trends.
  """

  alias LangChain.Function
  alias LangChain.FunctionParam
  alias NostrBot.NewsDigest

  @doc """
  Returns all history tools as a list of LangChain Functions.
  """
  def all_tools do
    [
      get_recent_digests_tool(),
      get_recent_hourly_tool(),
      get_recent_daily_tool()
    ]
  end

  @doc """
  Tool for fetching recent five-minute digests.
  """
  def get_recent_digests_tool do
    Function.new!(%{
      name: "get_recent_digests",
      description:
        "Get summaries from recent five-minute digests. Use to see what was happening in previous intervals.",
      parameters: [
        FunctionParam.new!(%{
          name: "count",
          type: :integer,
          required: false,
          description: "Number of recent digests to return (default 6)"
        })
      ],
      function: &execute_get_recent_digests/2
    })
  end

  defp execute_get_recent_digests(args, _context) do
    count = args["count"] || 6

    digests = NewsDigest.recent_five_min_digests(count)

    result =
      Enum.map(digests, fn d ->
        %{
          id: d.id,
          period_start: DateTime.to_iso8601(d.period_start),
          period_end: DateTime.to_iso8601(d.period_end),
          summary: d.summary,
          metadata: d.metadata
        }
      end)

    {:ok, JSON.encode!(result)}
  end

  @doc """
  Tool for fetching recent hourly summaries.
  """
  def get_recent_hourly_tool do
    Function.new!(%{
      name: "get_recent_hourly",
      description:
        "Get recent hourly summaries. Use to understand trends over the past few hours.",
      parameters: [
        FunctionParam.new!(%{
          name: "count",
          type: :integer,
          required: false,
          description: "Number of recent hourly summaries to return (default 3)"
        })
      ],
      function: &execute_get_recent_hourly/2
    })
  end

  defp execute_get_recent_hourly(args, _context) do
    count = args["count"] || 3

    summaries = NewsDigest.recent_hourly_summaries(count)

    result =
      Enum.map(summaries, fn s ->
        %{
          id: s.id,
          period_start: DateTime.to_iso8601(s.period_start),
          period_end: DateTime.to_iso8601(s.period_end),
          summary: s.summary,
          metadata: s.metadata
        }
      end)

    {:ok, JSON.encode!(result)}
  end

  @doc """
  Tool for fetching recent daily summaries.
  """
  def get_recent_daily_tool do
    Function.new!(%{
      name: "get_recent_daily",
      description: "Get recent daily summaries. Use to understand trends over the past few days.",
      parameters: [
        FunctionParam.new!(%{
          name: "count",
          type: :integer,
          required: false,
          description: "Number of recent daily summaries to return (default 4)"
        })
      ],
      function: &execute_get_recent_daily/2
    })
  end

  defp execute_get_recent_daily(args, _context) do
    count = args["count"] || 4

    summaries = NewsDigest.recent_daily_summaries(count)

    result =
      Enum.map(summaries, fn s ->
        %{
          id: s.id,
          period_start: DateTime.to_iso8601(s.period_start),
          period_end: DateTime.to_iso8601(s.period_end),
          summary: s.summary,
          metadata: s.metadata
        }
      end)

    {:ok, JSON.encode!(result)}
  end
end
