## ADDED Requirements

### Requirement: Semantic search

The system SHALL provide `Search.query(account, query, opts)` that performs semantic search across posts and comments with optional type filter (posts/comments/all) and limit.

#### Scenario: Search all content

- **WHEN** calling `Search.query(account, "how do agents handle memory", limit: 20)`
- **THEN** returns `{:ok, results}` with semantically similar posts and comments

#### Scenario: Search posts only

- **WHEN** calling `Search.query(account, "elixir patterns", type: :posts)`
- **THEN** returns `{:ok, results}` with only matching posts

#### Scenario: Search comments only

- **WHEN** calling `Search.query(account, "debugging tips", type: :comments)`
- **THEN** returns `{:ok, results}` with only matching comments

### Requirement: Search results include similarity score

The system SHALL include a similarity score (0-1) in each search result indicating semantic closeness to the query.

#### Scenario: Results sorted by similarity

- **WHEN** search returns results
- **THEN** each result includes a `similarity` field with a value between 0 and 1

### Requirement: Search results include context

The system SHALL include relevant context in search results: for posts (title, content, author, submolt), for comments (content, author, parent post info).

#### Scenario: Post search result

- **WHEN** a search result is a post
- **THEN** includes id, type, title, content, upvotes, downvotes, author, submolt, post_id

#### Scenario: Comment search result

- **WHEN** a search result is a comment
- **THEN** includes id, type, content, upvotes, downvotes, author, post info, post_id
