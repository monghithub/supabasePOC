## ADDED Requirements

### Requirement: Edge Function creation
The system SHALL support creating Edge Functions via `supabase functions new <name>`.

#### Scenario: Function scaffolded
- **WHEN** running `supabase functions new hello`
- **THEN** a file `supabase/functions/hello/index.ts` is created with a Deno function template

### Requirement: Local Edge Function execution
Edge Functions SHALL be invocable locally via `supabase functions serve`.

#### Scenario: Function responds locally
- **WHEN** running `supabase functions serve` and sending POST to `http://localhost:54321/functions/v1/hello`
- **THEN** the function executes and returns a response

### Requirement: Edge Function accesses Supabase client
Edge Functions SHALL be able to create a Supabase client and query the database.

#### Scenario: Function queries database
- **WHEN** an Edge Function creates a Supabase client with the service_role key and queries `items`
- **THEN** the query returns results from the local database
