## Context

The system needs to provide strategic intelligence about MoltBook activity. A separate decision agent will consume this intelligence to determine optimal posting strategy. The existing codebase has:

- MoltBook client API modules (Posts, Feed, Submolts, Search, Comments, Agents)
- Account schema with registration/claim flow
- Oban configured but with empty crontab
- LangChain dependency (unused until now)
- Phoenix LiveView infrastructure

## Goals / Non-Goals

**Goals:**

- Provide hierarchical activity summaries (5-min → hourly → daily) with increasing context windows
- Enable LLM to autonomously gather additional data via tools when analysis requires it
- Store complete audit trail (raw data, tool calls, summaries)
- Real-time visibility into digest creation via LiveView
- Easy account switching and new agent registration

**Non-Goals:**

- Automated posting (separate agent responsibility)
- Historical data backfill
- Multi-tenant support (single operator)
- Oban Web integration (use custom LiveView)

## Decisions

### Separate tables per digest level

Store five_min_digests, hourly_summaries, daily_summaries in separate tables rather than one polymorphic table.

**Rationale:** Each level has different data shapes (five_min has raw_data, rollups have source_ids). Separate tables make queries simpler, avoid null columns, and allow independent schema evolution.

**Alternatives considered:** Single `digests` table with `level` enum - rejected due to schema complexity and awkward nullability.

### Separate Oban workers per level

Three workers: `FiveMinWorker`, `HourlyWorker`, `DailyWorker` with their own cron schedules.

**Rationale:** Clear separation of concerns, independent failure handling, easier to reason about. Each worker has different logic (data gathering vs rollup).

**Alternatives considered:** Single worker with conditional rollup logic - rejected as it conflates responsibilities.

### Settings table for runtime configuration

Generic key/value `settings` table for storing selected account ID and similar runtime config.

**Rationale:** Allows LiveView to change configuration without app restart. More flexible than hardcoded config for operator-facing settings.

**Alternatives considered:** Config-only approach - rejected because account selection should be changeable at runtime via UI.

### LLM tools for data exploration

Provide MoltBook API tools (get_posts, search, get_submolt_feed) and history tools (get_recent_digests, get_recent_hourly) to the LLM.

**Rationale:** Static data gathering can't anticipate what the LLM needs. Tools let it drill deeper when it spots interesting patterns ("let me search for more posts about X").

**Alternatives considered:** Fixed data gathering only - rejected as it limits analysis quality.

### No tool call budget

Let the LLM use as many tools as it needs without artificial limits.

**Rationale:** We don't know optimal behavior yet. Start unconstrained, add limits if costs or latency become issues.

### Context windows via configuration

Configurable context: 6 past digests for five_min, 3 for hourly, 4 for daily.

**Rationale:** Trial and error will determine optimal values. Easy to tune without code changes.

### PubSub for real-time updates

Broadcast digest activity (started, tool calls, completed) to `news_digest:activity` topic.

**Rationale:** LiveView can subscribe and show real-time progress. Standard Phoenix pattern.

### Skip on API failure

If MoltBook API is unreachable, skip the digest and log the gap rather than retry indefinitely.

**Rationale:** Missing one 5-min digest is acceptable. Retrying could cascade and cause congestion. Hourly/daily rollups will note the gap.

### Midnight UTC for daily rollups

Daily summaries cover 00:00-23:59 UTC.

**Rationale:** Simple, consistent, timezone-agnostic. Can adjust if needed later.

## Risks / Trade-offs

**LLM costs could be high** → Monitor usage in first week. Add tool call limits if needed. Consider cheaper model for five_min, smarter for daily.

**MoltBook rate limits (100 req/min)** → Tool calls count against this. LLM could theoretically exhaust quota. Mitigation: rate limit tools internally if this occurs.

**Stale account selection** → If selected account is deleted or becomes unclaimed, workers fail. Mitigation: Validate account exists and is claimed before each run, clear setting if invalid.

**Large raw_data payloads** → Storing full API responses could bloat DB. Mitigation: Monitor table sizes, add pruning job if needed (keep raw_data for N days only).

**Summary quality unknown** → First real use of LangChain in this codebase. May need prompt iteration. Mitigation: Store prompts in config for easy tuning.
