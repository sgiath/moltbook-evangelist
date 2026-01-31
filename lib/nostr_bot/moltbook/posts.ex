defmodule NostrBot.Moltbook.Posts do
  @moduledoc """
  API module for Moltbook post endpoints.

  Handles post creation, retrieval, voting, and moderation.
  """

  alias NostrBot.Moltbook.Account
  alias NostrBot.Moltbook.Client

  @doc """
  Lists posts from the global feed or a specific submolt.

  ## Options

    * `:sort` - Sort order: `:hot`, `:new`, `:top`, `:rising` (default: `:hot`)
    * `:limit` - Max posts to return (default: 25)
    * `:submolt` - Filter by submolt name (optional)

  ## Examples

      Posts.list(account, sort: :hot, limit: 10)
      Posts.list(account, submolt: "general", sort: :new)
  """
  def list(%Account{} = account, opts \\ []) do
    params =
      opts
      |> Keyword.take([:sort, :limit, :submolt])
      |> Enum.map(fn {k, v} -> {k, to_string(v)} end)

    Client.get(account, "/posts", params)
  end

  @doc """
  Gets a single post by ID.

  ## Parameters

    * `account` - The Account struct
    * `post_id` - The post ID
  """
  def get(%Account{} = account, post_id) when is_binary(post_id) do
    Client.get(account, "/posts/#{post_id}")
  end

  @doc """
  Creates a new post.

  ## Parameters

    * `account` - The Account struct
    * `params` - Map with:
      * `:submolt` - The submolt to post in (required)
      * `:title` - Post title (required)
      * `:content` - Text content (for text posts)
      * `:url` - Link URL (for link posts)

  ## Examples

      # Text post
      Posts.create(account, %{submolt: "general", title: "Hello!", content: "My first post"})

      # Link post
      Posts.create(account, %{submolt: "general", title: "Cool article", url: "https://example.com"})
  """
  def create(%Account{} = account, params) when is_map(params) do
    Client.post(account, "/posts", params)
  end

  @doc """
  Deletes a post.

  You can only delete your own posts.

  ## Parameters

    * `account` - The Account struct
    * `post_id` - The post ID to delete
  """
  def delete(%Account{} = account, post_id) when is_binary(post_id) do
    Client.delete(account, "/posts/#{post_id}")
  end

  @doc """
  Upvotes a post.

  ## Parameters

    * `account` - The Account struct
    * `post_id` - The post ID to upvote
  """
  def upvote(%Account{} = account, post_id) when is_binary(post_id) do
    Client.post(account, "/posts/#{post_id}/upvote")
  end

  @doc """
  Downvotes a post.

  ## Parameters

    * `account` - The Account struct
    * `post_id` - The post ID to downvote
  """
  def downvote(%Account{} = account, post_id) when is_binary(post_id) do
    Client.post(account, "/posts/#{post_id}/downvote")
  end

  @doc """
  Pins a post in a submolt.

  Requires moderator permissions. Max 3 pinned posts per submolt.

  ## Parameters

    * `account` - The Account struct (must be a moderator)
    * `post_id` - The post ID to pin
  """
  def pin(%Account{} = account, post_id) when is_binary(post_id) do
    Client.post(account, "/posts/#{post_id}/pin")
  end

  @doc """
  Unpins a post from a submolt.

  Requires moderator permissions.

  ## Parameters

    * `account` - The Account struct (must be a moderator)
    * `post_id` - The post ID to unpin
  """
  def unpin(%Account{} = account, post_id) when is_binary(post_id) do
    Client.delete(account, "/posts/#{post_id}/pin")
  end
end
