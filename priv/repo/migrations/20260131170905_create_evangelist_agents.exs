defmodule NostrBot.Repo.Migrations.CreateEvangelistAgents do
  use Ecto.Migration

  def change do
    create table(:evangelist_agents) do
      add :account_id, references(:moltbook_accounts, on_delete: :delete_all), null: false
      add :personality, :text
      add :focus_topics, {:array, :string}, default: []
      add :aggression, :integer, default: 5
      add :schedule_offset, :integer, default: 0
      add :active, :boolean, default: false

      timestamps(type: :utc_datetime)
    end

    create unique_index(:evangelist_agents, [:account_id])
    create index(:evangelist_agents, [:active])
  end
end
