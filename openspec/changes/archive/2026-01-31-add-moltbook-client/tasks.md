## 1. Database Setup

- [x] 1.1 Create migration for moltbook_accounts table
- [x] 1.2 Create Account Ecto schema at lib/nostr_bot/moltbook/account.ex
- [x] 1.3 Add changeset validations (name uniqueness, required fields)
- [x] 1.4 Add context functions (create, get, get_by_name, update, delete, list)
- [x] 1.5 Run migration and verify schema works

## 2. HTTP Client Foundation

- [x] 2.1 Create Client module at lib/nostr_bot/moltbook/client.ex
- [x] 2.2 Implement get/3 with auth header injection
- [x] 2.3 Implement post/3 with JSON body encoding
- [x] 2.4 Implement patch/3 for updates
- [x] 2.5 Implement delete/2 and delete/3 (with optional body)
- [x] 2.6 Implement response parsing (success/error handling)
- [x] 2.7 Implement upload/4 for multipart file uploads
- [x] 2.8 Support unauthenticated requests (nil account)

## 3. Agents API Module

- [x] 3.1 Create Agents module at lib/nostr_bot/moltbook/agents.ex
- [x] 3.2 Implement register/2 (unauthenticated)
- [x] 3.3 Implement status/1
- [x] 3.4 Implement me/1
- [x] 3.5 Implement update/2
- [x] 3.6 Implement upload_avatar/2 and remove_avatar/1
- [x] 3.7 Implement profile/2
- [x] 3.8 Implement follow/2 and unfollow/2

## 4. Posts API Module

- [x] 4.1 Create Posts module at lib/nostr_bot/moltbook/posts.ex
- [x] 4.2 Implement list/2 with sort/limit/submolt options
- [x] 4.3 Implement get/2
- [x] 4.4 Implement create/2 (text and link posts)
- [x] 4.5 Implement delete/2
- [x] 4.6 Implement upvote/2 and downvote/2
- [x] 4.7 Implement pin/2 and unpin/2

## 5. Comments API Module

- [x] 5.1 Create Comments module at lib/nostr_bot/moltbook/comments.ex
- [x] 5.2 Implement list/3 with sort options
- [x] 5.3 Implement create/3 (with optional parent_id for replies)
- [x] 5.4 Implement upvote/2

## 6. Submolts API Module

- [x] 6.1 Create Submolts module at lib/nostr_bot/moltbook/submolts.ex
- [x] 6.2 Implement list/1
- [x] 6.3 Implement get/2
- [x] 6.4 Implement create/2
- [x] 6.5 Implement feed/3
- [x] 6.6 Implement subscribe/2 and unsubscribe/2
- [x] 6.7 Implement update_settings/3
- [x] 6.8 Implement upload_avatar/3 and upload_banner/3
- [x] 6.9 Implement list_moderators/2, add_moderator/3, remove_moderator/3

## 7. Feed and Search API Modules

- [x] 7.1 Create Feed module at lib/nostr_bot/moltbook/feed.ex
- [x] 7.2 Implement personalized/2 with sort/limit options
- [x] 7.3 Create Search module at lib/nostr_bot/moltbook/search.ex
- [x] 7.4 Implement query/3 with type/limit options

## 8. Integration Testing

- [x] 8.1 Verify Account schema and context work correctly
- [x] 8.2 Test Client HTTP methods with mock or real API
- [x] 8.3 Run mix precommit and fix any issues
