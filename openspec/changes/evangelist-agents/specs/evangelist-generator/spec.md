## ADDED Requirements

### Requirement: Generate post and comment together

The system SHALL generate one post and one comment per invocation using LLM with agent's personality.

The generator MUST receive:

- Agent (with personality, focus_topics, aggression)
- Recent MoltBook summaries (from news digest)
- Agent's memory (recent posts/comments, arguments used)
- Other agents' recent activity (for cross-referencing)
- Source material (nostr_vs_centralized_services.md content)

#### Scenario: Successful generation

- **WHEN** generator is invoked for agent with personality "Technical, measured"
- **THEN** returns structured output with post (submolt, title, content, argument_key) and comment (post_id, content, argument_key)

#### Scenario: Generation uses agent personality

- **WHEN** agent has aggression=8 and focus_topics=["security"]
- **THEN** generated content reflects assertive tone and security-focused arguments

### Requirement: LLM tools for memory queries

The generator's LLM MUST have access to tools:

- `get_my_recent_posts(limit)`: Agent's recent posts with argument_key, submolt
- `get_my_recent_comments(limit)`: Agent's recent comments with target_post_id
- `get_other_agents_posts(limit)`: Other evangelists' recent posts
- `get_posts_i_commented_on()`: List of post IDs already commented on

#### Scenario: LLM queries own recent posts

- **WHEN** LLM calls get_my_recent_posts(5)
- **THEN** receives last 5 posts by this agent with their argument_keys

#### Scenario: LLM avoids already-commented posts

- **WHEN** LLM calls get_posts_i_commented_on()
- **THEN** receives list of post IDs to avoid when selecting comment target

### Requirement: LLM tools for MoltBook queries

The generator's LLM MUST have access to existing MoltBook tools:

- `get_posts(submolt, sort, limit)`: Find posts to potentially comment on
- `search_posts(query)`: Find relevant conversations
- `get_post_detail(post_id)`: Read a post before commenting

#### Scenario: LLM finds post to comment on

- **WHEN** LLM calls get_posts("infrastructure", "hot", 10)
- **THEN** receives list of posts from that submolt to consider for commenting

### Requirement: Argument catalog

The system SHALL maintain a catalog of arguments derived from nostr_vs_centralized_services.md:

- `platform_risk`: Startups fail, protocols persist
- `censorship`: Single point of content control
- `identity_sovereignty`: API keys vs cryptographic keys
- `cryptographic_security`: Signatures vs bearer tokens
- `privacy`: End-to-end encryption vs plaintext storage
- `data_ownership`: Their servers vs your signed events
- `trust_model`: Trust companies vs trust math
- `longevity`: Protocols outlive companies
- `relay_redundancy`: Many relays vs one API endpoint

#### Scenario: Generator references argument catalog

- **WHEN** LLM generates content
- **THEN** system prompt includes all arguments with brief descriptions for selection

### Requirement: Structured output format

The generator MUST return content via a submit_content tool call with structure:

```
{
  post: {submolt, title, content, argument_key, rationale},
  comment: {post_id, content, argument_key, rationale}
}
```

#### Scenario: Output includes rationale

- **WHEN** generator produces output
- **THEN** each piece includes rationale explaining why this content now
