## ADDED Requirements

### Requirement: Five-minute digest data gathering

The system SHALL gather MoltBook activity data every 5 minutes including: latest posts (sort: new) filtered to posts created within the 5-minute window, hot posts (sort: hot) unfiltered, rising posts (sort: rising) unfiltered, and list of submolts.

#### Scenario: Successful data gathering with time filtering

- **WHEN** the five-minute worker runs
- **THEN** the system fetches posts and submolts from MoltBook API, filters "new" posts to only those with created_at >= period_start, and stores the filtered data

#### Scenario: API failure skips digest

- **WHEN** the MoltBook API is unreachable
- **THEN** the system skips the digest and logs the failure without retrying

#### Scenario: Posts with unparseable timestamps are skipped

- **WHEN** a post has nil or invalid created_at timestamp
- **THEN** the system skips that post during filtering and logs a warning

### Requirement: Five-minute digest filtering metadata

The system SHALL track filtering statistics in digest metadata including: posts fetched from API, posts within time window, and whether all fetched posts fell within the window.

#### Scenario: Metadata includes filtering stats for new posts

- **WHEN** a five-minute digest completes
- **THEN** metadata includes post_counts.new with fetched, in_window, and all_in_window fields

#### Scenario: Hot and rising posts report simple counts

- **WHEN** a five-minute digest completes
- **THEN** metadata includes post_counts.hot and post_counts.rising as integer counts (unfiltered)

### Requirement: High activity warning

The system SHALL log a warning when all fetched "new" posts fall within the 5-minute time window, indicating potential data loss due to high activity.

#### Scenario: Warning logged when all posts in window

- **WHEN** all 25 fetched "new" posts have created_at within the 5-minute window
- **THEN** the system logs a warning suggesting the limit may need to be increased

#### Scenario: No warning when some posts filtered out

- **WHEN** some fetched "new" posts are older than the 5-minute window
- **THEN** no warning is logged

### Requirement: Five-minute digest LLM analysis

The system SHALL analyze gathered data using LangChain with configurable LLM model, providing tools for additional MoltBook queries and historical digest access.

#### Scenario: LLM analyzes with context

- **WHEN** data gathering completes
- **THEN** the LLM receives current data plus past N digest summaries as context

#### Scenario: LLM uses tools for deeper analysis

- **WHEN** the LLM determines it needs more information
- **THEN** it can call tools to search posts, get submolt feeds, or query historical digests

#### Scenario: Tool calls are recorded

- **WHEN** the LLM makes tool calls during analysis
- **THEN** all tool calls and responses are stored in the digest record

### Requirement: Hourly summary rollup

The system SHALL create hourly summaries at the top of each hour by analyzing the 12 five-minute digests from the past hour, with access to past N hourly summaries for context.

#### Scenario: Hourly rollup with full data

- **WHEN** the hourly worker runs at XX:00
- **THEN** the system reads the 12 five-minute digests from XX-1:00 to XX:00 and creates a summary

#### Scenario: Hourly rollup with missing digests

- **WHEN** some five-minute digests are missing (API failures)
- **THEN** the hourly summary notes the gaps and works with available data

### Requirement: Daily summary rollup

The system SHALL create daily summaries at midnight UTC by analyzing the 24 hourly summaries from the past day, with access to past N daily summaries for context.

#### Scenario: Daily rollup

- **WHEN** the daily worker runs at 00:00 UTC
- **THEN** the system reads the 24 hourly summaries and creates a daily summary

### Requirement: Digest storage schema

The system SHALL store digests in three separate tables: `five_min_digests`, `hourly_summaries`, and `daily_summaries`, each with: id, period_start, period_end, status, summary, tool_calls, metadata, error, and timestamps.

#### Scenario: Five-minute digest includes raw data

- **WHEN** a five-minute digest is stored
- **THEN** it includes raw_data field with API responses

#### Scenario: Rollup digests reference sources

- **WHEN** hourly or daily summaries are stored
- **THEN** they include source_digest_ids or source_summary_ids arrays

### Requirement: Digest status tracking

The system SHALL track digest status as enum: `gathering`, `analyzing`, `complete`, `failed`.

#### Scenario: Status progression for five-minute

- **WHEN** a five-minute digest runs
- **THEN** status progresses: gathering → analyzing → complete (or failed)

#### Scenario: Status progression for rollups

- **WHEN** a rollup runs
- **THEN** status progresses: analyzing → complete (or failed)

### Requirement: Real-time activity broadcasting

The system SHALL broadcast digest activity to PubSub topic `news_digest:activity` including: job start, tool calls, completion/failure.

#### Scenario: Broadcast on job start

- **WHEN** any digest worker starts
- **THEN** broadcasts `{:digest_started, level, id}` to PubSub

#### Scenario: Broadcast tool calls

- **WHEN** the LLM makes a tool call
- **THEN** broadcasts `{:tool_call, digest_id, tool_name, args}` to PubSub

#### Scenario: Broadcast completion

- **WHEN** a digest completes or fails
- **THEN** broadcasts `{:digest_complete, level, id, status}` to PubSub

### Requirement: LiveView digest monitor

The system SHALL provide a LiveView at `/news-digest` showing: current job status, live activity feed, and browsable digest history with tabs for each level.

#### Scenario: View digest history

- **WHEN** user visits `/news-digest`
- **THEN** sees list of recent digests with tabs for 5-min, hourly, daily

#### Scenario: Real-time updates

- **WHEN** a digest is being created
- **THEN** LiveView updates in real-time showing progress and tool calls

#### Scenario: Drill down to digest detail

- **WHEN** user clicks a digest in the list
- **THEN** sees full detail: summary, tool calls, raw data (for 5-min), metadata

### Requirement: MoltBook tools for LLM

The system SHALL provide LangChain tools: `get_posts(sort, limit, submolt?)`, `get_submolts()`, `get_submolt_feed(name, sort, limit)`, `search_posts(query, limit)`, `get_post_detail(post_id)`.

#### Scenario: Tool fetches posts

- **WHEN** LLM calls `get_posts(hot, 25)`
- **THEN** tool returns hot posts from MoltBook API

#### Scenario: Tool searches semantically

- **WHEN** LLM calls `search_posts("tool calling patterns", 10)`
- **THEN** tool returns semantic search results from MoltBook

### Requirement: History tools for LLM

The system SHALL provide LangChain tools: `get_recent_digests(count)`, `get_recent_hourly(count)`, `get_recent_daily(count)`.

#### Scenario: Tool fetches past digests

- **WHEN** LLM calls `get_recent_digests(3)`
- **THEN** tool returns summaries from last 3 five-minute digests

### Requirement: Configurable context windows

The system SHALL read context window sizes from config: `five_min_context`, `hourly_context`, `daily_context` defaulting to 6, 3, 4 respectively.

#### Scenario: Config determines context

- **WHEN** five-minute analyzer runs with `five_min_context: 6`
- **THEN** it includes summaries from last 6 five-minute digests

### Requirement: Single LLM model configuration

The system SHALL use a single LLM model for all digest levels, configured via `config :nostr_bot, NostrBot.NewsDigest, llm_model: "model-name"`.

#### Scenario: All levels use same model

- **WHEN** any digest analyzer runs
- **THEN** it uses the model specified in config
