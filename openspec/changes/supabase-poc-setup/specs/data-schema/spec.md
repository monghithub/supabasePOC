## ADDED Requirements

### Requirement: User roles table
The system SHALL have a `public.user_roles` table that maps auth users to application roles.

#### Scenario: Table structure
- **WHEN** querying `user_roles` table definition
- **THEN** it contains columns: `id` (uuid, PK), `user_id` (uuid, FK to auth.users, unique), `role` (enum: admin/editor/viewer), `created_at` (timestamptz)

### Requirement: Role enum type
The system SHALL define a PostgreSQL enum type `app_role` with values `admin`, `editor`, `viewer`.

#### Scenario: Enum exists
- **WHEN** querying pg_type for `app_role`
- **THEN** it exists with exactly three values: admin, editor, viewer

### Requirement: Items table
The system SHALL have a `public.items` table for content owned by users.

#### Scenario: Table structure
- **WHEN** querying `items` table definition
- **THEN** it contains columns: `id` (uuid, PK, default gen_random_uuid()), `owner_id` (uuid, FK to auth.users), `title` (text, not null), `content` (text), `created_at` (timestamptz), `updated_at` (timestamptz)

### Requirement: Migrations as SQL files
All schema changes SHALL be managed via SQL migration files in `supabase/migrations/`.

#### Scenario: Migrations are applied
- **WHEN** running `supabase db reset`
- **THEN** all migrations execute in order and the schema matches the expected state

### Requirement: Seed data
The system SHALL have a seed file (`supabase/seed.sql`) that creates test users and sample data.

#### Scenario: Seed creates test users
- **WHEN** seed.sql executes after migrations
- **THEN** at least 3 test users exist (one per role: admin, editor, viewer) with corresponding entries in `user_roles` and sample `items`
