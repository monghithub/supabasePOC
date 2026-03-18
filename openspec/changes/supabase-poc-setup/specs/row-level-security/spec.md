## ADDED Requirements

### Requirement: RLS enabled on all public tables
Row Level Security SHALL be enabled on `items` and `user_roles` tables.

#### Scenario: RLS is active
- **WHEN** querying `pg_tables` for `items` and `user_roles`
- **THEN** `rowsecurity` is `true` for both tables

### Requirement: Admin full access
Users with role `admin` SHALL have full CRUD access to all rows in `items`.

#### Scenario: Admin reads all items
- **WHEN** admin user sends GET to `/rest/v1/items`
- **THEN** all items are returned regardless of owner

#### Scenario: Admin deletes any item
- **WHEN** admin user sends DELETE to `/rest/v1/items?id=eq.<other_user_item_id>`
- **THEN** the item is deleted successfully

### Requirement: Editor scoped access
Users with role `editor` SHALL read all items but only create/update/delete their own.

#### Scenario: Editor reads all items
- **WHEN** editor user sends GET to `/rest/v1/items`
- **THEN** all items are returned

#### Scenario: Editor creates own item
- **WHEN** editor user sends POST to `/rest/v1/items` with title and content
- **THEN** the item is created with `owner_id` set to the editor's user id

#### Scenario: Editor cannot delete other's item
- **WHEN** editor user sends DELETE to `/rest/v1/items?id=eq.<admin_item_id>`
- **THEN** the request returns 0 affected rows (RLS filters it out)

### Requirement: Viewer read-only access
Users with role `viewer` SHALL only read items, with no write access.

#### Scenario: Viewer reads items
- **WHEN** viewer user sends GET to `/rest/v1/items`
- **THEN** all items are returned

#### Scenario: Viewer cannot create item
- **WHEN** viewer user sends POST to `/rest/v1/items`
- **THEN** the request is rejected by RLS policy

### Requirement: Anonymous access denied
Unauthenticated requests SHALL NOT access `items` or `user_roles` data.

#### Scenario: Anonymous request rejected
- **WHEN** sending GET to `/rest/v1/items` without Authorization header (using anon key)
- **THEN** no rows are returned (RLS denies access to anon role)
