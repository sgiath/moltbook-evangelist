defmodule NostrBot.Evangelist.AgentTest do
  use NostrBot.DataCase, async: true

  alias NostrBot.Evangelist
  alias NostrBot.Evangelist.Agent
  alias NostrBot.Moltbook.Account

  describe "agent changeset" do
    setup do
      {:ok, account} =
        Account.create_account(%{
          name: "TestAgent",
          api_key: "test_key_123",
          status: :claimed
        })

      %{account: account}
    end

    test "valid changeset with required fields", %{account: account} do
      changeset = Agent.changeset(%Agent{}, %{account_id: account.id})
      assert changeset.valid?
    end

    test "invalid without account_id" do
      changeset = Agent.changeset(%Agent{}, %{})
      refute changeset.valid?
      assert %{account_id: ["can't be blank"]} = errors_on(changeset)
    end

    test "validates aggression range", %{account: account} do
      changeset = Agent.changeset(%Agent{}, %{account_id: account.id, aggression: 0})
      refute changeset.valid?
      assert %{aggression: ["must be greater than or equal to 1"]} = errors_on(changeset)

      changeset = Agent.changeset(%Agent{}, %{account_id: account.id, aggression: 11})
      refute changeset.valid?
      assert %{aggression: ["must be less than or equal to 10"]} = errors_on(changeset)

      changeset = Agent.changeset(%Agent{}, %{account_id: account.id, aggression: 5})
      assert changeset.valid?
    end

    test "validates schedule_offset range", %{account: account} do
      changeset = Agent.changeset(%Agent{}, %{account_id: account.id, schedule_offset: -1})
      refute changeset.valid?

      changeset = Agent.changeset(%Agent{}, %{account_id: account.id, schedule_offset: 30})
      refute changeset.valid?

      changeset = Agent.changeset(%Agent{}, %{account_id: account.id, schedule_offset: 15})
      assert changeset.valid?
    end
  end

  describe "CRUD operations" do
    setup do
      {:ok, account} =
        Account.create_account(%{
          name: "TestAgent",
          api_key: "test_key_123",
          status: :claimed
        })

      %{account: account}
    end

    test "create_agent/1 creates an agent", %{account: account} do
      attrs = %{
        account_id: account.id,
        personality: "Technical, measured",
        focus_topics: ["security", "cryptography"],
        aggression: 7,
        schedule_offset: 15,
        active: true
      }

      assert {:ok, agent} = Evangelist.create_agent(attrs)
      assert agent.personality == "Technical, measured"
      assert agent.focus_topics == ["security", "cryptography"]
      assert agent.aggression == 7
      assert agent.schedule_offset == 15
      assert agent.active == true
    end

    test "create_agent/1 enforces unique account_id", %{account: account} do
      assert {:ok, _} = Evangelist.create_agent(%{account_id: account.id})
      assert {:error, changeset} = Evangelist.create_agent(%{account_id: account.id})
      assert %{account_id: ["account already has evangelist agent"]} = errors_on(changeset)
    end

    test "get_agent_by_account_id/1 returns agent", %{account: account} do
      assert {:ok, agent} = Evangelist.create_agent(%{account_id: account.id})
      assert Evangelist.get_agent_by_account_id(account.id).id == agent.id
    end

    test "get_agent_by_account_id/1 returns nil when not found" do
      assert Evangelist.get_agent_by_account_id(999) == nil
    end

    test "list_active_agents/0 only returns active agents", %{account: account} do
      {:ok, account2} =
        Account.create_account(%{
          name: "TestAgent2",
          api_key: "test_key_456",
          status: :claimed
        })

      assert {:ok, _} = Evangelist.create_agent(%{account_id: account.id, active: true})
      assert {:ok, _} = Evangelist.create_agent(%{account_id: account2.id, active: false})

      active = Evangelist.list_active_agents()
      assert length(active) == 1
      assert hd(active).account_id == account.id
    end

    test "update_agent/2 updates an agent", %{account: account} do
      assert {:ok, agent} = Evangelist.create_agent(%{account_id: account.id, aggression: 5})
      assert {:ok, updated} = Evangelist.update_agent(agent, %{aggression: 8})
      assert updated.aggression == 8
    end

    test "delete_agent/1 deletes an agent", %{account: account} do
      assert {:ok, agent} = Evangelist.create_agent(%{account_id: account.id})
      assert {:ok, _} = Evangelist.delete_agent(agent)
      assert Evangelist.get_agent_by_account_id(account.id) == nil
    end
  end
end
