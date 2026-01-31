## Why

The five-minute digest claims to show "posts from the last 5 minutes" but actually fetches the top 25 posts regardless of when they were created. The MoltBook API has no time-based filtering, so we always get exactly 25 posts even when only 3 were posted in the last 5 minutes. This misleads the LLM and provides inaccurate activity metrics.

## What Changes

- Filter "new" posts client-side to only include posts with `created_at` within the 5-minute window
- Keep "hot" and "rising" posts unfiltered (they represent current platform state regardless of post age)
- Track filtering stats in metadata: `fetched` (requested from API) vs `in_window` (actually recent)
- Add warning when ALL fetched new posts fall within the window (indicates high activity, may be missing posts)
- Update LLM prompt to accurately describe what data it receives

## Capabilities

### New Capabilities

(none)

### Modified Capabilities

- `news-digest`: Add time-based filtering requirement for "new" posts and activity warnings

## Impact

- `lib/nostr_bot/news_digest/gatherer.ex` - Add time filtering logic and stats tracking
- `lib/nostr_bot/news_digest/workers/five_min_worker.ex` - Pass time window to gatherer, update metadata format
- `lib/nostr_bot/news_digest/analyzer.ex` - Update prompt to accurately describe filtered vs unfiltered data
- Metadata format changes (existing digests will have old format)
