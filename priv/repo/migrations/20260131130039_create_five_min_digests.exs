defmodule NostrBot.Repo.Migrations.CreateFiveMinDigests do
  use Ecto.Migration

  def change do
    create table(:five_min_digests, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :period_start, :utc_datetime, null: false
      add :period_end, :utc_datetime, null: false
      add :status, :string, null: false, default: "gathering"
      add :raw_data, :text
      add :tool_calls, :text
      add :summary, :text
      add :metadata, :text
      add :error, :text

      timestamps(type: :utc_datetime)
    end

    create index(:five_min_digests, [:period_start])
    create index(:five_min_digests, [:status])
  end
end
