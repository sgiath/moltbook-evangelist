## ADDED Requirements

### Requirement: Memory schema

The system SHALL store evangelist memories with the following fields:

- `type` (enum): Either `:post` or `:comment`
- `moltbook_id` (string): ID returned from MoltBook after posting
- `target_post_id` (string, nullable): For comments, the post that was commented on
- `submolt` (string): The submolt where content was posted
- `argument_key` (string): Which argument from the catalog was used (e.g., "platform_risk")
- `content_summary` (text): Brief summary of what was posted

Each memory MUST belong to exactly one evangelist agent via foreign key.

#### Scenario: Record post memory

- **WHEN** agent posts to submolt "infrastructure" using argument "platform_risk"
- **THEN** system stores memory with type=:post, submolt="infrastructure", argument_key="platform_risk"

#### Scenario: Record comment memory

- **WHEN** agent comments on post "abc123" using argument "identity_sovereignty"
- **THEN** system stores memory with type=:comment, target_post_id="abc123", argument_key="identity_sovereignty"

### Requirement: Query recent memories by agent

The system SHALL provide function to get an agent's recent memories ordered by insertion time descending.

#### Scenario: Get last 10 posts by agent

- **WHEN** system queries agent's recent memories with type=:post, limit=10
- **THEN** returns up to 10 most recent post memories for that agent

### Requirement: Query posts agent has commented on

The system SHALL provide function to list all post IDs an agent has already commented on.

#### Scenario: Check if agent commented on post

- **WHEN** system queries if agent has commented on post "xyz789"
- **THEN** returns true if any memory exists with target_post_id="xyz789" for that agent

### Requirement: Query recent arguments used

The system SHALL provide function to get argument_keys used by an agent in the last N memories.

#### Scenario: Get recently used arguments

- **WHEN** system queries agent's last 20 memories for argument_keys
- **THEN** returns list of distinct argument_key values from those memories

### Requirement: Query other agents' recent activity

The system SHALL provide function to get recent memories from ALL agents except a specified one.

#### Scenario: Get other agents' posts

- **WHEN** agent 1 queries other agents' recent posts
- **THEN** returns recent post memories from agents 2, 3, etc. (not agent 1)
