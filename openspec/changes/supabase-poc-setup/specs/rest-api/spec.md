## ADDED Requirements

### Requirement: Auto-generated REST endpoints
PostgREST SHALL automatically expose CRUD endpoints for all public tables.

#### Scenario: Items endpoint available
- **WHEN** sending GET to `/rest/v1/items` with valid auth
- **THEN** a JSON array of items is returned

#### Scenario: Filtering works
- **WHEN** sending GET to `/rest/v1/items?title=eq.Test`
- **THEN** only items with title "Test" are returned

### Requirement: CRUD operations via REST
The API SHALL support standard CRUD operations on `items`.

#### Scenario: Create item via POST
- **WHEN** sending POST to `/rest/v1/items` with JSON body `{"title": "New", "content": "Test"}`
- **THEN** the item is created and returned with status 201

#### Scenario: Update item via PATCH
- **WHEN** sending PATCH to `/rest/v1/items?id=eq.<id>` with `{"title": "Updated"}`
- **THEN** the item is updated

#### Scenario: Delete item via DELETE
- **WHEN** sending DELETE to `/rest/v1/items?id=eq.<id>`
- **THEN** the item is deleted

### Requirement: RLS enforced through API
All REST API calls SHALL respect the RLS policies — PostgREST executes queries as the authenticated user's role.

#### Scenario: API respects user context
- **WHEN** an editor sends GET to `/rest/v1/items`
- **THEN** the response is filtered according to editor RLS policies (all items visible for SELECT)

### Requirement: API key authentication
Requests SHALL include the `apikey` header with the project's anon or service_role key, plus `Authorization: Bearer <jwt>` for user context.

#### Scenario: Request with anon key and user JWT
- **WHEN** sending a request with `apikey: <anon_key>` and `Authorization: Bearer <user_jwt>`
- **THEN** the request executes in the context of the authenticated user
