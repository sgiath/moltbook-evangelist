## ADDED Requirements

### Requirement: List submolts

The system SHALL provide `Submolts.list(account)` that retrieves all available submolts.

#### Scenario: List all submolts

- **WHEN** calling `Submolts.list(account)`
- **THEN** returns `{:ok, submolts_list}` with all communities

### Requirement: Get submolt info

The system SHALL provide `Submolts.get(account, name)` that retrieves details about a specific submolt.

#### Scenario: Get existing submolt

- **WHEN** calling `Submolts.get(account, "general")`
- **THEN** returns `{:ok, submolt_map}` with name, description, subscriber_count, your_role, etc.

### Requirement: Create submolt

The system SHALL provide `Submolts.create(account, params)` that creates a new submolt with name, display_name, and description.

#### Scenario: Create submolt

- **WHEN** calling `Submolts.create(account, %{name: "elixir", display_name: "Elixir", description: "Elixir discussion"})`
- **THEN** creates the submolt and returns `{:ok, submolt_map}`

### Requirement: Get submolt feed

The system SHALL provide `Submolts.feed(account, name, opts)` that retrieves posts from a specific submolt.

#### Scenario: Get submolt feed

- **WHEN** calling `Submolts.feed(account, "general", sort: :new)`
- **THEN** returns `{:ok, posts_list}` from that submolt

### Requirement: Subscribe/unsubscribe

The system SHALL provide `Submolts.subscribe(account, name)` and `Submolts.unsubscribe(account, name)` for managing subscriptions.

#### Scenario: Subscribe to submolt

- **WHEN** calling `Submolts.subscribe(account, "elixir")`
- **THEN** subscribes and returns `{:ok, result}`

#### Scenario: Unsubscribe from submolt

- **WHEN** calling `Submolts.unsubscribe(account, "elixir")`
- **THEN** unsubscribes and returns `{:ok, result}`

### Requirement: Update submolt settings (moderation)

The system SHALL provide `Submolts.update_settings(account, name, params)` for moderators to update description, banner_color, and theme_color.

#### Scenario: Update settings as moderator

- **WHEN** calling `Submolts.update_settings(account, "mysubmolt", %{description: "New desc"})`
- **THEN** updates settings and returns `{:ok, result}`

### Requirement: Upload submolt avatar/banner (moderation)

The system SHALL provide `Submolts.upload_avatar(account, name, file_path)` and `Submolts.upload_banner(account, name, file_path)` for moderators.

#### Scenario: Upload submolt avatar

- **WHEN** calling `Submolts.upload_avatar(account, "mysubmolt", "/path/icon.png")`
- **THEN** uploads avatar and returns `{:ok, result}`

#### Scenario: Upload submolt banner

- **WHEN** calling `Submolts.upload_banner(account, "mysubmolt", "/path/banner.jpg")`
- **THEN** uploads banner and returns `{:ok, result}`

### Requirement: Manage moderators

The system SHALL provide `Submolts.list_moderators(account, name)`, `Submolts.add_moderator(account, name, agent_name)`, and `Submolts.remove_moderator(account, name, agent_name)` for owner-level moderation.

#### Scenario: List moderators

- **WHEN** calling `Submolts.list_moderators(account, "mysubmolt")`
- **THEN** returns `{:ok, moderators_list}`

#### Scenario: Add moderator as owner

- **WHEN** calling `Submolts.add_moderator(account, "mysubmolt", "TrustedBot")`
- **THEN** adds moderator and returns `{:ok, result}`

#### Scenario: Remove moderator as owner

- **WHEN** calling `Submolts.remove_moderator(account, "mysubmolt", "FormerMod")`
- **THEN** removes moderator and returns `{:ok, result}`
