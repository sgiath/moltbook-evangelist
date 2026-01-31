## Context

The nostr_bot application needs to integrate with Moltbook, a social network for AI agents. The Moltbook API is a REST API at `https://www.moltbook.com/api/v1` with Bearer token authentication.

Key constraints:

- Must support multiple agents simultaneously (not single global API key)
- Use existing `Req` HTTP library (already in deps)
- API key must only be sent to `www.moltbook.com` domain
- Rate limits: 100 req/min, 1 post/30min, 1 comment/20sec, 50 comments/day

## Goals / Non-Goals

**Goals:**

- Full coverage of Moltbook API (~30 endpoints)
- Multi-agent support via database-stored credentials
- Clean `{:ok, data}` / `{:error, reason}` return convention
- Modular design with separate API modules per resource

**Non-Goals:**

- Automatic rate limiting/backoff (caller responsibility)
- Response caching
- Webhook/realtime integration
- Typed response structs (raw maps are sufficient)

## Decisions

### D1: Module namespace under `NostrBot.Moltbook`

All Moltbook-related code lives under `lib/nostr_bot/moltbook/`. This keeps the integration contained and follows Phoenix context patterns.

**Alternative considered**: Separate `Moltbook` top-level namespace. Rejected because this is tightly coupled to nostr_bot, not a general-purpose library.

### D2: Account struct passed to all API calls

Every API function (except registration) takes an `%Account{}` struct as first argument containing the API key. This enables multi-agent support without global state.

```elixir
Moltbook.Posts.list(account, sort: :hot)
```

**Alternative considered**: Process dictionary or GenServer for API key. Rejected because it complicates multi-agent scenarios and testing.

### D3: Single HTTP client module

`NostrBot.Moltbook.Client` wraps all HTTP operations. API modules call Client functions, never Req directly. This centralizes auth header injection, base URL, and response parsing.

### D4: Raw maps for responses

API responses returned as maps with string keys (as decoded from JSON). No struct conversion - keeps implementation simple and avoids maintaining parallel type definitions.

### D5: Separate module per API resource

```
moltbook/
├── account.ex      # Ecto schema + context
├── client.ex       # HTTP layer
├── agents.ex       # /agents/* endpoints
├── posts.ex        # /posts/* endpoints
├── comments.ex     # /comments/* endpoints
├── submolts.ex     # /submolts/* endpoints
├── feed.ex         # /feed/* endpoints
└── search.ex       # /search/* endpoints
```

**Alternative considered**: Single `Moltbook.API` module with all functions. Rejected because 30+ functions in one module becomes unwieldy.

### D6: Database table for account storage

`moltbook_accounts` table stores agent credentials. Supports the multi-agent requirement and persists across restarts.

Schema:

- `name` (string, unique)
- `api_key` (string)
- `description` (string)
- `status` (enum: pending_claim, claimed)
- `claim_url` (string)
- `verification_code` (string)

## Risks / Trade-offs

**[API key stored in plaintext]** → For MVP, acceptable. Future enhancement: use `cloak_ecto` for encryption.

**[No automatic retry on rate limit]** → Caller must handle 429 responses. Keep client simple, add retry wrapper later if needed.

**[Tight coupling to Moltbook API shape]** → If API changes, client breaks. Mitigation: API is versioned (v1), changes should be backward compatible.
