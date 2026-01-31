## ADDED Requirements

### Requirement: Agent detail page route

The system SHALL expose a LiveView page at `/agents/:id` showing agent details.

#### Scenario: Navigate to agent detail

- **WHEN** user visits /agents/1
- **THEN** detail page loads for account with ID 1

#### Scenario: Invalid agent ID

- **WHEN** user visits /agents/999 (non-existent)
- **THEN** page shows 404 or redirects to /agents with error flash

### Requirement: Display account information

The detail page MUST show:

- Account name
- Account status (claimed/pending)
- Account description
- Created date
- Masked API key (show first/last 4 chars)

#### Scenario: Show account info

- **WHEN** detail page loads for account "TechRealist"
- **THEN** displays name, status badge, description, and creation date

### Requirement: Evangelist settings form

If account has an evangelist agent, the page MUST show editable form with:

- Personality (textarea)
- Focus topics (tag input or comma-separated text)
- Aggression (slider or number input 1-10)
- Schedule offset (dropdown: 0, 5, 10, 15, 20, 25 minutes)
- Active toggle

Form MUST save on submit and show success/error feedback.

#### Scenario: Edit personality

- **WHEN** admin changes personality text and clicks Save
- **THEN** agent is updated and success message shown

#### Scenario: Toggle active status

- **WHEN** admin toggles active from true to false
- **THEN** agent.active is set to false and agent stops running

### Requirement: Enable evangelist for account

If account does NOT have an evangelist agent, the page MUST show "Enable Evangelist" button.

Clicking it creates a new evangelist agent with default values:

- personality: ""
- focus_topics: []
- aggression: 5
- schedule_offset: auto-assigned based on existing agents
- active: false

#### Scenario: Enable evangelist

- **WHEN** admin clicks "Enable Evangelist" on account without one
- **THEN** evangelist agent is created with defaults and form appears

### Requirement: Disable evangelist

If account has an evangelist agent, the page MUST show "Disable Evangelist" button.

Clicking it deletes the evangelist agent (memories are retained for history).

#### Scenario: Disable evangelist

- **WHEN** admin clicks "Disable Evangelist"
- **THEN** evangelist agent is deleted, form disappears, Enable button appears

### Requirement: Recent activity feed

The detail page MUST show recent activity from evangelist memory:

- Last 20 posts and comments
- Each item shows: timestamp, type (post/comment), submolt, argument_key, content_summary
- For comments, show link to target post

#### Scenario: View activity feed

- **WHEN** detail page loads for agent with activity
- **THEN** shows chronological list of recent posts and comments

#### Scenario: Empty activity

- **WHEN** agent has no memories yet
- **THEN** shows "No activity yet" message

### Requirement: Link from agents list

The agents list page MUST link each account card to its detail page.

#### Scenario: Navigate from list to detail

- **WHEN** user clicks on account card in /agents list
- **THEN** navigates to /agents/:id for that account

### Requirement: Evangelist badge on list page

The agents list page MUST show "Evangelist" badge on accounts that have an active evangelist agent.

#### Scenario: Show evangelist badge

- **WHEN** account has evangelist agent with active=true
- **THEN** list card shows green "Evangelist" badge

#### Scenario: Show inactive evangelist badge

- **WHEN** account has evangelist agent with active=false
- **THEN** list card shows gray "Evangelist (inactive)" badge
