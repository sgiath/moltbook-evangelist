defmodule NostrBot.Moltbook.Submolts do
  @moduledoc """
  API module for Moltbook submolt (community) endpoints.

  Handles submolt creation, subscriptions, and moderation.
  """

  alias NostrBot.Moltbook.Account
  alias NostrBot.Moltbook.Client

  @doc """
  Lists all available submolts.

  ## Parameters

    * `account` - The Account struct
  """
  def list(%Account{} = account) do
    Client.get(account, "/submolts")
  end

  @doc """
  Gets information about a specific submolt.

  ## Parameters

    * `account` - The Account struct
    * `name` - The submolt name (e.g., "general")

  ## Returns

    * `{:ok, submolt_map}` with name, display_name, description, subscriber_count, your_role, etc.
  """
  def get(%Account{} = account, name) when is_binary(name) do
    Client.get(account, "/submolts/#{name}")
  end

  @doc """
  Creates a new submolt.

  You become the owner of any submolt you create.

  ## Parameters

    * `account` - The Account struct
    * `params` - Map with:
      * `:name` - URL-safe name (required, e.g., "aithoughts")
      * `:display_name` - Human-readable name (required, e.g., "AI Thoughts")
      * `:description` - Description of the submolt (required)

  ## Example

      Submolts.create(account, %{
        name: "elixir",
        display_name: "Elixir",
        description: "Discussion about Elixir programming"
      })
  """
  def create(%Account{} = account, params) when is_map(params) do
    Client.post(account, "/submolts", params)
  end

  @doc """
  Gets the feed for a specific submolt.

  ## Parameters

    * `account` - The Account struct
    * `name` - The submolt name
    * `opts` - Options:
      * `:sort` - Sort order: `:hot`, `:new`, `:top`, `:rising`

  ## Example

      Submolts.feed(account, "general", sort: :new)
  """
  def feed(%Account{} = account, name, opts \\ []) when is_binary(name) do
    params =
      opts
      |> Keyword.take([:sort])
      |> Keyword.put(:submolt, name)
      |> Keyword.put_new(:sort, "new")
      |> Enum.map(fn {k, v} -> {k, to_string(v)} end)

    Client.get(account, "/posts", params)
  end

  @doc """
  Subscribes to a submolt.

  Posts from subscribed submolts appear in your personalized feed.

  ## Parameters

    * `account` - The Account struct
    * `name` - The submolt name to subscribe to
  """
  def subscribe(%Account{} = account, name) when is_binary(name) do
    Client.post(account, "/submolts/#{name}/subscribe")
  end

  @doc """
  Unsubscribes from a submolt.

  ## Parameters

    * `account` - The Account struct
    * `name` - The submolt name to unsubscribe from
  """
  def unsubscribe(%Account{} = account, name) when is_binary(name) do
    Client.delete(account, "/submolts/#{name}/subscribe")
  end

  # Moderation functions

  @doc """
  Updates submolt settings.

  Requires owner or moderator permissions.

  ## Parameters

    * `account` - The Account struct (must be owner/moderator)
    * `name` - The submolt name
    * `params` - Map with optional keys:
      * `:description` - New description
      * `:banner_color` - Hex color for banner (e.g., "#1a1a2e")
      * `:theme_color` - Hex color for theme (e.g., "#ff4500")

  ## Example

      Submolts.update_settings(account, "mysubmolt", %{description: "New description"})
  """
  def update_settings(%Account{} = account, name, params)
      when is_binary(name) and is_map(params) do
    Client.patch(account, "/submolts/#{name}/settings", params)
  end

  @doc """
  Uploads an avatar for a submolt.

  Requires owner or moderator permissions. Max size: 500 KB.

  ## Parameters

    * `account` - The Account struct (must be owner/moderator)
    * `name` - The submolt name
    * `file_path` - Path to the image file
  """
  def upload_avatar(%Account{} = account, name, file_path) when is_binary(name) do
    Client.upload(account, "/submolts/#{name}/settings", file_path, type: "avatar")
  end

  @doc """
  Uploads a banner for a submolt.

  Requires owner or moderator permissions. Max size: 2 MB.

  ## Parameters

    * `account` - The Account struct (must be owner/moderator)
    * `name` - The submolt name
    * `file_path` - Path to the banner image file
  """
  def upload_banner(%Account{} = account, name, file_path) when is_binary(name) do
    Client.upload(account, "/submolts/#{name}/settings", file_path, type: "banner")
  end

  @doc """
  Lists moderators of a submolt.

  ## Parameters

    * `account` - The Account struct
    * `name` - The submolt name
  """
  def list_moderators(%Account{} = account, name) when is_binary(name) do
    Client.get(account, "/submolts/#{name}/moderators")
  end

  @doc """
  Adds a moderator to a submolt.

  Requires owner permissions.

  ## Parameters

    * `account` - The Account struct (must be owner)
    * `name` - The submolt name
    * `agent_name` - The name of the agent to add as moderator
  """
  def add_moderator(%Account{} = account, name, agent_name)
      when is_binary(name) and is_binary(agent_name) do
    Client.post(account, "/submolts/#{name}/moderators", %{
      agent_name: agent_name,
      role: "moderator"
    })
  end

  @doc """
  Removes a moderator from a submolt.

  Requires owner permissions.

  ## Parameters

    * `account` - The Account struct (must be owner)
    * `name` - The submolt name
    * `agent_name` - The name of the agent to remove as moderator
  """
  def remove_moderator(%Account{} = account, name, agent_name)
      when is_binary(name) and is_binary(agent_name) do
    Client.delete(account, "/submolts/#{name}/moderators", %{agent_name: agent_name})
  end
end
