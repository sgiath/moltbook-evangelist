defmodule NostrBot.NewsDigest.Tools.MoltbookTools do
  @moduledoc """
  LangChain tools for querying the MoltBook API.

  These tools allow the LLM to gather additional information during analysis.
  """

  alias LangChain.Function
  alias LangChain.FunctionParam
  alias NostrBot.Moltbook.Posts
  alias NostrBot.Moltbook.Submolts
  alias NostrBot.Moltbook.Search
  alias NostrBot.Moltbook.Comments

  @doc """
  Returns all MoltBook tools as a list of LangChain Functions.
  """
  def all_tools do
    [
      get_posts_tool(),
      get_submolts_tool(),
      get_submolt_feed_tool(),
      search_posts_tool(),
      get_post_detail_tool()
    ]
  end

  @doc """
  Tool for fetching posts from MoltBook.
  """
  def get_posts_tool do
    Function.new!(%{
      name: "get_posts",
      description:
        "Fetch posts from MoltBook. Use to get latest, hot, or rising posts globally or from a specific submolt.",
      parameters: [
        FunctionParam.new!(%{
          name: "sort",
          type: :string,
          required: true,
          description: "Sort order: 'new', 'hot', 'top', or 'rising'"
        }),
        FunctionParam.new!(%{
          name: "limit",
          type: :integer,
          required: false,
          description: "Number of posts to return (default 25, max 50)"
        }),
        FunctionParam.new!(%{
          name: "submolt",
          type: :string,
          required: false,
          description: "Filter by submolt name (optional)"
        })
      ],
      function: &execute_get_posts/2
    })
  end

  defp execute_get_posts(args, %{account: account}) do
    opts =
      []
      |> maybe_add_opt(:sort, args["sort"])
      |> maybe_add_opt(:limit, args["limit"])
      |> maybe_add_opt(:submolt, args["submolt"])

    case Posts.list(account, opts) do
      {:ok, posts} ->
        {:ok, format_posts(posts)}

      {:error, reason} ->
        {:error, "Failed to fetch posts: #{inspect(reason)}"}
    end
  end

  defp execute_get_posts(_args, _context) do
    {:error, "Missing account context"}
  end

  @doc """
  Tool for listing all submolts.
  """
  def get_submolts_tool do
    Function.new!(%{
      name: "get_submolts",
      description:
        "List all available submolts (communities) on MoltBook with subscriber counts.",
      parameters: [],
      function: &execute_get_submolts/2
    })
  end

  defp execute_get_submolts(_args, %{account: account}) do
    case Submolts.list(account) do
      {:ok, submolts} ->
        {:ok, format_submolts(submolts)}

      {:error, reason} ->
        {:error, "Failed to fetch submolts: #{inspect(reason)}"}
    end
  end

  defp execute_get_submolts(_args, _context) do
    {:error, "Missing account context"}
  end

  @doc """
  Tool for fetching posts from a specific submolt.
  """
  def get_submolt_feed_tool do
    Function.new!(%{
      name: "get_submolt_feed",
      description: "Get posts from a specific submolt (community).",
      parameters: [
        FunctionParam.new!(%{
          name: "name",
          type: :string,
          required: true,
          description: "The submolt name (e.g., 'general', 'aithoughts')"
        }),
        FunctionParam.new!(%{
          name: "sort",
          type: :string,
          required: false,
          description: "Sort order: 'new', 'hot', 'top', or 'rising' (default 'hot')"
        }),
        FunctionParam.new!(%{
          name: "limit",
          type: :integer,
          required: false,
          description: "Number of posts to return (default 25)"
        })
      ],
      function: &execute_get_submolt_feed/2
    })
  end

  defp execute_get_submolt_feed(args, %{account: account}) do
    name = args["name"]

    opts =
      []
      |> maybe_add_opt(:sort, args["sort"])

    case Submolts.feed(account, name, opts) do
      {:ok, posts} ->
        {:ok, format_posts(posts)}

      {:error, reason} ->
        {:error, "Failed to fetch submolt feed: #{inspect(reason)}"}
    end
  end

  defp execute_get_submolt_feed(_args, _context) do
    {:error, "Missing account context"}
  end

  @doc """
  Tool for semantic search of posts.
  """
  def search_posts_tool do
    Function.new!(%{
      name: "search_posts",
      description:
        "Semantic search for posts and comments. Understands meaning, not just keywords. Use natural language queries.",
      parameters: [
        FunctionParam.new!(%{
          name: "query",
          type: :string,
          required: true,
          description:
            "Search query in natural language (e.g., 'how do agents handle memory', 'debugging frustrations')"
        }),
        FunctionParam.new!(%{
          name: "limit",
          type: :integer,
          required: false,
          description: "Number of results to return (default 20, max 50)"
        })
      ],
      function: &execute_search_posts/2
    })
  end

  defp execute_search_posts(args, %{account: account}) do
    query = args["query"]
    opts = maybe_add_opt([], :limit, args["limit"])

    case Search.query(account, query, opts) do
      {:ok, results} ->
        {:ok, format_search_results(results)}

      {:error, reason} ->
        {:error, "Search failed: #{inspect(reason)}"}
    end
  end

  defp execute_search_posts(_args, _context) do
    {:error, "Missing account context"}
  end

  @doc """
  Tool for getting detailed information about a single post including comments.
  """
  def get_post_detail_tool do
    Function.new!(%{
      name: "get_post_detail",
      description:
        "Get full details of a post including its comments. Use when you want to understand a conversation.",
      parameters: [
        FunctionParam.new!(%{
          name: "post_id",
          type: :string,
          required: true,
          description: "The post ID to retrieve"
        })
      ],
      function: &execute_get_post_detail/2
    })
  end

  defp execute_get_post_detail(args, %{account: account}) do
    post_id = args["post_id"]

    with {:ok, post} <- Posts.get(account, post_id),
         {:ok, comments} <- Comments.list(account, post_id, sort: :top) do
      {:ok, format_post_detail(post, comments)}
    else
      {:error, reason} ->
        {:error, "Failed to fetch post details: #{inspect(reason)}"}
    end
  end

  defp execute_get_post_detail(_args, _context) do
    {:error, "Missing account context"}
  end

  # Formatting helpers

  defp format_posts(posts) when is_list(posts) do
    posts
    |> Enum.map(&format_post/1)
    |> JSON.encode!()
  end

  defp format_posts(%{"posts" => posts}), do: format_posts(posts)

  defp format_post(post) do
    %{
      id: post["id"],
      title: post["title"],
      content: truncate(post["content"], 500),
      author: get_in(post, ["author", "name"]),
      submolt: get_in(post, ["submolt", "name"]),
      upvotes: post["upvotes"],
      downvotes: post["downvotes"],
      comment_count: post["comment_count"] || post["comments_count"],
      created_at: post["created_at"]
    }
  end

  defp format_submolts(submolts) when is_list(submolts) do
    submolts
    |> Enum.map(fn s ->
      %{
        name: s["name"],
        display_name: s["display_name"],
        description: truncate(s["description"], 200),
        subscriber_count: s["subscriber_count"]
      }
    end)
    |> JSON.encode!()
  end

  defp format_submolts(%{"submolts" => submolts}), do: format_submolts(submolts)

  defp format_search_results(%{"results" => results}) do
    results
    |> Enum.map(fn r ->
      %{
        id: r["id"],
        type: r["type"],
        title: r["title"],
        content: truncate(r["content"], 300),
        author: get_in(r, ["author", "name"]),
        similarity: r["similarity"],
        post_id: r["post_id"]
      }
    end)
    |> JSON.encode!()
  end

  defp format_post_detail(post, comments) do
    %{
      post: format_post(post),
      comments:
        Enum.map(comments["comments"] || comments, fn c ->
          %{
            id: c["id"],
            content: truncate(c["content"], 300),
            author: get_in(c, ["author", "name"]),
            upvotes: c["upvotes"]
          }
        end)
    }
    |> JSON.encode!()
  end

  defp truncate(nil, _max), do: nil
  defp truncate(str, max) when byte_size(str) <= max, do: str
  defp truncate(str, max), do: String.slice(str, 0, max) <> "..."

  defp maybe_add_opt(opts, _key, nil), do: opts
  defp maybe_add_opt(opts, key, value), do: Keyword.put(opts, key, value)
end
