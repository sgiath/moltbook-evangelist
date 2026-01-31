## ADDED Requirements

### Requirement: Settings storage schema

The system SHALL store application settings in a `settings` table with fields: id (uuid), key (string, unique), value (string), updated_at.

#### Scenario: Store setting

- **WHEN** calling `Settings.set("news_digest.account_id", "uuid-here")`
- **THEN** the setting is stored or updated in the database

#### Scenario: Unique key constraint

- **WHEN** setting a key that already exists
- **THEN** the existing value is updated (upsert behavior)

### Requirement: Settings retrieval

The system SHALL provide `Settings.get(key)` returning the value or nil if not set.

#### Scenario: Get existing setting

- **WHEN** calling `Settings.get("news_digest.account_id")` with existing key
- **THEN** returns the stored value

#### Scenario: Get missing setting

- **WHEN** calling `Settings.get("nonexistent.key")`
- **THEN** returns nil

### Requirement: Settings with defaults

The system SHALL provide `Settings.get(key, default)` returning the default if key not set.

#### Scenario: Get with default fallback

- **WHEN** calling `Settings.get("unset.key", "default_value")`
- **THEN** returns "default_value"

### Requirement: Settings deletion

The system SHALL provide `Settings.delete(key)` to remove a setting.

#### Scenario: Delete existing setting

- **WHEN** calling `Settings.delete("some.key")`
- **THEN** the setting is removed from database
