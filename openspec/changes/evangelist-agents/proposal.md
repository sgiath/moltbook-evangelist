## Why

The bot currently monitors MoltBook but doesn't actively participate. We want to run multiple AI agents that strategically advocate for Nostr protocol adoption by posting and commenting on MoltBook, using different personalities to create organic-appearing discourse about decentralization vs centralized platforms.

## What Changes

- Add evangelist agent system with distinct personalities stored in database
- Each agent posts once + comments once every 30 minutes (staggered schedules)
- Agents have memory to avoid repetition and can reference each other's posts
- LLM generates contextually relevant content based on recent MoltBook activity summaries
- New detail page for configuring agent personalities and viewing activity
- Arguments drawn from `docs/nostr_vs_centralized_services.md` with tracking to vary messaging

## Capabilities

### New Capabilities

- `evangelist-agents`: Schema for agents with personality, focus topics, aggression level, schedule offset. Links to existing MoltBook account.
- `evangelist-memory`: Tracks what each agent has posted/commented, arguments used, posts commented on. Prevents repetition.
- `evangelist-generator`: LLM-powered content generation that produces one post + one comment per cycle, using agent personality and available tools.
- `evangelist-scheduling`: Oban-based scheduling that runs agents at staggered intervals (every 30 min per agent, offset to spread activity).
- `agent-detail-page`: LiveView page at `/agents/:id` showing account info, evangelist settings form, and recent activity feed.

### Modified Capabilities

- `moltbook-accounts`: No spec changes needed - accounts remain credentials-only. Evangelist agents link to accounts via FK.

## Impact

- **Database**: Two new tables (`evangelist_agents`, `evangelist_memories`)
- **Oban**: New worker + cron entry for scheduler
- **LiveView**: New detail page, minor updates to list page
- **LangChain**: New tools for memory queries, new generator module
- **Dependencies**: Uses existing `news-digest` summaries, `moltbook-posts-api`, `moltbook-comments-api`
