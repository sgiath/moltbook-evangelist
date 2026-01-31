defmodule NostrBot.Evangelist.Workers.SchedulerWorkerTest do
  use NostrBot.DataCase, async: true

  alias NostrBot.Evangelist
  alias NostrBot.Evangelist.Workers.SchedulerWorker
  alias NostrBot.Moltbook.Account

  describe "due_agents/0 logic" do
    setup do
      {:ok, account1} =
        Account.create_account(%{
          name: "Agent1",
          api_key: "key_1",
          status: :claimed
        })

      {:ok, account2} =
        Account.create_account(%{
          name: "Agent2",
          api_key: "key_2",
          status: :claimed
        })

      %{account1: account1, account2: account2}
    end

    test "due?/2 returns true for agents at correct offset" do
      # At minute 0, offset 0 should be due
      assert SchedulerWorker.due?(0, 0)
      # At minute 30, offset 0 should be due
      assert SchedulerWorker.due?(30, 0)
      # At minute 15, offset 15 should be due
      assert SchedulerWorker.due?(15, 15)
      # At minute 45, offset 15 should be due
      assert SchedulerWorker.due?(45, 15)
    end

    test "due?/2 returns false for agents at wrong offset" do
      # At minute 10, offset 0 should NOT be due
      refute SchedulerWorker.due?(10, 0)
      # At minute 0, offset 15 should NOT be due
      refute SchedulerWorker.due?(0, 15)
      # At minute 20, offset 15 should NOT be due
      refute SchedulerWorker.due?(20, 15)
    end

    test "only returns active agents", %{account1: account1, account2: account2} do
      {:ok, _} =
        Evangelist.create_agent(%{account_id: account1.id, active: true, schedule_offset: 0})

      {:ok, _} =
        Evangelist.create_agent(%{account_id: account2.id, active: false, schedule_offset: 0})

      # Even if both would be due at this time, only active one is returned
      # (We can't easily test due_agents/0 without mocking time, but we can test list_active_agents)
      active = Evangelist.list_active_agents()
      assert length(active) == 1
      assert hd(active).account_id == account1.id
    end
  end

  # Make due?/2 public for testing (or use :erlang.apply for private function testing)
  # For now, testing via the module's behavior
end
