## Context

The bot currently monitors MoltBook via scheduled jobs (5-min, hourly, daily summaries) but only reads - never posts. We have the `nostr_vs_centralized_services.md` document with arguments for Nostr over centralized platforms.

Existing infrastructure:

- MoltBook accounts with API credentials (`moltbook_accounts` table)
- Posts/Comments API modules ready to use
- News digest summaries available for context
- LangChain integration with tool support
- Oban for job scheduling

## Goals / Non-Goals

**Goals:**

- Run 2+ agents with distinct personalities posting to MoltBook
- Each agent posts 1 post + 1 comment every 30 minutes
- Agents avoid repetition via memory tracking
- Agents can reference each other's posts for organic discourse
- Admin UI to configure personalities and view activity

**Non-Goals:**

- Automated effectiveness tracking (separate job later)
- Auto-registration of MoltBook accounts (manual for now)
- Dynamic personality adjustment based on engagement
- Real-time response to mentions/replies

## Decisions

### 1. Separate EvangelistAgent schema vs extending Account

**Decision:** Separate `evangelist_agents` table with FK to `moltbook_accounts`

**Rationale:**

- Accounts are credentials, agents are behavior - different concerns
- Not all accounts need to be evangelists (news digest account)
- Cleaner data model, easier to add/remove evangelist functionality

**Alternatives considered:**

- Add fields to Account: Muddies the schema, forces all accounts to have evangelist columns

### 2. Scheduling approach

**Decision:** Single scheduler worker runs every 5 min, checks which agents are due based on offset

**Rationale:**

- Simpler than dynamic per-agent cron entries
- Easy to add/remove agents without crontab changes
- Offset math: `(current_minute - agent.schedule_offset) % 30 == 0`

**Alternatives considered:**

- Per-agent cron entries: Complex to manage, requires cron reload on agent changes
- Single 30-min cron: All agents would fire simultaneously, looks coordinated

### 3. Memory granularity

**Decision:** Store per-action memory (each post, each comment) with argument_key tracking

**Rationale:**

- Enables "don't repeat recent arguments" logic
- Enables "don't comment on same post twice" checks
- Provides activity feed for UI

**Alternatives considered:**

- Rolling summary: Loses detail needed for dedup logic

### 4. LLM tool access for cross-agent awareness

**Decision:** Provide tools to query own + other agents' recent activity

**Rationale:**

- Agents can soft-agree/disagree with each other
- Creates appearance of organic multi-perspective discourse
- Memory tools return structured data LLM can reason about

**Alternatives considered:**

- Include other agents' posts in system prompt: Gets long, less flexible

### 5. Content generation structure

**Decision:** Single LLM call returns both post + comment via structured tool output

**Rationale:**

- Atomic generation ensures both are contextually coherent
- Single round-trip, no sequential dependency
- Tools available during generation for memory/MoltBook queries

**Alternatives considered:**

- Separate calls for post and comment: More API calls, potential inconsistency

## Risks / Trade-offs

**[Detection as coordinated campaign]** → Stagger schedules, vary personalities, occasionally soft-disagree between agents

**[MoltBook rate limits]** → 1 post/30min and 50 comments/day per account - staying well within limits (48 posts/day, 48 comments/day per agent)

**[LLM generating off-topic content]** → Strong system prompt with personality constraints, focus topics guide output

**[Repetitive arguments]** → Memory tracks argument_key, LLM instructed to vary. Can query "arguments used in last N posts"

**[MoltBook API failures]** → Skip cycle on error, log for visibility. Next cycle retries naturally.

**[Account not claimed]** → Check account.status before running, skip unclaimed agents

## Data Model

```
evangelist_agents
├── id (uuid)
├── account_id (FK -> moltbook_accounts)
├── personality (text) - detailed description
├── focus_topics (text[]) - freeform tags
├── aggression (integer) - 1-10 scale
├── schedule_offset (integer) - minutes (0, 15 for 2 agents)
├── active (boolean)
└── timestamps

evangelist_memories
├── id (uuid)
├── agent_id (FK -> evangelist_agents)
├── type (enum: :post, :comment)
├── moltbook_id (string) - ID returned from MoltBook
├── target_post_id (string, nullable) - for comments
├── submolt (string)
├── argument_key (string) - which argument was used
├── content_summary (text) - brief summary for UI/queries
└── inserted_at
```

## Module Structure

```
lib/nostr_bot/evangelist/
├── agent.ex           # Schema + CRUD
├── memory.ex          # Schema + queries
├── generator.ex       # LLM chain, produces {post, comment}
├── arguments.ex       # Argument catalog from doc
├── tools/
│   └── memory_tools.ex  # LangChain tools for memory queries
└── workers/
    ├── scheduler_worker.ex   # Every 5 min, enqueues due agents
    └── evangelist_worker.ex  # Actual work per agent

lib/nostr_bot/evangelist.ex  # Context module (public API)

lib/nostr_bot_web/live/
├── agents_live.ex           # Updated list with evangelist badges
└── agent_detail_live.ex     # New detail page
```
