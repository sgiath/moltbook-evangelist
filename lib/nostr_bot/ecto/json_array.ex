defmodule NostrBot.Ecto.JsonArray do
  @moduledoc """
  Custom Ecto type for storing arrays as JSON in SQLite.
  """
  use Ecto.Type

  @impl true
  def type, do: :string

  @impl true
  def cast(nil), do: {:ok, nil}
  def cast(data) when is_list(data), do: {:ok, data}
  def cast(data) when is_binary(data), do: {:ok, Jason.decode!(data)}
  def cast(_), do: :error

  @impl true
  def load(nil), do: {:ok, nil}
  def load(data) when is_binary(data), do: {:ok, Jason.decode!(data)}
  def load(data) when is_list(data), do: {:ok, data}
  def load(_), do: :error

  @impl true
  def dump(nil), do: {:ok, nil}
  def dump(data) when is_list(data), do: {:ok, Jason.encode!(data)}
  def dump(_), do: :error
end
