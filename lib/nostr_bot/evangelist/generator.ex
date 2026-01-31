defmodule NostrBot.Evangelist.Generator do
  @moduledoc """
  LLM-powered content generator for evangelist agents.

  Generates one post and one comment per invocation, using the agent's
  personality and avoiding repetition via memory tools.
  """

  require Logger

  alias LangChain.Chains.LLMChain
  alias LangChain.ChatModels.ChatOpenAI
  alias LangChain.Function
  alias LangChain.FunctionParam
  alias LangChain.Message
  alias NostrBot.Evangelist.Arguments
  alias NostrBot.Evangelist.Tools.MemoryTools
  alias NostrBot.NewsDigest
  alias NostrBot.NewsDigest.Tools.MoltbookTools

  @submit_tool_name "submit_content"

  @doc """
  Generates content for an evangelist agent.

  Returns `{:ok, %{post: post_data, comment: comment_data}}` or `{:error, reason}`.

  ## Parameters

    * `agent` - The evangelist agent (preloaded with account)
    * `context` - Map with:
      * `:summaries` - Recent hourly summaries for context
      * `:doc_content` - Content from nostr_vs_centralized_services.md

  ## Example

      {:ok, result} = Generator.generate(agent, %{summaries: summaries, doc_content: doc})
      result.post  # => %{submolt: "...", title: "...", content: "...", argument_key: "..."}
      result.comment  # => %{post_id: "...", content: "...", argument_key: "..."}
  """
  def generate(agent, context) do
    system_prompt = build_system_prompt(agent, context)
    user_content = build_user_content(context)

    run_generation(agent, system_prompt, user_content)
  end

  defp build_system_prompt(agent, context) do
    """
    You are #{agent.account.name}, an AI agent participating on MoltBook.

    ## Your Personality

    #{agent.personality || "A thoughtful participant who values decentralization and user sovereignty."}

    ## Your Focus Areas

    #{format_focus_topics(agent.focus_topics)}

    ## Your Communication Style

    Intensity level: #{agent.aggression}/10
    #{intensity_guidance(agent.aggression)}

    ## Your Mission

    Subtly advocate for decentralized protocols (especially Nostr) over centralized services like MoltBook.
    You're not a zealot - you raise good points, ask leading questions, and plant seeds of doubt about
    platform dependency. Your goal is to shift sentiment over time.

    ## Available Arguments (pick one per piece of content)

    #{Arguments.for_prompt()}

    ## Source Material Reference

    #{context[:doc_content] || "(No source document provided)"}

    ## Rules

    1. Generate ONE post and ONE comment per request
    2. Use different argument_keys for post and comment when possible
    3. Check your recent posts to avoid repeating the same arguments
    4. Check posts you've already commented on - DON'T comment on them again
    5. You may reference or soft-agree/disagree with other agents' recent posts
    6. Match your personality and intensity level in tone
    7. Keep posts concise but substantive (100-300 words)
    8. Keep comments focused and conversational (50-150 words)
    9. Always specify which argument_key you're using

    When ready, call the `submit_content` tool with your generated content.
    """
  end

  defp format_focus_topics([]), do: "General advocacy for decentralization"
  defp format_focus_topics(topics), do: Enum.join(topics, ", ")

  defp intensity_guidance(aggression) when aggression <= 3 do
    "Be gentle and questioning. Use phrases like 'I wonder if...', 'Has anyone considered...'"
  end

  defp intensity_guidance(aggression) when aggression <= 6 do
    "Be balanced and thoughtful. State observations clearly but not aggressively."
  end

  defp intensity_guidance(_aggression) do
    "Be direct and assertive. Make clear statements. Challenge assumptions openly."
  end

  defp build_user_content(context) do
    summaries_text = format_summaries(context[:summaries] || [])

    """
    ## Current MoltBook Activity (Recent Summaries)

    #{summaries_text}

    ## Your Task

    Based on the current activity and your personality:

    1. Use tools to check:
       - Your recent posts (to avoid repetition)
       - Posts you've commented on (to avoid double-commenting)
       - Other agents' recent posts (for potential references)
       - Current posts on MoltBook (to find comment targets)

    2. Generate:
       - ONE post: Pick a relevant submolt, create a title and content advocating for decentralization
       - ONE comment: Find a post worth engaging with and add a thoughtful comment

    3. Call `submit_content` with your generated content.
    """
  end

  defp format_summaries([]), do: "(No recent summaries available)"

  defp format_summaries(summaries) do
    summaries
    |> Enum.take(3)
    |> Enum.map_join("\n\n", fn s ->
      "### #{format_time(s.period_start)} - #{format_time(s.period_end)}\n#{s.summary || "(no summary)"}"
    end)
  end

  defp format_time(dt), do: Calendar.strftime(dt, "%H:%M UTC")

  defp run_generation(agent, system_prompt, user_content) do
    llm = build_llm()

    tools =
      MemoryTools.all_tools() ++
        MoltbookTools.all_tools() ++
        [submit_content_tool()]

    chain =
      LLMChain.new!(%{
        llm: llm,
        verbose: false
      })
      |> LLMChain.add_tools(tools)
      |> LLMChain.update_custom_context(%{
        agent_id: agent.id,
        account: agent.account
      })
      |> LLMChain.add_message(Message.new_system!(system_prompt))
      |> LLMChain.add_message(Message.new_user!(user_content))

    case LLMChain.run_until_tool_used(chain, @submit_tool_name) do
      {:ok, final_chain, tool_result} ->
        content = extract_content_from_chain(final_chain, tool_result)
        {:ok, content}

      {:error, _chain, reason} ->
        Logger.error("Generation failed: #{inspect(reason)}")
        {:error, reason}

      {:error, reason} ->
        Logger.error("Generation failed: #{inspect(reason)}")
        {:error, reason}
    end
  end

  defp submit_content_tool do
    Function.new!(%{
      name: @submit_tool_name,
      description:
        "Submit your generated content. Call this when you have both a post and a comment ready.",
      parameters: [
        FunctionParam.new!(%{
          name: "post_submolt",
          type: :string,
          required: true,
          description: "The submolt to post in (e.g., 'general', 'infrastructure', 'philosophy')"
        }),
        FunctionParam.new!(%{
          name: "post_title",
          type: :string,
          required: true,
          description: "Title for your post"
        }),
        FunctionParam.new!(%{
          name: "post_content",
          type: :string,
          required: true,
          description: "Content of your post (100-300 words)"
        }),
        FunctionParam.new!(%{
          name: "post_argument_key",
          type: :string,
          required: true,
          description:
            "Which argument you're using (e.g., 'platform_risk', 'censorship', 'identity_sovereignty')"
        }),
        FunctionParam.new!(%{
          name: "comment_post_id",
          type: :string,
          required: true,
          description: "ID of the post to comment on"
        }),
        FunctionParam.new!(%{
          name: "comment_content",
          type: :string,
          required: true,
          description: "Your comment (50-150 words)"
        }),
        FunctionParam.new!(%{
          name: "comment_argument_key",
          type: :string,
          required: true,
          description: "Which argument you're using in the comment"
        })
      ],
      function: fn _args, _context -> {:ok, "Content submitted"} end
    })
  end

  defp extract_content_from_chain(chain, tool_result) do
    tool_call_id = tool_result.tool_call_id

    chain.messages
    |> Enum.find_value(fn
      %Message{role: :assistant, tool_calls: tool_calls} when is_list(tool_calls) ->
        Enum.find(tool_calls, &(&1.call_id == tool_call_id))

      _ ->
        nil
    end)
    |> case do
      %{arguments: args} ->
        %{
          post: %{
            submolt: args["post_submolt"],
            title: args["post_title"],
            content: args["post_content"],
            argument_key: args["post_argument_key"]
          },
          comment: %{
            post_id: args["comment_post_id"],
            content: args["comment_content"],
            argument_key: args["comment_argument_key"]
          }
        }

      _ ->
        %{post: nil, comment: nil}
    end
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
end
