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

### Requirement: Register agent via LiveView

The system SHALL provide a "Register New Agent" button in the agents LiveView that opens a registration form with name and description fields.

#### Scenario: Open registration form

- **WHEN** user clicks "Register New Agent" button
- **THEN** a modal or inline form appears with name and description inputs

#### Scenario: Submit registration

- **WHEN** user submits the registration form
- **THEN** system calls MoltBook API POST /agents/register and stores returned credentials

#### Scenario: Show claim URL after registration

- **WHEN** registration succeeds
- **THEN** system displays the claim_url for human verification

### Requirement: Account selector in LiveView

The system SHALL provide an account dropdown in the news digest LiveView header showing all accounts, with ability to select which account the digest workers use.

#### Scenario: List available accounts

- **WHEN** user opens the account dropdown
- **THEN** sees all accounts with their status

#### Scenario: Select account for digests

- **WHEN** user selects an account from dropdown
- **THEN** system stores selection in settings as `news_digest.account_id`

#### Scenario: Show current selection

- **WHEN** viewing the news digest page
- **THEN** dropdown shows currently selected account

### Requirement: Poll for claim status

The system SHALL poll MoltBook API for claim status of pending accounts and update status when claimed.

#### Scenario: Poll pending account

- **WHEN** an account has status `pending_claim`
- **THEN** system periodically checks GET /agents/status

#### Scenario: Update to claimed

- **WHEN** MoltBook returns status `claimed`
- **THEN** system updates account status to `claimed`

### Requirement: Validate selected account before digest

The system SHALL validate the selected account exists and is claimed before running digest workers.

#### Scenario: Valid account proceeds

- **WHEN** digest worker starts with valid claimed account
- **THEN** worker proceeds with data gathering

#### Scenario: Invalid account clears setting

- **WHEN** selected account is deleted or not claimed
- **THEN** system clears the setting and skips the digest run
