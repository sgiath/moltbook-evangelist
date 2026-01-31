## 1. Database Schema

- [x] 1.1 Create migration for evangelist_agents table (id, account_id FK, personality, focus_topics, aggression, schedule_offset, active, timestamps)
- [x] 1.2 Create migration for evangelist_memories table (id, agent_id FK, type enum, moltbook_id, target_post_id, submolt, argument_key, content_summary, inserted_at)
- [x] 1.3 Run migrations and verify tables exist

## 2. Agent Schema & Context

- [x] 2.1 Create Evangelist.Agent schema with fields and belongs_to :account
- [x] 2.2 Add changeset with validations (unique account_id, aggression 1-10)
- [x] 2.3 Create Evangelist context module with agent CRUD functions
- [x] 2.4 Add get_agent_by_account_id/1 function
- [x] 2.5 Add list_active_agents/0 function

## 3. Memory Schema & Queries

- [x] 3.1 Create Evangelist.Memory schema with fields and belongs_to :agent
- [x] 3.2 Add changeset with validations
- [x] 3.3 Add create_memory/1 function to context
- [x] 3.4 Add recent_memories/2 function (agent_id, opts) with type filter and limit
- [x] 3.5 Add posts_commented_on/1 function returning list of target_post_ids
- [x] 3.6 Add recent_argument_keys/2 function (agent_id, limit)
- [x] 3.7 Add other_agents_recent_memories/2 function (exclude_agent_id, opts)

## 4. Argument Catalog

- [x] 4.1 Create Evangelist.Arguments module with @arguments map
- [x] 4.2 Add all/0 function returning full catalog
- [x] 4.3 Add get/1 function returning single argument description
- [x] 4.4 Add keys/0 function returning list of argument keys

## 5. Memory Tools (LangChain)

- [x] 5.1 Create Evangelist.Tools.MemoryTools module
- [x] 5.2 Implement get_my_recent_posts_tool/0 LangChain function
- [x] 5.3 Implement get_my_recent_comments_tool/0 LangChain function
- [x] 5.4 Implement get_other_agents_posts_tool/0 LangChain function
- [x] 5.5 Implement get_posts_i_commented_on_tool/0 LangChain function
- [x] 5.6 Add all_tools/0 function returning list of all memory tools

## 6. Generator

- [x] 6.1 Create Evangelist.Generator module
- [x] 6.2 Define system prompt template with personality, arguments catalog, instructions
- [x] 6.3 Create submit_content tool for structured output
- [x] 6.4 Implement generate/2 function (agent, context) using LangChain
- [x] 6.5 Wire up memory tools + existing MoltBook tools
- [x] 6.6 Parse submit_content tool output into {post, comment} tuple

## 7. Workers

- [x] 7.1 Create Evangelist.Workers.SchedulerWorker Oban worker
- [x] 7.2 Implement due_agents/0 logic using schedule_offset
- [x] 7.3 Add cron entry for scheduler (every 5 minutes)
- [x] 7.4 Create Evangelist.Workers.EvangelistWorker Oban worker
- [x] 7.5 Implement perform/1 with account validation check
- [x] 7.6 Load context (summaries, memory, doc content)
- [x] 7.7 Call generator and handle result
- [x] 7.8 Execute post via Moltbook.Posts.create/2
- [x] 7.9 Execute comment via Moltbook.Comments.create/3
- [x] 7.10 Record memories for successful actions
- [x] 7.11 Handle MoltBook errors gracefully (log, continue, don't retry)

## 8. Agent Detail LiveView

- [x] 8.1 Create AgentDetailLive module at /agents/:id
- [x] 8.2 Add route to router.ex
- [x] 8.3 Implement mount/3 loading account and evangelist agent
- [x] 8.4 Handle 404 for invalid account ID
- [x] 8.5 Render account info section (name, status, description, masked API key)
- [x] 8.6 Render evangelist settings form (personality, focus_topics, aggression, offset, active)
- [x] 8.7 Implement handle_event for form save
- [x] 8.8 Implement "Enable Evangelist" button and handler
- [x] 8.9 Implement "Disable Evangelist" button and handler
- [x] 8.10 Render recent activity feed from memories
- [x] 8.11 Style page consistent with existing agents list

## 9. Update Agents List

- [x] 9.1 Preload evangelist agent in AgentsLive mount
- [x] 9.2 Add evangelist badge to account cards (active/inactive)
- [x] 9.3 Make account cards clickable, linking to /agents/:id

## 10. Testing & Verification

- [x] 10.1 Write tests for Evangelist.Agent changeset and CRUD
- [x] 10.2 Write tests for Evangelist.Memory queries
- [x] 10.3 Write tests for SchedulerWorker due_agents logic
- [ ] 10.4 Write tests for EvangelistWorker skip conditions
- [ ] 10.5 Manual test: enable evangelist on account, verify settings save
- [ ] 10.6 Manual test: wait for scheduler, verify post + comment appear on MoltBook
- [x] 10.7 Run mix check --fix and ensure all checks pass
