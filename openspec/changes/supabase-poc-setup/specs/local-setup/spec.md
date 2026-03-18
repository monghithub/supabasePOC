## ADDED Requirements

### Requirement: Supabase CLI installation
The system SHALL have Supabase CLI installed and available in PATH.

#### Scenario: CLI is available
- **WHEN** running `supabase --version`
- **THEN** the CLI version is displayed without errors

### Requirement: Project initialization
The system SHALL initialize a Supabase project in the repository root via `supabase init`.

#### Scenario: Project initialized
- **WHEN** running `supabase init` in the project root
- **THEN** a `supabase/` directory is created with `config.toml`

### Requirement: Local services startup
All Supabase services SHALL start successfully via `supabase start` using Docker.

#### Scenario: All services running
- **WHEN** running `supabase start`
- **THEN** all containers are healthy and the following services are accessible:
  - Studio on port 54323
  - API Gateway (Kong) on port 54321
  - PostgreSQL on port 54322
  - Inbucket (email mock) on port 54324

#### Scenario: Services stop cleanly
- **WHEN** running `supabase stop`
- **THEN** all containers are stopped and ports are freed

### Requirement: Resource monitoring
The operator SHALL be able to monitor Docker resource consumption.

#### Scenario: Check resource usage
- **WHEN** running `docker stats` while Supabase is running
- **THEN** CPU and memory usage per container are visible
