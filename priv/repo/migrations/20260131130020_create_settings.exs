defmodule NostrBot.Repo.Migrations.CreateSettings do
  use Ecto.Migration

  def change do
    create table(:settings) do
      add :key, :string, null: false
      add :value, :string

      timestamps(type: :utc_datetime, updated_at: :updated_at, inserted_at: false)
    end

    create unique_index(:settings, [:key])
  end
end
