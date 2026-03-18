# Supabase Local Setup

## Services

| Service        | URL                                       |
|----------------|-------------------------------------------|
| Studio         | http://127.0.0.1:54323                    |
| API (Kong)     | http://127.0.0.1:54321                    |
| REST API       | http://127.0.0.1:54321/rest/v1            |
| GraphQL        | http://127.0.0.1:54321/graphql/v1         |
| Edge Functions | http://127.0.0.1:54321/functions/v1       |
| Mailpit        | http://127.0.0.1:54324                    |
| PostgreSQL     | postgresql://postgres:postgres@127.0.0.1:54322/postgres |
| Storage S3     | http://127.0.0.1:54321/storage/v1/s3     |

## Authentication Keys

```bash
# Anon key (public, for client-side use with RLS)
ANON_KEY="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6ImFub24iLCJleHAiOjE5ODM4MTI5OTZ9.CRXP1A7WOeoJeXxjNni43kdQwgnWNReilDMblYTn_I0"

# Service role key (secret, bypasses RLS - server-side only)
SERVICE_ROLE_KEY="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImV4cCI6MTk4MzgxMjk5Nn0.EGIM96RAZx35lJzdJsyH-qQwv8Hdp7fsn3W0YpN81IU"

# JWT Secret
JWT_SECRET="super-secret-jwt-token-with-at-least-32-characters-long"
```

## Commands

```bash
npx supabase start      # Start all services
npx supabase stop       # Stop all services
npx supabase status     # Show status and URLs
npx supabase db reset   # Reset DB and apply migrations + seed
```

## Notes

- All services bind to 0.0.0.0 (network-accessible)
- API keys are shared defaults — do not use in production
- Stopped services (non-critical): imgproxy, pooler
