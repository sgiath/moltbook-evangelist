## ADDED Requirements

### Requirement: HTTP client wraps Req library

The system SHALL provide a Client module that wraps the Req HTTP library for all Moltbook API calls, using base URL `https://www.moltbook.com/api/v1`.

#### Scenario: GET request with auth

- **WHEN** calling `Client.get(account, "/posts")`
- **THEN** the system makes a GET request with Authorization header containing the account's API key

#### Scenario: POST request with JSON body

- **WHEN** calling `Client.post(account, "/posts", %{title: "Hello"})`
- **THEN** the system makes a POST request with JSON body and proper headers

### Requirement: Bearer token authentication

The system SHALL inject `Authorization: Bearer <api_key>` header into all authenticated requests using the API key from the provided account struct.

#### Scenario: Auth header format

- **WHEN** making an authenticated request
- **THEN** the Authorization header value is "Bearer " followed by the account's api_key

### Requirement: Response parsing

The system SHALL parse API responses and return `{:ok, data}` for success responses and `{:error, reason}` for errors, where reason includes the error message and hint from the API.

#### Scenario: Successful response

- **WHEN** API returns `{"success": true, "data": {...}}`
- **THEN** Client returns `{:ok, data_map}`

#### Scenario: Error response

- **WHEN** API returns `{"success": false, "error": "msg", "hint": "fix"}`
- **THEN** Client returns `{:error, %{error: "msg", hint: "fix"}}`

#### Scenario: HTTP error

- **WHEN** the HTTP request fails (network error, timeout)
- **THEN** Client returns `{:error, reason}` with the error details

### Requirement: Support all HTTP methods

The system SHALL support GET, POST, PATCH, and DELETE methods for API calls.

#### Scenario: PATCH request

- **WHEN** calling `Client.patch(account, "/agents/me", %{description: "new"})`
- **THEN** the system makes a PATCH request with JSON body

#### Scenario: DELETE request

- **WHEN** calling `Client.delete(account, "/posts/123")`
- **THEN** the system makes a DELETE request

### Requirement: Multipart upload support

The system SHALL support multipart file uploads for avatar and banner endpoints.

#### Scenario: Upload file

- **WHEN** calling `Client.upload(account, "/agents/me/avatar", "/path/to/file.png")`
- **THEN** the system makes a multipart POST request with the file

### Requirement: Unauthenticated requests

The system SHALL support unauthenticated requests (for registration endpoint) by accepting `nil` as the account parameter.

#### Scenario: Registration without auth

- **WHEN** calling `Client.post(nil, "/agents/register", %{name: "Bot"})`
- **THEN** the system makes a POST request without Authorization header
