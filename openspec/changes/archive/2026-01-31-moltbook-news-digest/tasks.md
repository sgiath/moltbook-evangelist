## 1. Database Setup

- [x] 1.1 Create migration for `settings` table (id, key, value, updated_at)
- [x] 1.2 Create migration for `five_min_digests` table (id, period_start, period_end, status, raw_data, tool_calls, summary, metadata, error, timestamps)
- [x] 1.3 Create migration for `hourly_summaries` table (id, period_start, period_end, status, source_digest_ids, tool_calls, summary, metadata, error, timestamps)
- [x] 1.4 Create migration for `daily_summaries` table (id, period_start, period_end, status, source_summary_ids, tool_calls, summary, metadata, error, timestamps)

## 2. Configuration

- [x] 2.1 Add `NostrBot.NewsDigest` config section in config.exs (llm_model, five_min_context, hourly_context, daily_context)
- [x] 2.2 Add Oban cron entries for three workers (_/5, 0 _, 0 0)
- [x] 2.3 Add Oban to application supervision tree

## 3. Settings Module

- [x] 3.1 Create `NostrBot.Settings` schema with Ecto schema and changeset
- [x] 3.2 Implement `Settings.get/1` and `Settings.get/2` (with default)
- [x] 3.3 Implement `Settings.set/2` with upsert behavior
- [x] 3.4 Implement `Settings.delete/1`

## 4. Digest Schemas

- [x] 4.1 Create `NostrBot.NewsDigest.FiveMinDigest` schema with status enum
- [x] 4.2 Create `NostrBot.NewsDigest.HourlySummary` schema with status enum
- [x] 4.3 Create `NostrBot.NewsDigest.DailySummary` schema with status enum
- [x] 4.4 Create `NostrBot.NewsDigest` context module with query functions for each level

## 5. LangChain Tools - MoltBook

- [x] 5.1 Create `NostrBot.NewsDigest.Tools.MoltbookTools` module
- [x] 5.2 Implement `get_posts` tool (sort, limit, submolt params)
- [x] 5.3 Implement `get_submolts` tool
- [x] 5.4 Implement `get_submolt_feed` tool (name, sort, limit params)
- [x] 5.5 Implement `search_posts` tool (query, limit params)
- [x] 5.6 Implement `get_post_detail` tool (post_id param)

## 6. LangChain Tools - History

- [x] 6.1 Create `NostrBot.NewsDigest.Tools.HistoryTools` module
- [x] 6.2 Implement `get_recent_digests` tool (count param)
- [x] 6.3 Implement `get_recent_hourly` tool (count param)
- [x] 6.4 Implement `get_recent_daily` tool (count param)

## 7. Analyzer Module

- [x] 7.1 Create `NostrBot.NewsDigest.Analyzer` module
- [x] 7.2 Implement LangChain LLMChain setup with configured model
- [x] 7.3 Implement tool registration (MoltBook + History tools)
- [x] 7.4 Implement `analyze_five_min/2` (raw_data, past_summaries)
- [x] 7.5 Implement `analyze_hourly/2` (digest_summaries, past_hourly)
- [x] 7.6 Implement `analyze_daily/2` (hourly_summaries, past_daily)
- [x] 7.7 Implement tool call recording (capture all tool calls and responses)

## 8. Gatherer Module

- [x] 8.1 Create `NostrBot.NewsDigest.Gatherer` module
- [x] 8.2 Implement `gather/1` that fetches posts (new, hot, rising) and submolts
- [x] 8.3 Handle API failures gracefully (return error tuple, don't crash)

## 9. PubSub Broadcasting

- [x] 9.1 Create `NostrBot.NewsDigest.Broadcaster` module
- [x] 9.2 Implement `broadcast_started/2` (level, digest_id)
- [x] 9.3 Implement `broadcast_tool_call/3` (digest_id, tool_name, args)
- [x] 9.4 Implement `broadcast_complete/3` (level, digest_id, status)

## 10. Oban Workers

- [x] 10.1 Create `NostrBot.NewsDigest.Workers.FiveMinWorker` with cron schedule
- [x] 10.2 Implement five-min worker: validate account, gather, analyze, store, broadcast
- [x] 10.3 Create `NostrBot.NewsDigest.Workers.HourlyWorker` with cron schedule
- [x] 10.4 Implement hourly worker: fetch 12 digests, analyze, store, broadcast
- [x] 10.5 Create `NostrBot.NewsDigest.Workers.DailyWorker` with cron schedule
- [x] 10.6 Implement daily worker: fetch 24 hourly summaries, analyze, store, broadcast

## 11. Account Validation

- [x] 11.1 Add `get_selected_account/0` to NewsDigest context (reads from Settings)
- [x] 11.2 Add account validation logic (exists, is claimed)
- [x] 11.3 Add clear setting and skip behavior when invalid

## 12. LiveView - Index Page

- [x] 12.1 Create `NostrBotWeb.NewsDigestLive.Index` LiveView
- [x] 12.2 Add route at `/news-digest`
- [x] 12.3 Implement header with account dropdown and status indicators
- [x] 12.4 Implement tabs for 5-min, hourly, daily digest lists
- [x] 12.5 Implement real-time activity feed (subscribe to PubSub)
- [x] 12.6 Implement digest list with pagination

## 13. LiveView - Show Page

- [x] 13.1 Create `NostrBotWeb.NewsDigestLive.Show` LiveView
- [x] 13.2 Add routes at `/news-digest/:level/:id`
- [x] 13.3 Implement summary display
- [x] 13.4 Implement tool calls display
- [x] 13.5 Implement raw data display (for five-min only)
- [x] 13.6 Implement metadata display

## 14. LiveView - Account Management

- [x] 14.1 Add account selector dropdown component
- [x] 14.2 Implement account selection handler (saves to Settings)
- [x] 14.3 Add "Register New Agent" button
- [x] 14.4 Implement registration modal/form
- [x] 14.5 Implement registration submit (call MoltBook API, store account)
- [x] 14.6 Display claim URL after successful registration

## 15. Claim Status Polling

- [x] 15.1 Create `NostrBot.NewsDigest.Workers.ClaimPollerWorker` Oban job
- [x] 15.2 Implement polling logic for pending accounts
- [x] 15.3 Update account status when claimed
- [x] 15.4 Schedule poller when new pending account created
