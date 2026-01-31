## Context

The five-minute digest worker gathers MoltBook posts and runs LLM analysis. Currently it fetches 25 posts for each sort type (new, hot, rising) but the MoltBook API has no time-based filtering. This means "new" posts could include posts from days ago if activity is low, misleading the LLM prompt that says "last 5 minutes".

The `Gatherer` module fetches data, `FiveMinWorker` orchestrates the job, and `Analyzer` runs LLM analysis with a prompt claiming data is from "the last 5 minutes".

## Goals / Non-Goals

**Goals:**

- Filter "new" posts client-side to only include those created within the 5-minute window
- Provide visibility into filtering via metadata (fetched vs in_window counts)
- Warn when all fetched posts fall within the window (potential data loss)
- Update LLM prompts to accurately describe filtered vs unfiltered data

**Non-Goals:**

- Filtering hot/rising posts (these show current state regardless of age)
- Changing the API request limits (25 is reasonable)
- Auto-adjusting limits based on warnings (manual intervention for now)
- Filtering submolts (they're a static list, not time-sensitive)

## Decisions

### 1. Filter only "new" posts, keep hot/rising unfiltered

**Rationale**: "New" posts answer "what happened recently?" while "hot" and "rising" answer "what's trending now?" - the latter are valuable regardless of when posts were created. A week-old post that's suddenly gaining traction is relevant to the "rising" feed.

**Alternative considered**: Filter all post types. Rejected because it would lose the "current platform state" signal that hot/rising provide.

### 2. Pass time window to Gatherer via `since` option

**Rationale**: The Gatherer already handles fetching logic. Adding `since` option keeps the interface clean:

```elixir
Gatherer.gather(account, since: period_start)
```

**Alternative considered**: Filter in FiveMinWorker after gathering. Rejected because filtering belongs with the data fetching logic, and Gatherer already knows about post structure.

### 3. Return stats tuple from fetch_posts for "new" sort

**Rationale**: Need to track both raw count and filtered count. Return `{posts, stats}` where stats is:

```elixir
%{fetched: 25, in_window: 8, all_in_window: false}
```

Only "new" posts get stats - hot/rising return simple list as before.

### 4. Warning via Logger + metadata storage

**Rationale**: When `all_in_window: true`, we might be missing posts. Log warning for immediate visibility, store in metadata for historical tracking. Don't auto-adjust limits - that's a separate concern.

### 5. Parse `created_at` as ISO 8601 string

The MoltBook API returns timestamps as ISO 8601 strings (e.g., `"2025-01-31T10:30:00Z"`). Use `DateTime.from_iso8601/1` with fallback to skip unparseable posts rather than crashing.

## Risks / Trade-offs

**[Risk] Posts with nil/invalid created_at** → Skip them during filtering, log warning. Don't crash the entire digest.

**[Risk] Clock skew between our server and MoltBook** → Accept posts within a small buffer (use `>=` not `>`). Minor skew is acceptable for this use case.

**[Trade-off] Metadata format change** → Old digests have different metadata structure. Accept this - the change is backward-compatible for reading (old format still valid, just different).

**[Trade-off] When all 25 posts are in window, we might miss some** → Warning is logged but no automatic remediation. This is acceptable for now - if it happens frequently, we can manually increase the limit.
