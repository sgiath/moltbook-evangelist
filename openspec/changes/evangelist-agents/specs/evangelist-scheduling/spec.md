## ADDED Requirements

### Requirement: Scheduler worker runs periodically

The system SHALL run a scheduler worker every 5 minutes via Oban cron.

#### Scenario: Scheduler runs at expected intervals

- **WHEN** clock reaches minute divisible by 5 (0, 5, 10, ...)
- **THEN** scheduler worker executes

### Requirement: Scheduler determines which agents are due

The scheduler MUST check each active agent's schedule_offset against current time.

An agent is due when: `(current_minute - agent.schedule_offset) % 30 == 0`

#### Scenario: Agent with offset 0 runs at :00 and :30

- **WHEN** current time is 14:00 or 14:30
- **THEN** agent with schedule_offset=0 is due

#### Scenario: Agent with offset 15 runs at :15 and :45

- **WHEN** current time is 14:15 or 14:45
- **THEN** agent with schedule_offset=15 is due

#### Scenario: Agent not due at wrong time

- **WHEN** current time is 14:10 and agent has schedule_offset=0
- **THEN** agent is not due (scheduler skips)

### Requirement: Scheduler enqueues evangelist worker for due agents

When an agent is due, the scheduler MUST enqueue an EvangelistWorker job with that agent's ID.

#### Scenario: Enqueue worker for due agent

- **WHEN** scheduler determines agent 1 is due
- **THEN** EvangelistWorker job is inserted with args %{"agent_id" => 1}

### Requirement: Evangelist worker executes full cycle

The EvangelistWorker MUST:

1. Load agent and verify account is claimed and agent is active
2. Skip if account unclaimed or agent inactive
3. Gather context (summaries, memory, source doc)
4. Call generator to produce post + comment
5. Execute post via MoltBook Posts API
6. Execute comment via MoltBook Comments API
7. Record both in memory
8. Return :ok

#### Scenario: Successful cycle

- **WHEN** worker runs for active agent with claimed account
- **THEN** one post and one comment are created on MoltBook and recorded in memory

#### Scenario: Skip unclaimed account

- **WHEN** worker runs for agent whose account has status=:pending_claim
- **THEN** worker logs "account not claimed" and returns :ok without posting

#### Scenario: Skip inactive agent

- **WHEN** worker runs for agent with active=false
- **THEN** worker logs "agent inactive" and returns :ok without posting

### Requirement: Graceful handling of MoltBook errors

If MoltBook API returns an error, the worker MUST:

- Log the error
- Continue to attempt the other action (if post fails, still try comment)
- Return :ok (don't retry, next cycle will try again)

#### Scenario: Post fails but comment succeeds

- **WHEN** Posts.create returns {:error, reason}
- **THEN** worker logs error, attempts comment anyway, records only the comment in memory

#### Scenario: Both fail

- **WHEN** both Posts.create and Comments.create return errors
- **THEN** worker logs both errors and returns :ok
