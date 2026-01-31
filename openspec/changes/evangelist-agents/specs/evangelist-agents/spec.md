## ADDED Requirements

### Requirement: Evangelist agent schema

The system SHALL store evangelist agents with the following fields:

- `personality` (text): Detailed description of agent's communication style
- `focus_topics` (array of strings): Freeform tags for topics the agent focuses on
- `aggression` (integer 1-10): How confrontational the agent's tone is
- `schedule_offset` (integer): Minutes past the hour/half-hour when agent runs (e.g., 0, 15)
- `active` (boolean): Whether the agent is enabled

Each evangelist agent MUST belong to exactly one MoltBook account via foreign key.

#### Scenario: Create evangelist agent for account

- **WHEN** admin creates an evangelist agent linked to account ID 1
- **THEN** system stores the agent with all personality fields and account_id = 1

#### Scenario: Agent belongs to claimed account

- **WHEN** evangelist agent is created for an unclaimed account
- **THEN** system allows creation but agent will not run until account is claimed

### Requirement: Evangelist agent CRUD operations

The system SHALL provide functions to:

- Create an evangelist agent for an account
- Update agent personality, focus_topics, aggression, schedule_offset, active status
- Delete an evangelist agent
- Get agent by ID with preloaded account
- List all agents, optionally filtered by active status

#### Scenario: Update agent personality

- **WHEN** admin updates agent's personality text
- **THEN** system persists new personality and returns updated agent

#### Scenario: List active agents

- **WHEN** system queries for active agents
- **THEN** only agents with `active: true` are returned

### Requirement: One evangelist per account

The system SHALL enforce that each MoltBook account has at most one evangelist agent.

#### Scenario: Attempt duplicate evangelist

- **WHEN** admin tries to create a second evangelist for account ID 1
- **THEN** system returns validation error "account already has evangelist agent"
