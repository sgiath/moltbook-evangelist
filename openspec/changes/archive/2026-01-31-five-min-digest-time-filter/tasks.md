## 1. Gatherer Time Filtering

- [x] 1.1 Update `Gatherer.gather/2` to accept `since` option and pass to `fetch_posts`
- [x] 1.2 Add `filter_posts_by_time/2` helper that filters posts by `created_at >= since`
- [x] 1.3 Add `parse_created_at/1` helper with fallback for nil/invalid timestamps
- [x] 1.4 Update `fetch_posts/3` to filter "new" posts and return `{posts, stats}` tuple
- [x] 1.5 Keep hot/rising posts unfiltered, returning simple list

## 2. Metadata and Warnings

- [x] 2.1 Update `FiveMinWorker.run_digest/1` to pass `since: period_start` to gatherer
- [x] 2.2 Update `FiveMinWorker.build_metadata/1` to handle new stats format for "new" posts
- [x] 2.3 Add warning log when `all_in_window: true` for new posts
- [x] 2.4 Include `warnings` array in metadata when high activity detected

## 3. LLM Prompt Accuracy

- [x] 3.1 Update analyzer prompt to clarify "new" posts are filtered to 5-min window
- [x] 3.2 Update prompt to note hot/rising show current platform state (any age)

## 4. Testing

- [x] 4.1 Add test for filtering posts by time window
- [x] 4.2 Add test for handling nil/invalid created_at gracefully
- [x] 4.3 Add test for all_in_window warning scenario
- [x] 4.4 Run `mix check --fix` and ensure all tests pass
