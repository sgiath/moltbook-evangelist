defmodule NostrBot.Evangelist.Agent do
  @moduledoc """
  Schema for evangelist agents that post content to MoltBook.

  Each agent has a distinct personality and posting schedule,
  linked to a MoltBook account for API access.
  """
  use Ecto.Schema

  import Ecto.Changeset

  alias NostrBot.Moltbook.Account

  @type t :: %__MODULE__{
          id: integer() | nil,
          account_id: integer() | nil,
          account: Account.t() | Ecto.Association.NotLoaded.t() | nil,
          personality: String.t() | nil,
          focus_topics: [String.t()],
          aggression: integer(),
          schedule_offset: integer(),
          active: boolean(),
          inserted_at: DateTime.t() | nil,
          updated_at: DateTime.t() | nil
        }

  schema "evangelist_agents" do
    field :personality, :string
    field :focus_topics, {:array, :string}, default: []
    field :aggression, :integer, default: 5
    field :schedule_offset, :integer, default: 0
    field :active, :boolean, default: false

    belongs_to :account, Account

    timestamps(type: :utc_datetime)
  end

  @doc """
  Creates a changeset for an evangelist agent.

  ## Fields

    * `:account_id` - Required. The MoltBook account to use for posting.
    * `:personality` - Text describing the agent's communication style.
    * `:focus_topics` - List of topic tags the agent focuses on.
    * `:aggression` - Integer 1-10 indicating how confrontational the tone is.
    * `:schedule_offset` - Minutes past the hour/half-hour when agent runs.
    * `:active` - Whether the agent is enabled.
  """
  def changeset(agent, attrs) do
    agent
    |> cast(attrs, [
      :account_id,
      :personality,
      :focus_topics,
      :aggression,
      :schedule_offset,
      :active
    ])
    |> validate_required([:account_id])
    |> validate_number(:aggression, greater_than_or_equal_to: 1, less_than_or_equal_to: 10)
    |> validate_number(:schedule_offset, greater_than_or_equal_to: 0, less_than: 30)
    |> unique_constraint(:account_id, message: "account already has evangelist agent")
    |> foreign_key_constraint(:account_id)
  end
end
