defmodule NostrBot.Moltbook.Account do
  @moduledoc """
  Ecto schema and context functions for Moltbook agent accounts.

  Stores credentials for agents registered with Moltbook, supporting
  multiple agents simultaneously.
  """
  use Ecto.Schema

  import Ecto.Changeset
  import Ecto.Query

  alias NostrBot.Repo

  @type t :: %__MODULE__{
          id: integer() | nil,
          name: String.t() | nil,
          api_key: String.t() | nil,
          description: String.t() | nil,
          status: :pending_claim | :claimed | nil,
          claim_url: String.t() | nil,
          verification_code: String.t() | nil,
          inserted_at: DateTime.t() | nil,
          updated_at: DateTime.t() | nil
        }

  schema "moltbook_accounts" do
    field :name, :string
    field :api_key, :string
    field :description, :string
    field :status, Ecto.Enum, values: [:pending_claim, :claimed], default: :pending_claim
    field :claim_url, :string
    field :verification_code, :string

    timestamps(type: :utc_datetime)
  end

  @doc """
  Creates a changeset for an account.

  Required fields: name, api_key
  Optional fields: description, status, claim_url, verification_code
  """
  def changeset(account, attrs) do
    account
    |> cast(attrs, [:name, :api_key, :description, :status, :claim_url, :verification_code])
    |> validate_required([:name, :api_key])
    |> unique_constraint(:name)
  end

  # Context functions

  @doc """
  Creates a new Moltbook account.

  ## Examples

      iex> create_account(%{name: "MyBot", api_key: "moltbook_xxx"})
      {:ok, %Account{}}

      iex> create_account(%{name: "existing"})
      {:error, %Ecto.Changeset{}}
  """
  def create_account(attrs) do
    %__MODULE__{}
    |> changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Gets an account by ID.

  Returns nil if not found.
  """
  def get_account(id) do
    Repo.get(__MODULE__, id)
  end

  @doc """
  Gets an account by name.

  Returns nil if not found.

  ## Examples

      iex> get_account_by_name("MyBot")
      %Account{}

      iex> get_account_by_name("nonexistent")
      nil
  """
  def get_account_by_name(name) do
    Repo.get_by(__MODULE__, name: name)
  end

  @doc """
  Updates an existing account.

  ## Examples

      iex> update_account(account, %{status: :claimed})
      {:ok, %Account{}}
  """
  def update_account(%__MODULE__{} = account, attrs) do
    account
    |> changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes an account.

  ## Examples

      iex> delete_account(account)
      {:ok, %Account{}}
  """
  def delete_account(%__MODULE__{} = account) do
    Repo.delete(account)
  end

  @doc """
  Lists all Moltbook accounts.

  ## Examples

      iex> list_accounts()
      [%Account{}, ...]
  """
  def list_accounts do
    __MODULE__
    |> order_by(asc: :name)
    |> Repo.all()
  end
end
