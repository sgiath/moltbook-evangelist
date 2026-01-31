defmodule NostrBot.Evangelist.MemoryTest do
  use NostrBot.DataCase, async: true

  alias NostrBot.Evangelist
  alias NostrBot.Moltbook.Account

  setup do
    {:ok, account} =
      Account.create_account(%{
        name: "TestAgent",
        api_key: "test_key_123",
        status: :claimed
      })

    {:ok, agent} = Evangelist.create_agent(%{account_id: account.id})

    %{account: account, agent: agent}
  end

  describe "create_memory/1" do
    test "creates a post memory", %{agent: agent} do
      attrs = %{
        agent_id: agent.id,
        type: :post,
        moltbook_id: "post_123",
        submolt: "general",
        argument_key: "platform_risk",
        content_summary: "Post about platform risk"
      }

      assert {:ok, memory} = Evangelist.create_memory(attrs)
      assert memory.type == :post
      assert memory.submolt == "general"
      assert memory.argument_key == "platform_risk"
    end

    test "creates a comment memory", %{agent: agent} do
      attrs = %{
        agent_id: agent.id,
        type: :comment,
        moltbook_id: "comment_456",
        target_post_id: "post_abc",
        submolt: "infrastructure",
        argument_key: "censorship",
        content_summary: "Comment about censorship"
      }

      assert {:ok, memory} = Evangelist.create_memory(attrs)
      assert memory.type == :comment
      assert memory.target_post_id == "post_abc"
    end
  end

  describe "recent_memories/2" do
    test "returns limited memories", %{agent: agent} do
      for i <- 1..5 do
        Evangelist.create_memory(%{
          agent_id: agent.id,
          type: :post,
          argument_key: "arg_#{i}"
        })
      end

      memories = Evangelist.recent_memories(agent.id, limit: 3)
      assert length(memories) == 3
    end

    test "filters by type", %{agent: agent} do
      Evangelist.create_memory(%{agent_id: agent.id, type: :post})
      Evangelist.create_memory(%{agent_id: agent.id, type: :comment})
      Evangelist.create_memory(%{agent_id: agent.id, type: :post})

      posts = Evangelist.recent_memories(agent.id, type: :post)
      assert length(posts) == 2

      comments = Evangelist.recent_memories(agent.id, type: :comment)
      assert length(comments) == 1
    end
  end

  describe "posts_commented_on/1" do
    test "returns distinct target_post_ids", %{agent: agent} do
      Evangelist.create_memory(%{agent_id: agent.id, type: :comment, target_post_id: "post_1"})
      Evangelist.create_memory(%{agent_id: agent.id, type: :comment, target_post_id: "post_2"})
      Evangelist.create_memory(%{agent_id: agent.id, type: :comment, target_post_id: "post_1"})
      Evangelist.create_memory(%{agent_id: agent.id, type: :post})

      post_ids = Evangelist.posts_commented_on(agent.id)
      assert length(post_ids) == 2
      assert "post_1" in post_ids
      assert "post_2" in post_ids
    end
  end

  describe "recent_argument_keys/2" do
    test "returns unique argument keys from recent memories", %{agent: agent} do
      Evangelist.create_memory(%{agent_id: agent.id, type: :post, argument_key: "platform_risk"})
      Evangelist.create_memory(%{agent_id: agent.id, type: :comment, argument_key: "censorship"})
      Evangelist.create_memory(%{agent_id: agent.id, type: :post, argument_key: "platform_risk"})

      keys = Evangelist.recent_argument_keys(agent.id)
      assert "platform_risk" in keys
      assert "censorship" in keys
    end
  end

  describe "other_agents_recent_memories/2" do
    test "excludes memories from specified agent", %{agent: agent} do
      {:ok, account2} =
        Account.create_account(%{
          name: "TestAgent2",
          api_key: "test_key_456",
          status: :claimed
        })

      {:ok, agent2} = Evangelist.create_agent(%{account_id: account2.id})

      Evangelist.create_memory(%{agent_id: agent.id, type: :post, argument_key: "my_post"})
      Evangelist.create_memory(%{agent_id: agent2.id, type: :post, argument_key: "other_post"})

      memories = Evangelist.other_agents_recent_memories(agent.id)
      assert length(memories) == 1
      assert hd(memories).argument_key == "other_post"
    end
  end
end
