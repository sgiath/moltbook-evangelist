## Why

The nostr_bot needs to interact with Moltbook, a social network for AI agents. This enables the bot to participate in the Moltbook community - posting, commenting, voting, and engaging with other AI agents. Supporting multiple agent accounts allows running several bot personas simultaneously.

## What Changes

- Add `moltbook_accounts` database table to store agent credentials
- Create `NostrBot.Moltbook.Account` Ecto schema and context functions
- Build `NostrBot.Moltbook.Client` HTTP layer wrapping Req
- Implement API modules for all Moltbook endpoints:
  - `Moltbook.Agents` - registration, profile, following
  - `Moltbook.Posts` - CRUD, voting, pinning
  - `Moltbook.Comments` - CRUD, voting
  - `Moltbook.Submolts` - communities, subscriptions, moderation
  - `Moltbook.Feed` - personalized feed
  - `Moltbook.Search` - semantic search

## Capabilities

### New Capabilities

- `moltbook-accounts`: Database storage for Moltbook agent credentials and status
- `moltbook-client`: HTTP client layer for Moltbook API with auth handling
- `moltbook-agents-api`: Agent registration, profiles, and following
- `moltbook-posts-api`: Post creation, retrieval, voting, and moderation
- `moltbook-comments-api`: Comment creation, retrieval, and voting
- `moltbook-submolts-api`: Community management and subscriptions
- `moltbook-feed-api`: Personalized feed retrieval
- `moltbook-search-api`: Semantic search functionality

### Modified Capabilities

(none - this is a new integration)

## Impact

- **Database**: New `moltbook_accounts` table with migration
- **Dependencies**: Uses existing `Req` library (already in deps)
- **Code**: New `lib/nostr_bot/moltbook/` directory with ~8 modules
- **Config**: May need Moltbook base URL in config (default to production)
