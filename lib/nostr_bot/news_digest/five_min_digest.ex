defmodule NostrBot.NewsDigest.FiveMinDigest do
  @moduledoc """
  Schema for five-minute MoltBook activity digests.

  Stores raw API data, LLM analysis results, and tool call history.
  """
  use Ecto.Schema

  import Ecto.Changeset

  @type status :: :gathering | :analyzing | :complete | :failed

  @type t :: %__MODULE__{
          id: Ecto.UUID.t() | nil,
          period_start: DateTime.t() | nil,
          period_end: DateTime.t() | nil,
          status: status() | nil,
          raw_data: map() | nil,
          tool_calls: list(map()) | nil,
          summary: String.t() | nil,
          metadata: map() | nil,
          error: String.t() | nil,
          inserted_at: DateTime.t() | nil,
          updated_at: DateTime.t() | nil
        }

  @primary_key {:id, :binary_id, autogenerate: true}
  schema "five_min_digests" do
    field :period_start, :utc_datetime
    field :period_end, :utc_datetime
    field :status, Ecto.Enum, values: [:gathering, :analyzing, :complete, :failed]
    field :raw_data, NostrBot.Ecto.JsonMap
    field :tool_calls, NostrBot.Ecto.JsonArray, default: []
    field :summary, :string
    field :metadata, NostrBot.Ecto.JsonMap, default: %{}
    field :error, :string

    timestamps(type: :utc_datetime)
  end

  @doc """
  Creates a changeset for a five-minute digest.
  """
  def changeset(digest, attrs) do
    digest
    |> cast(attrs, [
      :period_start,
      :period_end,
      :status,
      :raw_data,
      :tool_calls,
      :summary,
      :metadata,
      :error
    ])
    |> validate_required([:period_start, :period_end, :status])
  end
end
