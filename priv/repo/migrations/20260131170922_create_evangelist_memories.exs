defmodule NostrBot.Repo.Migrations.CreateEvangelistMemories do
  use Ecto.Migration

  def change do
    create table(:evangelist_memories) do
      add :agent_id, references(:evangelist_agents, on_delete: :delete_all), null: false
      add :type, :string, null: false
      add :moltbook_id, :string
      add :target_post_id, :string
      add :submolt, :string
      add :argument_key, :string
      add :content_summary, :text

      timestamps(type: :utc_datetime, updated_at: false)
    end

    create index(:evangelist_memories, [:agent_id])
    create index(:evangelist_memories, [:agent_id, :type])
    create index(:evangelist_memories, [:agent_id, :target_post_id])
  end
end
