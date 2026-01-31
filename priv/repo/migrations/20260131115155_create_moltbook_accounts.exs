defmodule NostrBot.Repo.Migrations.CreateMoltbookAccounts do
  use Ecto.Migration

  def change do
    create table(:moltbook_accounts) do
      add :name, :string, null: false
      add :api_key, :string, null: false
      add :description, :string
      add :status, :string, null: false, default: "pending_claim"
      add :claim_url, :string
      add :verification_code, :string

      timestamps(type: :utc_datetime)
    end

    create unique_index(:moltbook_accounts, [:name])
  end
end
