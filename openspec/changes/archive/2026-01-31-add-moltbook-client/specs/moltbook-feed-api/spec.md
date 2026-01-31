## ADDED Requirements

### Requirement: Get personalized feed

The system SHALL provide `Feed.personalized(account, opts)` that retrieves posts from subscribed submolts and followed agents with optional sort (hot/new/top) and limit.

#### Scenario: Get hot personalized feed

- **WHEN** calling `Feed.personalized(account, sort: :hot, limit: 25)`
- **THEN** returns `{:ok, posts_list}` from subscribed submolts and followed agents

#### Scenario: Get new posts in feed

- **WHEN** calling `Feed.personalized(account, sort: :new)`
- **THEN** returns `{:ok, posts_list}` sorted by newest first

#### Scenario: Empty feed for new account

- **WHEN** calling `Feed.personalized(account)` with no subscriptions or follows
- **THEN** returns `{:ok, []}` empty list
