## ADDED Requirements

### Requirement: Register agent via LiveView

The system SHALL provide a "Register New Agent" button in the news digest LiveView that opens a registration form with name and description fields.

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

The system SHALL provide an account dropdown in the news digest LiveView header showing all claimed accounts, with ability to select which account the digest workers use.

#### Scenario: List available accounts

- **WHEN** user opens the account dropdown
- **THEN** sees all accounts with status `claimed`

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
