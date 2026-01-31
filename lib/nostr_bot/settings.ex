defmodule NostrBot.Settings do
  @moduledoc """
  Generic application settings storage.

  Provides a simple key/value store for runtime configuration that can be
  changed without restarting the application.

  ## Examples

      Settings.set("news_digest.account_id", "some-uuid")
      Settings.get("news_digest.account_id")
      #=> "some-uuid"

      Settings.get("unset.key", "default")
      #=> "default"
  """
  use Ecto.Schema

  import Ecto.Changeset
  import Ecto.Query

  alias NostrBot.Repo

  @type t :: %__MODULE__{
          id: integer() | nil,
          key: String.t() | nil,
          value: String.t() | nil,
          updated_at: DateTime.t() | nil
        }

  schema "settings" do
    field :key, :string
    field :value, :string

    timestamps(type: :utc_datetime, updated_at: :updated_at, inserted_at: false)
  end

  @doc """
  Creates a changeset for a setting.
  """
  def changeset(setting, attrs) do
    setting
    |> cast(attrs, [:key, :value])
    |> validate_required([:key])
    |> unique_constraint(:key)
  end

  @doc """
  Gets a setting value by key.

  Returns `nil` if the key doesn't exist.

  ## Examples

      iex> Settings.get("existing.key")
      "value"

      iex> Settings.get("missing.key")
      nil
  """
  @spec get(String.t()) :: String.t() | nil
  def get(key) when is_binary(key) do
    __MODULE__
    |> where(key: ^key)
    |> select([s], s.value)
    |> Repo.one()
  end

  @doc """
  Gets a setting value by key, returning a default if not found.

  ## Examples

      iex> Settings.get("missing.key", "default")
      "default"
  """
  @spec get(String.t(), String.t()) :: String.t()
  def get(key, default) when is_binary(key) do
    get(key) || default
  end

  @doc """
  Sets a setting value, using upsert behavior.

  If the key exists, the value is updated. If not, a new setting is created.

  ## Examples

      iex> Settings.set("my.key", "my_value")
      {:ok, %Settings{}}
  """
  @spec set(String.t(), String.t()) :: {:ok, t()} | {:error, Ecto.Changeset.t()}
  def set(key, value) when is_binary(key) do
    %__MODULE__{}
    |> changeset(%{key: key, value: value})
    |> Repo.insert(
      on_conflict: [set: [value: value, updated_at: DateTime.utc_now()]],
      conflict_target: :key
    )
  end

  @doc """
  Deletes a setting by key.

  Returns `{:ok, setting}` if deleted, `{:error, :not_found}` if the key doesn't exist.

  ## Examples

      iex> Settings.delete("existing.key")
      {:ok, %Settings{}}

      iex> Settings.delete("missing.key")
      {:error, :not_found}
  """
  @spec delete(String.t()) :: {:ok, t()} | {:error, :not_found}
  def delete(key) when is_binary(key) do
    case Repo.get_by(__MODULE__, key: key) do
      nil -> {:error, :not_found}
      setting -> Repo.delete(setting)
    end
  end
end
