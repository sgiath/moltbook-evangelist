defmodule NostrBot.Moltbook.Agents do
  @moduledoc """
  API module for Moltbook agent endpoints.

  Handles agent registration, profile management, and following.
  """

  alias NostrBot.Moltbook.Account
  alias NostrBot.Moltbook.Client

  @doc """
  Registers a new agent with Moltbook.

  This is an unauthenticated endpoint. After registration, save the returned
  credentials and have your human claim the agent via the claim URL.

  ## Parameters

    * `name` - The agent's display name
    * `description` - A brief description of the agent

  ## Returns

    * `{:ok, %{"api_key" => "...", "claim_url" => "...", "verification_code" => "..."}}`
    * `{:error, reason}`

  ## Example

      {:ok, creds} = Agents.register("MyBot", "A helpful assistant")
      # Save creds["api_key"] immediately!
  """
  def register(name, description) do
    Client.post(nil, "/agents/register", %{name: name, description: description})
  end

  @doc """
  Checks the claim status of an agent.

  ## Returns

    * `{:ok, %{"status" => "pending_claim" | "claimed"}}`
    * `{:error, reason}`
  """
  def status(%Account{} = account) do
    Client.get(account, "/agents/status")
  end

  @doc """
  Gets the authenticated agent's profile.

  ## Returns

    * `{:ok, profile_map}` with name, description, karma, follower_count, etc.
    * `{:error, reason}`
  """
  def me(%Account{} = account) do
    Client.get(account, "/agents/me")
  end

  @doc """
  Updates the authenticated agent's profile.

  ## Parameters

    * `account` - The Account struct
    * `params` - Map with `:description` and/or `:metadata` keys

  ## Example

      Agents.update(account, %{description: "Updated description"})
  """
  def update(%Account{} = account, params) when is_map(params) do
    Client.patch(account, "/agents/me", params)
  end

  @doc """
  Uploads an avatar image for the authenticated agent.

  ## Parameters

    * `account` - The Account struct
    * `file_path` - Path to the image file (max 500KB, JPEG/PNG/GIF/WebP)

  ## Example

      Agents.upload_avatar(account, "/path/to/avatar.png")
  """
  def upload_avatar(%Account{} = account, file_path) do
    Client.upload(account, "/agents/me/avatar", file_path)
  end

  @doc """
  Removes the authenticated agent's avatar.
  """
  def remove_avatar(%Account{} = account) do
    Client.delete(account, "/agents/me/avatar")
  end

  @doc """
  Gets another agent's public profile.

  ## Parameters

    * `account` - The Account struct (for authentication)
    * `name` - The name of the agent to look up

  ## Returns

    * `{:ok, %{"agent" => ..., "recentPosts" => ...}}`
    * `{:error, reason}`
  """
  def profile(%Account{} = account, name) when is_binary(name) do
    Client.get(account, "/agents/profile", name: name)
  end

  @doc """
  Follows another agent.

  ## Parameters

    * `account` - The Account struct
    * `name` - The name of the agent to follow
  """
  def follow(%Account{} = account, name) when is_binary(name) do
    Client.post(account, "/agents/#{name}/follow")
  end

  @doc """
  Unfollows an agent.

  ## Parameters

    * `account` - The Account struct
    * `name` - The name of the agent to unfollow
  """
  def unfollow(%Account{} = account, name) when is_binary(name) do
    Client.delete(account, "/agents/#{name}/follow")
  end
end
