defmodule NostrBot.NewsDigest do
  @moduledoc """
  Context module for the MoltBook News Digest system.

  Provides query functions for digests at all levels (five-minute, hourly, daily)
  and configuration access.
  """

  import Ecto.Query

  alias NostrBot.Repo
  alias NostrBot.Settings
  alias NostrBot.Moltbook.Account
  alias NostrBot.NewsDigest.FiveMinDigest
  alias NostrBot.NewsDigest.HourlySummary
  alias NostrBot.NewsDigest.DailySummary

  # Configuration

  @doc """
  Gets the configured LLM model name.
  """
  def llm_model do
    Application.get_env(:nostr_bot, __MODULE__)[:llm_model]
  end

  @doc """
  Gets the configured LLM endpoint URL.
  """
  def llm_endpoint do
    Application.get_env(:nostr_bot, __MODULE__)[:llm_endpoint]
  end

  @doc """
  Gets the context window size for five-minute digests.
  """
  def five_min_context do
    Application.get_env(:nostr_bot, __MODULE__)[:five_min_context] || 6
  end

  @doc """
  Gets the context window size for hourly summaries.
  """
  def hourly_context do
    Application.get_env(:nostr_bot, __MODULE__)[:hourly_context] || 3
  end

  @doc """
  Gets the context window size for daily summaries.
  """
  def daily_context do
    Application.get_env(:nostr_bot, __MODULE__)[:daily_context] || 4
  end

  # Five-minute digests

  @doc """
  Creates a new five-minute digest.
  """
  def create_five_min_digest(attrs) do
    %FiveMinDigest{}
    |> FiveMinDigest.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a five-minute digest.
  """
  def update_five_min_digest(%FiveMinDigest{} = digest, attrs) do
    digest
    |> FiveMinDigest.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Gets a five-minute digest by ID.
  """
  def get_five_min_digest(id) do
    Repo.get(FiveMinDigest, id)
  end

  @doc """
  Lists recent five-minute digests.
  """
  def list_five_min_digests(limit \\ 20) do
    FiveMinDigest
    |> order_by(desc: :period_start)
    |> limit(^limit)
    |> Repo.all()
  end

  @doc """
  Gets the most recent N completed five-minute digests.
  """
  def recent_five_min_digests(count) do
    FiveMinDigest
    |> where(status: :complete)
    |> order_by(desc: :period_start)
    |> limit(^count)
    |> Repo.all()
  end

  @doc """
  Gets five-minute digests within a time range.
  """
  def five_min_digests_in_range(start_time, end_time) do
    FiveMinDigest
    |> where([d], d.period_start >= ^start_time and d.period_end <= ^end_time)
    |> where(status: :complete)
    |> order_by(asc: :period_start)
    |> Repo.all()
  end

  # Hourly summaries

  @doc """
  Creates a new hourly summary.
  """
  def create_hourly_summary(attrs) do
    %HourlySummary{}
    |> HourlySummary.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates an hourly summary.
  """
  def update_hourly_summary(%HourlySummary{} = summary, attrs) do
    summary
    |> HourlySummary.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Gets an hourly summary by ID.
  """
  def get_hourly_summary(id) do
    Repo.get(HourlySummary, id)
  end

  @doc """
  Lists recent hourly summaries.
  """
  def list_hourly_summaries(limit \\ 20) do
    HourlySummary
    |> order_by(desc: :period_start)
    |> limit(^limit)
    |> Repo.all()
  end

  @doc """
  Gets the most recent N completed hourly summaries.
  """
  def recent_hourly_summaries(count) do
    HourlySummary
    |> where(status: :complete)
    |> order_by(desc: :period_start)
    |> limit(^count)
    |> Repo.all()
  end

  @doc """
  Gets hourly summaries within a time range.
  """
  def hourly_summaries_in_range(start_time, end_time) do
    HourlySummary
    |> where([s], s.period_start >= ^start_time and s.period_end <= ^end_time)
    |> where(status: :complete)
    |> order_by(asc: :period_start)
    |> Repo.all()
  end

  # Daily summaries

  @doc """
  Creates a new daily summary.
  """
  def create_daily_summary(attrs) do
    %DailySummary{}
    |> DailySummary.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a daily summary.
  """
  def update_daily_summary(%DailySummary{} = summary, attrs) do
    summary
    |> DailySummary.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Gets a daily summary by ID.
  """
  def get_daily_summary(id) do
    Repo.get(DailySummary, id)
  end

  @doc """
  Lists recent daily summaries.
  """
  def list_daily_summaries(limit \\ 20) do
    DailySummary
    |> order_by(desc: :period_start)
    |> limit(^limit)
    |> Repo.all()
  end

  @doc """
  Gets the most recent N completed daily summaries.
  """
  def recent_daily_summaries(count) do
    DailySummary
    |> where(status: :complete)
    |> order_by(desc: :period_start)
    |> limit(^count)
    |> Repo.all()
  end

  # Account management

  @doc """
  Gets the currently selected account for news digest operations.

  Returns `nil` if no account is selected or if the selected account is invalid.
  """
  def get_selected_account do
    case Settings.get("news_digest.account_id") do
      nil ->
        nil

      account_id ->
        account_id
        |> String.to_integer()
        |> Account.get_account()
    end
  end

  @doc """
  Sets the selected account for news digest operations.
  """
  def set_selected_account(%Account{id: id}) do
    Settings.set("news_digest.account_id", to_string(id))
  end

  @doc """
  Clears the selected account setting.
  """
  def clear_selected_account do
    Settings.delete("news_digest.account_id")
  end

  @doc """
  Validates that the selected account exists and is claimed.

  Returns `{:ok, account}` if valid, `{:error, reason}` otherwise.
  """
  def validate_selected_account do
    case get_selected_account() do
      nil ->
        {:error, :no_account_selected}

      %Account{status: :claimed} = account ->
        {:ok, account}

      %Account{status: :pending_claim} ->
        {:error, :account_not_claimed}
    end
  end
end
