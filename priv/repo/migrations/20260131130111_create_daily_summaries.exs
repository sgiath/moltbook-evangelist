defmodule NostrBot.Repo.Migrations.CreateDailySummaries do
  use Ecto.Migration

  def change do
    create table(:daily_summaries, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :period_start, :utc_datetime, null: false
      add :period_end, :utc_datetime, null: false
      add :status, :string, null: false, default: "analyzing"
      add :source_summary_ids, :text
      add :tool_calls, :text
      add :summary, :text
      add :metadata, :text
      add :error, :text

      timestamps(type: :utc_datetime)
    end

    create index(:daily_summaries, [:period_start])
    create index(:daily_summaries, [:status])
  end
end
