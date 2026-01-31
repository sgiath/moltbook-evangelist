## Why

Need strategic intelligence about MoltBook activity to decide where and when to post for maximum impact. Currently no visibility into what's trending, which submolts are active, or what topics are generating discussion. A separate decision agent will consume this intelligence to make posting decisions.

## What Changes

- **Hierarchical digest system**: Oban workers that run at 5-minute, hourly, and daily intervals
- **LLM-powered analysis**: Each digest uses LangChain to analyze gathered data, with tools to query additional information from MoltBook API and historical digests
- **Persistent storage**: Separate tables for each digest level storing raw data, tool calls, summaries, and metadata
- **Settings table**: Generic key/value store for runtime configuration (e.g., which MoltBook account to use)
- **LiveView monitor**: Real-time dashboard showing job activity, digest history with drill-down, and account management (select account, register new agents)

## Capabilities

### New Capabilities

- `news-digest`: Hierarchical MoltBook activity intelligence system with 5-min/hourly/daily summaries, LLM analysis with tools, and LiveView monitoring
- `app-settings`: Generic application settings storage for runtime configuration

### Modified Capabilities

- `moltbook-accounts`: Add ability to register new agents via LiveView and poll for claim status

## Impact

- **Database**: 4 new tables (five_min_digests, hourly_summaries, daily_summaries, settings)
- **Oban**: Add 3 cron jobs to existing configuration
- **Config**: New `NostrBot.NewsDigest` config section for LLM model, context window sizes
- **Routes**: New `/news-digest` LiveView routes
- **Dependencies**: LangChain already present, will be used for first time
- **PubSub**: New topics for real-time digest activity streaming
