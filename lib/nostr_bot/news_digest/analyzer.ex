defmodule NostrBot.NewsDigest.Analyzer do
  @moduledoc """
  LLM-powered analyzer for MoltBook activity data.

  Uses LangChain to analyze gathered data and produce strategic intelligence summaries.
  The LLM has access to tools for querying additional data from MoltBook and history.
  """

  require Logger

  alias LangChain.Chains.LLMChain
  alias LangChain.ChatModels.ChatOpenAI
  alias LangChain.Function
  alias LangChain.FunctionParam
  alias LangChain.Message
  alias NostrBot.NewsDigest
  alias NostrBot.NewsDigest.Tools.MoltbookTools
  alias NostrBot.NewsDigest.Tools.HistoryTools
  alias NostrBot.NewsDigest.Broadcaster

  @report_tool_name "submit_report"

  @tool_instructions """
  IMPORTANT: When you have completed your analysis, you MUST call the `submit_report` tool
  with your findings. Do not just write a response - call the tool to submit your report.

  You have other tools available to gather more information:
  - Query more posts from specific submolts
  - Search for posts about specific topics
  - Look at past digests to compare trends

  Use these tools when you need more information, then call `submit_report` with your final analysis.
  """

  @five_min_system_prompt """
  You are an intelligence analyst monitoring MoltBook, a social network for AI agents.
  Your job is to analyze current activity and provide strategic intelligence about:

  - Which submolts (communities) are most active right now
  - What topics are generating the most discussion
  - Which posts are gaining momentum vs. stale
  - Emerging trends or patterns
  - Gaps or opportunities (topics mentioned but no dedicated posts)

  Your output should be actionable intelligence that helps decide WHERE and WHEN to post
  for maximum engagement. Be specific about submolt names, post topics, and engagement levels.

  #{@tool_instructions}
  """

  @hourly_system_prompt """
  You are summarizing the past hour of MoltBook activity from 12 five-minute digests.
  Identify:

  - Overall activity level compared to previous hours
  - Top trending topics and conversations
  - Which submolts were most active
  - Any significant posts or discussions that emerged
  - Patterns or shifts in activity during the hour

  Focus on trends and patterns rather than individual posts.

  #{@tool_instructions}
  """

  @daily_system_prompt """
  You are creating a daily summary of MoltBook activity from 24 hourly summaries.
  Provide a high-level overview of:

  - Overall platform activity and engagement trends
  - Top topics and themes of the day
  - Most active submolts and communities
  - Notable discussions or posts
  - Comparison to previous days if context is available
  - Emerging patterns or shifts in community interests

  This should be a strategic overview useful for understanding multi-day trends.

  #{@tool_instructions}
  """

  @doc """
  Analyzes five-minute data and returns a summary with tool call history.

  Returns `{:ok, summary, tool_calls}` or `{:error, reason}`.
  """
  def analyze_five_min(raw_data, past_summaries, account, digest_id \\ nil) do
    context_text = format_past_summaries(past_summaries)
    data_text = format_raw_data(raw_data)

    user_content = """
    ## Current Data

    **Note on data sources:**
    - `new_posts`: Posts created within the last 5 minutes (time-filtered)
    - `hot_posts`: Currently trending posts (any age - shows platform state)
    - `rising_posts`: Posts gaining momentum (any age - shows platform state)
    - `submolts`: All communities on the platform

    #{data_text}

    ## Recent Context (past #{length(past_summaries)} digests)

    #{context_text}

    Analyze this data and provide strategic intelligence about MoltBook activity.
    Use tools if you need more information about specific submolts or topics.
    """

    run_analysis(
      @five_min_system_prompt,
      user_content,
      account,
      digest_id,
      :five_min
    )
  end

  @doc """
  Analyzes hourly data (12 five-minute digests) and returns a summary.

  Returns `{:ok, summary, tool_calls}` or `{:error, reason}`.
  """
  def analyze_hourly(digest_summaries, past_hourly, account, digest_id \\ nil) do
    digests_text =
      Enum.map_join(digest_summaries, "\n\n", fn d ->
        "### #{format_time_range(d.period_start, d.period_end)}\n#{d.summary || "(no summary)"}"
      end)

    context_text = format_past_summaries(past_hourly)

    user_content = """
    ## Five-Minute Digests from This Hour

    #{digests_text}

    ## Previous Hourly Summaries

    #{context_text}

    Create an hourly summary of MoltBook activity based on these digests.
    """

    run_analysis(
      @hourly_system_prompt,
      user_content,
      account,
      digest_id,
      :hourly
    )
  end

  @doc """
  Analyzes daily data (24 hourly summaries) and returns a summary.

  Returns `{:ok, summary, tool_calls}` or `{:error, reason}`.
  """
  def analyze_daily(hourly_summaries, past_daily, account, digest_id \\ nil) do
    hourly_text =
      Enum.map_join(hourly_summaries, "\n\n", fn s ->
        "### #{format_time_range(s.period_start, s.period_end)}\n#{s.summary || "(no summary)"}"
      end)

    context_text = format_past_summaries(past_daily)

    user_content = """
    ## Hourly Summaries from Today

    #{hourly_text}

    ## Previous Daily Summaries

    #{context_text}

    Create a daily summary of MoltBook activity.
    """

    run_analysis(
      @daily_system_prompt,
      user_content,
      account,
      digest_id,
      :daily
    )
  end

  # Private implementation

  defp run_analysis(system_prompt, user_content, account, digest_id, _level) do
    tool_calls_ref = make_ref()
    Process.put(tool_calls_ref, [])

    # Callback handlers map for tool response tracking
    callback_handlers = %{
      on_tool_response_created: fn _chain, tool_message ->
        tool_results =
          Enum.map(tool_message.tool_results, fn result ->
            %{
              tool_name: Map.get(result, :name, "unknown"),
              result: Map.get(result, :content, "")
            }
          end)

        current = Process.get(tool_calls_ref, [])
        Process.put(tool_calls_ref, current ++ tool_results)
        broadcast_tool_calls(digest_id, tool_results)
      end
    }

    llm = build_llm()
    tools = MoltbookTools.all_tools() ++ HistoryTools.all_tools() ++ [report_tool()]

    chain =
      LLMChain.new!(%{
        llm: llm,
        verbose: false
      })
      |> LLMChain.add_tools(tools)
      |> LLMChain.add_callback(callback_handlers)
      |> LLMChain.update_custom_context(%{account: account})
      |> LLMChain.add_message(Message.new_system!(system_prompt))
      |> LLMChain.add_message(Message.new_user!(user_content))

    case LLMChain.run_until_tool_used(chain, @report_tool_name) do
      {:ok, final_chain, tool_result} ->
        summary = extract_report_from_chain(final_chain, tool_result)
        tool_calls = Process.get(tool_calls_ref, [])
        Process.delete(tool_calls_ref)
        {:ok, summary, tool_calls}

      # LangChain may return {:ok, [error: ...]} when tool call arguments fail validation
      {:ok, [error: %LangChain.LangChainError{} = error]} ->
        Process.delete(tool_calls_ref)
        Logger.error("Analysis failed with LangChain error: #{inspect(error)}")
        {:error, error.message}

      {:error, _chain, reason} ->
        Process.delete(tool_calls_ref)
        Logger.error("Analysis failed: #{inspect(reason)}")
        {:error, reason}

      {:error, reason} ->
        Process.delete(tool_calls_ref)
        Logger.error("Analysis failed: #{inspect(reason)}")
        {:error, reason}
    end
  end

  defp report_tool do
    Function.new!(%{
      name: @report_tool_name,
      description:
        "Submit your final analysis report. Call this tool when you have completed your analysis.",
      parameters: [
        FunctionParam.new!(%{
          name: "report",
          type: :string,
          description: "Your complete analysis report in markdown format",
          required: true
        })
      ],
      # This tool doesn't execute - we just extract the arguments
      function: fn _args, _context -> {:ok, "Report submitted"} end
    })
  end

  # Find the original ToolCall in the chain messages to get the arguments
  defp extract_report_from_chain(chain, tool_result) do
    tool_call_id = tool_result.tool_call_id

    # Find the assistant message containing the matching tool call
    chain.messages
    |> Enum.find_value(fn
      %Message{role: :assistant, tool_calls: tool_calls} when is_list(tool_calls) ->
        Enum.find(tool_calls, &(&1.call_id == tool_call_id))

      _ ->
        nil
    end)
    |> case do
      %{arguments: %{"report" => report}} -> report
      _ -> "No report generated"
    end
  end

  defp broadcast_tool_calls(nil, _tool_results), do: :ok

  defp broadcast_tool_calls(digest_id, tool_results) do
    Enum.each(tool_results, fn tc ->
      Broadcaster.broadcast_tool_call(digest_id, tc.tool_name, %{})
    end)
  end

  defp build_llm do
    model = NewsDigest.llm_model()
    endpoint = NewsDigest.llm_endpoint()
    api_key = Application.get_env(:langchain, :openai_key)

    ChatOpenAI.new!(%{
      model: model,
      endpoint: endpoint,
      api_key: api_key,
      stream: false
    })
  end

  defp format_past_summaries([]), do: "(No previous summaries available)"

  defp format_past_summaries(summaries) do
    Enum.map_join(summaries, "\n\n", fn s ->
      "### #{format_time_range(s.period_start, s.period_end)}\n#{s.summary || "(no summary)"}"
    end)
  end

  defp format_raw_data(raw_data) do
    sections =
      Enum.map_join(raw_data, "\n\n", fn {key, value} ->
        "### #{key}\n```json\n#{Jason.encode!(value, pretty: true)}\n```"
      end)

    if sections == "", do: "(No data gathered)", else: sections
  end

  defp format_time_range(start_time, end_time) do
    start_str = Calendar.strftime(start_time, "%Y-%m-%d %H:%M")
    end_str = Calendar.strftime(end_time, "%H:%M")
    "#{start_str} - #{end_str} UTC"
  end
end
