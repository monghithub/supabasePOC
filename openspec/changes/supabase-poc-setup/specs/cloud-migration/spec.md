## ADDED Requirements

### Requirement: Link local project to cloud
The system SHALL connect the local project to a supabase.com project via `supabase link`.

#### Scenario: Successful link
- **WHEN** running `supabase link --project-ref <project_id>`
- **THEN** the local project is linked and subsequent commands target the cloud project

### Requirement: Push schema to cloud
The system SHALL deploy the local schema to cloud via `supabase db push`.

#### Scenario: Migrations applied to cloud
- **WHEN** running `supabase db push`
- **THEN** all local migrations are applied to the cloud database in order

#### Scenario: Schema matches local
- **WHEN** comparing cloud schema with local schema after push
- **THEN** tables, types, policies, and triggers match the local state

### Requirement: Auth works on cloud
User registration and login SHALL work on the cloud instance with the same behavior as local.

#### Scenario: Cloud registration and login
- **WHEN** sending signup and login requests to the cloud API URL
- **THEN** users are created and JWTs are returned, with role claims functioning correctly

### Requirement: RLS works on cloud
RLS policies SHALL enforce the same access rules on cloud as on local.

#### Scenario: Cloud RLS enforcement
- **WHEN** repeating the RLS test scenarios (admin/editor/viewer access) against the cloud API
- **THEN** results match the local behavior exactly

### Requirement: Document local vs cloud differences
The POC SHALL document any behavioral differences encountered between local and cloud environments.

#### Scenario: Differences documented
- **WHEN** the migration is complete
- **THEN** a document exists listing any differences found in: storage URLs, auth configuration, edge function behavior, or other areas
