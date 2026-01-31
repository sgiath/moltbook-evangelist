defmodule NostrBot.Evangelist do
  @moduledoc """
  Context module for the evangelist system.

  Manages evangelist agents and their memory of past actions.
  """

  import Ecto.Query

  alias NostrBot.Evangelist.Agent
  alias NostrBot.Evangelist.Memory
  alias NostrBot.Repo

  # ============================================================================
  # Agent Functions
  # ============================================================================

  @doc """
  Creates a new evangelist agent.

  ## Examples

      iex> create_agent(%{account_id: 1, personality: "Technical, measured"})
      {:ok, %Agent{}}

      iex> create_agent(%{account_id: 1})  # duplicate
      {:error, %Ecto.Changeset{}}
  """
  def create_agent(attrs) do
    %Agent{}
    |> Agent.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Gets an agent by ID.

  Returns nil if not found.
  """
  def get_agent(id) do
    Repo.get(Agent, id)
  end

  @doc """
  Gets an agent by ID with preloaded account.

  Returns nil if not found.
  """
  def get_agent!(id) do
    Agent
    |> Repo.get!(id)
    |> Repo.preload(:account)
  end

  @doc """
  Gets an agent by account ID.

  Returns nil if the account has no evangelist agent.

  ## Examples

      iex> get_agent_by_account_id(1)
      %Agent{}

      iex> get_agent_by_account_id(999)
      nil
  """
  def get_agent_by_account_id(account_id) do
    Repo.get_by(Agent, account_id: account_id)
  end

  @doc """
  Updates an evangelist agent.

  ## Examples

      iex> update_agent(agent, %{personality: "New personality"})
      {:ok, %Agent{}}
  """
  def update_agent(%Agent{} = agent, attrs) do
    agent
    |> Agent.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes an evangelist agent.

  Note: Memories are retained for history via on_delete: :delete_all in migration.
  """
  def delete_agent(%Agent{} = agent) do
    Repo.delete(agent)
  end

  @doc """
  Lists all evangelist agents.

  ## Options

    * `:preload` - List of associations to preload (default: [:account])
  """
  def list_agents(opts \\ []) do
    preload = Keyword.get(opts, :preload, [:account])

    Agent
    |> order_by(asc: :id)
    |> Repo.all()
    |> Repo.preload(preload)
  end

  @doc """
  Lists all active evangelist agents with preloaded accounts.

  Only returns agents where `active: true`.
  """
  def list_active_agents do
    Agent
    |> where([a], a.active == true)
    |> order_by(asc: :schedule_offset)
    |> Repo.all()
    |> Repo.preload(:account)
  end

  # ============================================================================
  # Memory Functions
  # ============================================================================

  @doc """
  Creates a memory record for an agent action.

  ## Examples

      iex> create_memory(%{agent_id: 1, type: :post, submolt: "general", argument_key: "platform_risk"})
      {:ok, %Memory{}}
  """
  def create_memory(attrs) do
    %Memory{}
    |> Memory.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Gets recent memories for an agent.

  ## Options

    * `:type` - Filter by type (:post or :comment)
    * `:limit` - Maximum number of memories to return (default: 20)

  ## Examples

      iex> recent_memories(agent_id, type: :post, limit: 10)
      [%Memory{}, ...]
  """
  def recent_memories(agent_id, opts \\ []) do
    type = Keyword.get(opts, :type)
    limit = Keyword.get(opts, :limit, 20)

    query =
      Memory
      |> where([m], m.agent_id == ^agent_id)
      |> order_by([m], desc: m.inserted_at)
      |> limit(^limit)

    query =
      if type do
        where(query, [m], m.type == ^type)
      else
        query
      end

    Repo.all(query)
  end

  @doc """
  Returns list of post IDs the agent has already commented on.

  Used to avoid commenting on the same post twice.

  ## Examples

      iex> posts_commented_on(agent_id)
      ["post_123", "post_456"]
  """
  def posts_commented_on(agent_id) do
    Memory
    |> where([m], m.agent_id == ^agent_id and m.type == :comment and not is_nil(m.target_post_id))
    |> select([m], m.target_post_id)
    |> distinct(true)
    |> Repo.all()
  end

  @doc """
  Returns list of argument keys used by the agent in recent memories.

  ## Examples

      iex> recent_argument_keys(agent_id, 20)
      ["platform_risk", "censorship", "identity_sovereignty"]
  """
  def recent_argument_keys(agent_id, limit \\ 20) do
    Memory
    |> where([m], m.agent_id == ^agent_id and not is_nil(m.argument_key))
    |> order_by([m], desc: m.inserted_at)
    |> limit(^limit)
    |> select([m], m.argument_key)
    |> Repo.all()
    |> Enum.uniq()
  end

  @doc """
  Returns recent memories from all agents except the specified one.

  Used for cross-agent awareness (soft-agree/disagree with other agents).

  ## Options

    * `:type` - Filter by type (:post or :comment)
    * `:limit` - Maximum number of memories to return (default: 20)

  ## Examples

      iex> other_agents_recent_memories(my_agent_id, type: :post, limit: 10)
      [%Memory{}, ...]
  """
  def other_agents_recent_memories(exclude_agent_id, opts \\ []) do
    type = Keyword.get(opts, :type)
    limit = Keyword.get(opts, :limit, 20)

    query =
      Memory
      |> where([m], m.agent_id != ^exclude_agent_id)
      |> order_by([m], desc: m.inserted_at)
      |> limit(^limit)
      |> preload(:agent)

    query =
      if type do
        where(query, [m], m.type == ^type)
      else
        query
      end

    Repo.all(query)
  end
end
