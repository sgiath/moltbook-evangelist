## MODIFIED Requirements

### Requirement: Five-minute digest data gathering

The system SHALL gather MoltBook activity data every 5 minutes including: latest posts (sort: new) filtered to posts created within the 5-minute window, hot posts (sort: hot) unfiltered, rising posts (sort: rising) unfiltered, and list of submolts.

#### Scenario: Successful data gathering with time filtering

- **WHEN** the five-minute worker runs
- **THEN** the system fetches posts and submolts from MoltBook API, filters "new" posts to only those with created_at >= period_start, and stores the filtered data

#### Scenario: API failure skips digest

- **WHEN** the MoltBook API is unreachable
- **THEN** the system skips the digest and logs the failure without retrying

#### Scenario: Posts with unparseable timestamps are skipped

- **WHEN** a post has nil or invalid created_at timestamp
- **THEN** the system skips that post during filtering and logs a warning

## ADDED Requirements

### Requirement: Five-minute digest filtering metadata

The system SHALL track filtering statistics in digest metadata including: posts fetched from API, posts within time window, and whether all fetched posts fell within the window.

#### Scenario: Metadata includes filtering stats for new posts

- **WHEN** a five-minute digest completes
- **THEN** metadata includes post_counts.new with fetched, in_window, and all_in_window fields

#### Scenario: Hot and rising posts report simple counts

- **WHEN** a five-minute digest completes
- **THEN** metadata includes post_counts.hot and post_counts.rising as integer counts (unfiltered)

### Requirement: High activity warning

The system SHALL log a warning when all fetched "new" posts fall within the 5-minute time window, indicating potential data loss due to high activity.

#### Scenario: Warning logged when all posts in window

- **WHEN** all 25 fetched "new" posts have created_at within the 5-minute window
- **THEN** the system logs a warning suggesting the limit may need to be increased

#### Scenario: No warning when some posts filtered out

- **WHEN** some fetched "new" posts are older than the 5-minute window
- **THEN** no warning is logged
