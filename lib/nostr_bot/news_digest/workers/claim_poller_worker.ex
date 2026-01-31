defmodule NostrBot.NewsDigest.Workers.ClaimPollerWorker do
  @moduledoc """
  Oban worker that polls MoltBook for claim status of pending accounts.

  When an account is registered but not yet claimed, this worker periodically
  checks the MoltBook API and updates the account status when claimed.
  """
  use Oban.Worker, queue: :default, max_attempts: 10

  require Logger

  alias NostrBot.Moltbook.Account
  alias NostrBot.Moltbook.Agents

  @impl Oban.Worker
  def perform(%Oban.Job{args: %{"account_id" => account_id}}) do
    case Account.get_account(account_id) do
      nil ->
        Logger.info("Account #{account_id} not found, stopping poller")
        :ok

      %Account{status: :claimed} ->
        Logger.info("Account #{account_id} already claimed, stopping poller")
        :ok

      %Account{status: :pending_claim} = account ->
        check_claim_status(account)
    end
  end

  @impl Oban.Worker
  def timeout(_job), do: :timer.minutes(5)

  defp check_claim_status(account) do
    case Agents.status(account) do
      {:ok, %{"status" => "claimed"}} ->
        Logger.info("Account #{account.name} has been claimed!")
        Account.update_account(account, %{status: :claimed})
        :ok

      {:ok, %{"status" => "pending_claim"}} ->
        # Still pending, schedule another check in 5 minutes
        Logger.debug("Account #{account.name} still pending claim")
        schedule_next_check(account.id)
        :ok

      {:error, reason} ->
        Logger.warning("Failed to check claim status for #{account.name}: #{inspect(reason)}")
        # Retry with backoff
        {:error, reason}
    end
  end

  @doc """
  Schedules the initial claim status check for a newly registered account.
  """
  def schedule_for_account(account_id) do
    %{account_id: account_id}
    |> __MODULE__.new(schedule_in: 60)
    |> Oban.insert()
  end

  defp schedule_next_check(account_id) do
    # Check again in 5 minutes
    %{account_id: account_id}
    |> __MODULE__.new(schedule_in: 300)
    |> Oban.insert()
  end
end
