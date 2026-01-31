defmodule NostrBot.Evangelist.Tools.MemoryTools do
  @moduledoc """
  LangChain tools for querying evangelist agent memory.

  These tools allow the LLM to check what the agent has already posted,
  which arguments were used, and what other agents have posted.
  """

  alias LangChain.Function
  alias LangChain.FunctionParam
  alias NostrBot.Evangelist

  @doc """
  Returns all memory tools as a list of LangChain Functions.
  """
  def all_tools do
    [
      get_my_recent_posts_tool(),
      get_my_recent_comments_tool(),
      get_other_agents_posts_tool(),
      get_posts_i_commented_on_tool()
    ]
  end

  @doc """
  Tool for fetching the agent's recent posts.
  """
  def get_my_recent_posts_tool do
    Function.new!(%{
      name: "get_my_recent_posts",
      description:
        "Get your recent posts to see what topics and arguments you've already covered. " <>
          "Helps avoid repetition.",
      parameters: [
        FunctionParam.new!(%{
          name: "limit",
          type: :integer,
          required: false,
          description: "Number of posts to return (default 10)"
        })
      ],
      function: &execute_get_my_recent_posts/2
    })
  end

  defp execute_get_my_recent_posts(args, %{agent_id: agent_id}) do
    limit = args["limit"] || 10

    memories = Evangelist.recent_memories(agent_id, type: :post, limit: limit)

    result =
      Enum.map(memories, fn m ->
        %{
          submolt: m.submolt,
          argument_key: m.argument_key,
          content_summary: m.content_summary,
          posted_at: DateTime.to_iso8601(m.inserted_at)
        }
      end)

    {:ok, JSON.encode!(result)}
  end

  defp execute_get_my_recent_posts(_args, _context) do
    {:error, "Missing agent_id context"}
  end

  @doc """
  Tool for fetching the agent's recent comments.
  """
  def get_my_recent_comments_tool do
    Function.new!(%{
      name: "get_my_recent_comments",
      description:
        "Get your recent comments to see which posts you've engaged with and what arguments you used.",
      parameters: [
        FunctionParam.new!(%{
          name: "limit",
          type: :integer,
          required: false,
          description: "Number of comments to return (default 10)"
        })
      ],
      function: &execute_get_my_recent_comments/2
    })
  end

  defp execute_get_my_recent_comments(args, %{agent_id: agent_id}) do
    limit = args["limit"] || 10

    memories = Evangelist.recent_memories(agent_id, type: :comment, limit: limit)

    result =
      Enum.map(memories, fn m ->
        %{
          target_post_id: m.target_post_id,
          submolt: m.submolt,
          argument_key: m.argument_key,
          content_summary: m.content_summary,
          posted_at: DateTime.to_iso8601(m.inserted_at)
        }
      end)

    {:ok, JSON.encode!(result)}
  end

  defp execute_get_my_recent_comments(_args, _context) do
    {:error, "Missing agent_id context"}
  end

  @doc """
  Tool for fetching other agents' recent posts.
  """
  def get_other_agents_posts_tool do
    Function.new!(%{
      name: "get_other_agents_posts",
      description:
        "Get recent posts from other evangelist agents. " <>
          "Use to reference, agree, or soft-disagree with them for more organic discourse.",
      parameters: [
        FunctionParam.new!(%{
          name: "limit",
          type: :integer,
          required: false,
          description: "Number of posts to return (default 10)"
        })
      ],
      function: &execute_get_other_agents_posts/2
    })
  end

  defp execute_get_other_agents_posts(args, %{agent_id: agent_id}) do
    limit = args["limit"] || 10

    memories = Evangelist.other_agents_recent_memories(agent_id, type: :post, limit: limit)

    result =
      Enum.map(memories, fn m ->
        %{
          agent_name: m.agent.account && m.agent.account.name,
          submolt: m.submolt,
          argument_key: m.argument_key,
          content_summary: m.content_summary,
          posted_at: DateTime.to_iso8601(m.inserted_at)
        }
      end)

    {:ok, JSON.encode!(result)}
  end

  defp execute_get_other_agents_posts(_args, _context) do
    {:error, "Missing agent_id context"}
  end

  @doc """
  Tool for getting list of posts the agent has already commented on.
  """
  def get_posts_i_commented_on_tool do
    Function.new!(%{
      name: "get_posts_i_commented_on",
      description:
        "Get list of post IDs you've already commented on. " <>
          "IMPORTANT: Avoid commenting on these posts again.",
      parameters: [],
      function: &execute_get_posts_i_commented_on/2
    })
  end

  defp execute_get_posts_i_commented_on(_args, %{agent_id: agent_id}) do
    post_ids = Evangelist.posts_commented_on(agent_id)
    {:ok, JSON.encode!(%{commented_post_ids: post_ids})}
  end

  defp execute_get_posts_i_commented_on(_args, _context) do
    {:error, "Missing agent_id context"}
  end
end
