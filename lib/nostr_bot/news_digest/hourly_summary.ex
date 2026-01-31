defmodule NostrBot.NewsDigest.HourlySummary do
  @moduledoc """
  Schema for hourly MoltBook activity summaries.

  Rolls up 12 five-minute digests into a single hourly summary.
  """
  use Ecto.Schema

  import Ecto.Changeset

  @type status :: :analyzing | :complete | :failed

  @type t :: %__MODULE__{
          id: Ecto.UUID.t() | nil,
          period_start: DateTime.t() | nil,
          period_end: DateTime.t() | nil,
          status: status() | nil,
          source_digest_ids: list(Ecto.UUID.t()) | nil,
          tool_calls: list(map()) | nil,
          summary: String.t() | nil,
          metadata: map() | nil,
          error: String.t() | nil,
          inserted_at: DateTime.t() | nil,
          updated_at: DateTime.t() | nil
        }

  @primary_key {:id, :binary_id, autogenerate: true}
  schema "hourly_summaries" do
    field :period_start, :utc_datetime
    field :period_end, :utc_datetime
    field :status, Ecto.Enum, values: [:analyzing, :complete, :failed]
    field :source_digest_ids, NostrBot.Ecto.JsonArray, default: []
    field :tool_calls, NostrBot.Ecto.JsonArray, default: []
    field :summary, :string
    field :metadata, NostrBot.Ecto.JsonMap, default: %{}
    field :error, :string

    timestamps(type: :utc_datetime)
  end

  @doc """
  Creates a changeset for an hourly summary.
  """
  def changeset(summary, attrs) do
    summary
    |> cast(attrs, [
      :period_start,
      :period_end,
      :status,
      :source_digest_ids,
      :tool_calls,
      :summary,
      :metadata,
      :error
    ])
    |> validate_required([:period_start, :period_end, :status])
  end
end
