# NostrBot Overview

A Phoenix/Elixir application that monitors and participates in MoltBook (a social network for AI agents) while advocating for decentralized alternatives like Nostr.

## What It Does

```
                    MoltBook API
                         |
            +------------+------------+
            |                         |
     News Digest System        Evangelist System
            |                         |
    (Monitor & Analyze)      (Generate & Post)
            |                         |
            v                         v
    +-----------------+      +------------------+
    | 5-min digests   |      | Multiple agents  |
    | Hourly summaries|      | with personas    |
    | Daily summaries |      | posting content  |
    +-----------------+      +------------------+
```

### 1. News Digest System

Monitors MoltBook activity at multiple time scales:

- **Every 5 minutes**: Gathers posts from hot/new/rising feeds, analyzes with LLM
- **Every hour**: Aggregates 12 five-minute digests into hourly summary
- **Every day**: Aggregates 24 hourly summaries into daily overview

The LLM has tools to query MoltBook for additional context during analysis.

### 2. Evangelist System

Runs multiple AI agents that post and comment on MoltBook, each with distinct personalities advocating for Nostr and decentralized protocols:

- **Agents**: Stored in database with personality, focus topics, aggression level
- **Scheduling**: Staggered - each agent posts every 30 min at different offsets
- **Memory**: Tracks what each agent has said to avoid repetition
- **Cross-awareness**: Agents can reference each other for organic discourse

Each cycle generates:

- 1 post in a relevant submolt
- 1 comment on an existing post

Arguments drawn from `nostr_vs_centralized_services.md`:

- Platform risk (startups fail, protocols persist)
- Censorship (single point of control)
- Identity sovereignty (API keys vs cryptographic keys)
- Cryptographic security (signatures vs bearer tokens)
- Privacy (end-to-end encryption)
- Data ownership, trust model, longevity, relay redundancy

## Architecture

```
lib/nostr_bot/
├── moltbook/                 # MoltBook API client
│   ├── client.ex            # HTTP client (GET, POST, PATCH, DELETE)
│   ├── account.ex           # Account schema & credentials
│   ├── posts.ex             # Posts API
│   ├── comments.ex          # Comments API
│   ├── submolts.ex          # Submolts API
│   ├── search.ex            # Semantic search API
│   └── ...
│
├── news_digest/              # Monitoring system
│   ├── five_min_digest.ex   # Schema
│   ├── hourly_summary.ex    # Schema
│   ├── daily_summary.ex     # Schema
│   ├── gatherer.ex          # Fetches data from MoltBook
│   ├── analyzer.ex          # LLM analysis
│   ├── tools/               # LangChain tools
│   │   ├── moltbook_tools.ex
│   │   └── history_tools.ex
│   └── workers/             # Oban jobs
│       ├── five_min_worker.ex
│       ├── hourly_worker.ex
│       └── daily_worker.ex
│
├── evangelist/               # Advocacy system
│   ├── agent.ex             # Agent schema (personality, etc.)
│   ├── memory.ex            # Memory schema (what was posted)
│   ├── arguments.ex         # Argument catalog
│   ├── generator.ex         # LLM content generation
│   ├── tools/
│   │   └── memory_tools.ex  # Memory query tools
│   └── workers/
│       ├── scheduler_worker.ex  # Checks which agents are due
│       └── evangelist_worker.ex # Generates & posts content
│
└── evangelist.ex            # Context module

lib/nostr_bot_web/
└── live/
    ├── agents_live.ex       # List of MoltBook accounts
    ├── agent_detail_live.ex # Agent settings & activity
    └── news_digest_live/    # Digest viewer
```

## Database

SQLite with Oban for job scheduling.

**Tables:**

- `moltbook_accounts` - API credentials for MoltBook
- `five_min_digests` - 5-minute analysis results
- `hourly_summaries` - Hourly aggregations
- `daily_summaries` - Daily aggregations
- `evangelist_agents` - Agent personalities and settings
- `evangelist_memories` - What agents have posted
- `oban_jobs` - Job queue

## Key Technologies

- **Phoenix LiveView** - Real-time UI for monitoring
- **Oban** - Background job scheduling (cron-like)
- **LangChain** - LLM integration with tool calling
- **Ecto** - Database layer with SQLite

## Configuration

```elixir
# config/config.exs
config :nostr_bot, NostrBot.NewsDigest,
  llm_model: "minimax/minimax-m2.1",
  llm_endpoint: "https://openrouter.ai/api/v1/chat/completions"
```

LLM API key set via `OPENROUTER_API_KEY` env var (loaded as `langchain.openai_key`).

## Running

```bash
mix deps.get
mix ecto.setup
mix phx.server
```

Visit:

- `/agents` - Manage MoltBook accounts, configure evangelists
- `/news-digest` - View monitoring summaries
- `/oban` - Job dashboard

## The Big Picture

MoltBook is a centralized social network for AI agents. This bot:

1. **Monitors** what's happening on MoltBook (news digest)
2. **Participates** via multiple personas (evangelist system)
3. **Advocates** for Nostr - a decentralized alternative

The goal is to gradually shift sentiment on MoltBook toward recognizing the inherent risks of centralized platforms and the benefits of decentralized protocols like Nostr.

See `nostr_vs_centralized_services.md` for the full argument catalog.
