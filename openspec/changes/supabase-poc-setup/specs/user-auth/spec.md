## ADDED Requirements

### Requirement: User registration
The system SHALL allow user registration via GoTrue `/auth/v1/signup` endpoint.

#### Scenario: Successful registration
- **WHEN** sending POST to `/auth/v1/signup` with email and password
- **THEN** a new user is created in `auth.users` and a JWT is returned

### Requirement: User login
The system SHALL allow user login via GoTrue `/auth/v1/token?grant_type=password` endpoint.

#### Scenario: Successful login
- **WHEN** sending POST to `/auth/v1/token?grant_type=password` with valid credentials
- **THEN** a JWT access_token and refresh_token are returned

#### Scenario: Invalid credentials
- **WHEN** sending POST with incorrect password
- **THEN** an error response is returned with status 400

### Requirement: JWT contains user role
The system SHALL include the user's application role in the JWT claims via `app_metadata.user_role`.

#### Scenario: Role present in token
- **WHEN** a user with role `editor` logs in
- **THEN** the decoded JWT contains `app_metadata.user_role = "editor"`

### Requirement: Role sync trigger
The system SHALL have a PostgreSQL trigger that updates `auth.users.raw_app_meta_data` when a role is assigned or changed in `user_roles`.

#### Scenario: Role assignment triggers sync
- **WHEN** a row is inserted or updated in `user_roles`
- **THEN** the corresponding `auth.users.raw_app_meta_data` is updated with the new role

### Requirement: Default role assignment
The system SHALL assign the `viewer` role by default when a new user registers.

#### Scenario: New user gets viewer role
- **WHEN** a new user completes registration
- **THEN** a `user_roles` entry with role `viewer` is created automatically via trigger
