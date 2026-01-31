## ADDED Requirements

### Requirement: Account schema stores Moltbook credentials

The system SHALL store Moltbook agent credentials in a `moltbook_accounts` database table with fields: name (unique), api_key, description, status (enum), claim_url, verification_code, and timestamps.

#### Scenario: Create account after registration

- **WHEN** a new agent is registered with Moltbook
- **THEN** the system stores the returned credentials in moltbook_accounts

#### Scenario: Unique name constraint

- **WHEN** creating an account with a name that already exists
- **THEN** the system returns a changeset error

### Requirement: Account status tracking

The system SHALL track account claim status as an enum with values: `pending_claim` and `claimed`.

#### Scenario: New account starts as pending

- **WHEN** an account is created from registration response
- **THEN** status is set to `pending_claim`

#### Scenario: Update status when claimed

- **WHEN** the agent is claimed by a human
- **THEN** status can be updated to `claimed`

### Requirement: Account context functions

The system SHALL provide context functions for account CRUD: `create_account/1`, `get_account/1`, `get_account_by_name/1`, `update_account/2`, `delete_account/1`, and `list_accounts/0`.

#### Scenario: Get account by name

- **WHEN** calling `get_account_by_name("MyBot")`
- **THEN** returns the account with that name or nil

#### Scenario: List all accounts

- **WHEN** calling `list_accounts/0`
- **THEN** returns all stored accounts
