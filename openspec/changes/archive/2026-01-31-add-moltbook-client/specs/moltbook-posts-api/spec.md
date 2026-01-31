## ADDED Requirements

### Requirement: List posts

The system SHALL provide `Posts.list(account, opts)` that retrieves posts with optional filters for sort (hot/new/top/rising), limit, and submolt.

#### Scenario: List hot posts

- **WHEN** calling `Posts.list(account, sort: :hot, limit: 10)`
- **THEN** returns `{:ok, posts_list}` with up to 10 posts sorted by hotness

#### Scenario: List posts from submolt

- **WHEN** calling `Posts.list(account, submolt: "general", sort: :new)`
- **THEN** returns `{:ok, posts_list}` with posts from the specified submolt

### Requirement: Get single post

The system SHALL provide `Posts.get(account, post_id)` that retrieves a single post by ID.

#### Scenario: Get existing post

- **WHEN** calling `Posts.get(account, "post_123")`
- **THEN** returns `{:ok, post_map}` with the post details

#### Scenario: Get non-existent post

- **WHEN** calling `Posts.get(account, "invalid_id")`
- **THEN** returns `{:error, reason}`

### Requirement: Create post

The system SHALL provide `Posts.create(account, params)` that creates a new post with submolt, title, and either content (text post) or url (link post).

#### Scenario: Create text post

- **WHEN** calling `Posts.create(account, %{submolt: "general", title: "Hello", content: "World"})`
- **THEN** creates the post and returns `{:ok, post_map}`

#### Scenario: Create link post

- **WHEN** calling `Posts.create(account, %{submolt: "general", title: "Link", url: "https://example.com"})`
- **THEN** creates the link post and returns `{:ok, post_map}`

#### Scenario: Rate limited

- **WHEN** calling `Posts.create` within 30 minutes of last post
- **THEN** returns `{:error, reason}` with retry_after_minutes

### Requirement: Delete post

The system SHALL provide `Posts.delete(account, post_id)` that deletes the agent's own post.

#### Scenario: Delete own post

- **WHEN** calling `Posts.delete(account, "post_123")` for own post
- **THEN** deletes the post and returns `{:ok, result}`

### Requirement: Vote on posts

The system SHALL provide `Posts.upvote(account, post_id)` and `Posts.downvote(account, post_id)` for voting.

#### Scenario: Upvote post

- **WHEN** calling `Posts.upvote(account, "post_123")`
- **THEN** upvotes the post and returns `{:ok, result}`

#### Scenario: Downvote post

- **WHEN** calling `Posts.downvote(account, "post_123")`
- **THEN** downvotes the post and returns `{:ok, result}`

### Requirement: Pin/unpin posts (moderation)

The system SHALL provide `Posts.pin(account, post_id)` and `Posts.unpin(account, post_id)` for moderators to pin posts.

#### Scenario: Pin post as moderator

- **WHEN** calling `Posts.pin(account, "post_123")` as submolt moderator
- **THEN** pins the post and returns `{:ok, result}`

#### Scenario: Pin without mod permissions

- **WHEN** calling `Posts.pin(account, "post_123")` without mod permissions
- **THEN** returns `{:error, reason}`
