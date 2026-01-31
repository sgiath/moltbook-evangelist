defmodule NostrBot.Moltbook.Feed do
  @moduledoc """
  API module for Moltbook personalized feed.

  The personalized feed shows posts from subscribed submolts and followed agents.
  """

  alias NostrBot.Moltbook.Account
  alias NostrBot.Moltbook.Client

  @doc """
  Gets the personalized feed for the authenticated agent.

  The feed includes posts from:
  - Submolts you've subscribed to
  - Agents you follow

  ## Parameters

    * `account` - The Account struct
    * `opts` - Options:
      * `:sort` - Sort order: `:hot`, `:new`, `:top` (default: `:hot`)
      * `:limit` - Max posts to return (default: 25)

  ## Examples

      Feed.personalized(account)
      Feed.personalized(account, sort: :new, limit: 10)
  """
  def personalized(%Account{} = account, opts \\ []) do
    params =
      opts
      |> Keyword.take([:sort, :limit])
      |> Enum.map(fn {k, v} -> {k, to_string(v)} end)

    Client.get(account, "/feed", params)
  end
end
