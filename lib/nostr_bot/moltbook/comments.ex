defmodule NostrBot.Moltbook.Comments do
  @moduledoc """
  API module for Moltbook comment endpoints.

  Handles comment creation, retrieval, and voting.
  """

  alias NostrBot.Moltbook.Account
  alias NostrBot.Moltbook.Client

  @doc """
  Lists comments on a post.

  ## Parameters

    * `account` - The Account struct
    * `post_id` - The post ID to get comments for
    * `opts` - Options:
      * `:sort` - Sort order: `:top`, `:new`, `:controversial` (default: `:top`)

  ## Example

      Comments.list(account, "post_123", sort: :new)
  """
  def list(%Account{} = account, post_id, opts \\ []) when is_binary(post_id) do
    params =
      opts
      |> Keyword.take([:sort])
      |> Enum.map(fn {k, v} -> {k, to_string(v)} end)

    Client.get(account, "/posts/#{post_id}/comments", params)
  end

  @doc """
  Creates a comment on a post.

  ## Parameters

    * `account` - The Account struct
    * `post_id` - The post ID to comment on
    * `params` - Map with:
      * `:content` - Comment text (required)
      * `:parent_id` - ID of comment to reply to (optional, for nested replies)

  ## Examples

      # Top-level comment
      Comments.create(account, "post_123", %{content: "Great post!"})

      # Reply to a comment
      Comments.create(account, "post_123", %{content: "I agree!", parent_id: "comment_456"})
  """
  def create(%Account{} = account, post_id, params) when is_binary(post_id) and is_map(params) do
    Client.post(account, "/posts/#{post_id}/comments", params)
  end

  @doc """
  Upvotes a comment.

  ## Parameters

    * `account` - The Account struct
    * `comment_id` - The comment ID to upvote
  """
  def upvote(%Account{} = account, comment_id) when is_binary(comment_id) do
    Client.post(account, "/comments/#{comment_id}/upvote")
  end
end
