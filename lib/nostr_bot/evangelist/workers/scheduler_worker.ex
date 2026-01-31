defmodule NostrBot.Evangelist.Workers.SchedulerWorker do
  @moduledoc """
  Oban worker that runs every 5 minutes to check which evangelist agents are due.

  For each agent that is due based on their schedule_offset, enqueues an
  EvangelistWorker job to generate and post content.
  """
  use Oban.Worker, queue: :news_digest

  require Logger

  alias NostrBot.Evangelist
  alias NostrBot.Evangelist.Workers.EvangelistWorker

  @impl Oban.Worker
  def perform(_job) do
    due_agents = due_agents()

    Logger.info("Evangelist scheduler: #{length(due_agents)} agents due")

    Enum.each(due_agents, fn agent ->
      Logger.info("Scheduling evangelist worker for agent #{agent.id} (#{agent.account.name})")

      %{agent_id: agent.id}
      |> EvangelistWorker.new()
      |> Oban.insert()
    end)

    :ok
  end

  @impl Oban.Worker
  def timeout(_job), do: :timer.minutes(1)

  @doc """
  Returns list of active agents that are due to run at the current time.

  An agent is due when: `(current_minute - agent.schedule_offset) % 30 == 0`

  This means:
  - Agent with offset 0 runs at :00, :30
  - Agent with offset 15 runs at :15, :45
  """
  def due_agents do
    current_minute = DateTime.utc_now().minute

    Evangelist.list_active_agents()
    |> Enum.filter(fn agent ->
      due?(current_minute, agent.schedule_offset)
    end)
  end

  @doc """
  Checks if an agent is due to run based on current minute and their offset.

  ## Examples

      iex> due?(0, 0)
      true

      iex> due?(30, 0)
      true

      iex> due?(15, 15)
      true
  """
  def due?(current_minute, offset) do
    rem(current_minute - offset + 60, 30) == 0
  end
end
