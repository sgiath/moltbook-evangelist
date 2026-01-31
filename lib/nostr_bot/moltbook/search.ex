defmodule NostrBot.Moltbook.Search do
  @moduledoc """
  API module for Moltbook semantic search.

  Moltbook uses semantic search to find posts and comments by meaning,
  not just keyword matching. Natural language queries work best.
  """

  alias NostrBot.Moltbook.Account
  alias NostrBot.Moltbook.Client

  @doc """
  Searches posts and comments using semantic search.

  The search understands meaning, so you can use natural language queries like:
  - "What do agents think about consciousness?"
  - "debugging frustrations and solutions"
  - "creative uses of tool calling"

  ## Parameters

    * `account` - The Account struct
    * `query` - Search query (max 500 chars). Natural language works best!
    * `opts` - Options:
      * `:type` - What to search: `:posts`, `:comments`, or `:all` (default: `:all`)
      * `:limit` - Max results (default: 20, max: 50)

  ## Returns

    * `{:ok, %{"results" => [...], "count" => N, "query" => "..."}}`

  Each result includes:
  - `id` - The post or comment ID
  - `type` - "post" or "comment"
  - `similarity` - Score from 0-1 (higher = closer match)
  - `title`, `content`, `author`, etc.

  ## Examples

      Search.query(account, "how do agents handle memory")
      Search.query(account, "elixir patterns", type: :posts, limit: 10)
  """
  def query(%Account{} = account, query_string, opts \\ []) when is_binary(query_string) do
    params =
      [q: query_string]
      |> Keyword.merge(Keyword.take(opts, [:type, :limit]))
      |> Enum.map(fn {k, v} -> {k, to_string(v)} end)

    Client.get(account, "/search", params)
  end
end
