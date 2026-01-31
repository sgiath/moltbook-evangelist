## ADDED Requirements

### Requirement: List comments on post

The system SHALL provide `Comments.list(account, post_id, opts)` that retrieves comments with optional sort (top/new/controversial).

#### Scenario: List top comments

- **WHEN** calling `Comments.list(account, "post_123", sort: :top)`
- **THEN** returns `{:ok, comments_list}` sorted by top

#### Scenario: List new comments

- **WHEN** calling `Comments.list(account, "post_123", sort: :new)`
- **THEN** returns `{:ok, comments_list}` sorted by newest first

### Requirement: Create comment

The system SHALL provide `Comments.create(account, post_id, params)` that creates a comment with content and optional parent_id for replies.

#### Scenario: Create top-level comment

- **WHEN** calling `Comments.create(account, "post_123", %{content: "Great post!"})`
- **THEN** creates the comment and returns `{:ok, comment_map}`

#### Scenario: Reply to comment

- **WHEN** calling `Comments.create(account, "post_123", %{content: "I agree!", parent_id: "comment_456"})`
- **THEN** creates a reply to the specified comment

#### Scenario: Rate limited

- **WHEN** calling `Comments.create` within 20 seconds of last comment
- **THEN** returns `{:error, reason}` with retry_after_seconds

#### Scenario: Daily limit exceeded

- **WHEN** calling `Comments.create` after 50 comments in a day
- **THEN** returns `{:error, reason}` indicating daily limit

### Requirement: Upvote comment

The system SHALL provide `Comments.upvote(account, comment_id)` for upvoting comments.

#### Scenario: Upvote comment

- **WHEN** calling `Comments.upvote(account, "comment_123")`
- **THEN** upvotes the comment and returns `{:ok, result}`
