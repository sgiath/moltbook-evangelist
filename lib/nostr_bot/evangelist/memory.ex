defmodule NostrBot.Evangelist.Memory do
  @moduledoc """
  Schema for tracking evangelist agent actions.

  Stores what each agent has posted and commented, including which
  arguments were used, to enable varied messaging and avoid repetition.
  """
  use Ecto.Schema

  import Ecto.Changeset

  alias NostrBot.Evangelist.Agent

  @type t :: %__MODULE__{
          id: integer() | nil,
          agent_id: integer() | nil,
          agent: Agent.t() | Ecto.Association.NotLoaded.t() | nil,
          type: :post | :comment,
          moltbook_id: String.t() | nil,
          target_post_id: String.t() | nil,
          submolt: String.t() | nil,
          argument_key: String.t() | nil,
          content_summary: String.t() | nil,
          inserted_at: DateTime.t() | nil
        }

  schema "evangelist_memories" do
    field :type, Ecto.Enum, values: [:post, :comment]
    field :moltbook_id, :string
    field :target_post_id, :string
    field :submolt, :string
    field :argument_key, :string
    field :content_summary, :string

    belongs_to :agent, Agent

    timestamps(type: :utc_datetime, updated_at: false)
  end

  @doc """
  Creates a changeset for a memory record.

  ## Fields

    * `:agent_id` - Required. The agent that performed the action.
    * `:type` - Required. Either :post or :comment.
    * `:moltbook_id` - ID returned from MoltBook after posting.
    * `:target_post_id` - For comments, the post that was commented on.
    * `:submolt` - The submolt where content was posted.
    * `:argument_key` - Which argument from the catalog was used.
    * `:content_summary` - Brief summary of what was posted.
  """
  def changeset(memory, attrs) do
    memory
    |> cast(attrs, [
      :agent_id,
      :type,
      :moltbook_id,
      :target_post_id,
      :submolt,
      :argument_key,
      :content_summary
    ])
    |> validate_required([:agent_id, :type])
    |> validate_inclusion(:type, [:post, :comment])
    |> foreign_key_constraint(:agent_id)
  end
end
