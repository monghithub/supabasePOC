# Curl Examples for Supabase POC

## Variables

```bash
API_URL="http://127.0.0.1:54321"
ANON_KEY="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6ImFub24iLCJleHAiOjE5ODM4MTI5OTZ9.CRXP1A7WOeoJeXxjNni43kdQwgnWNReilDMblYTn_I0"
```

## Authentication

### Register a new user

```bash
curl -s -X POST "$API_URL/auth/v1/signup" \
  -H "apikey: $ANON_KEY" \
  -H "Content-Type: application/json" \
  -d '{"email": "newuser@test.com", "password": "password123"}'
```

### Login (get JWT)

```bash
curl -s -X POST "$API_URL/auth/v1/token?grant_type=password" \
  -H "apikey: $ANON_KEY" \
  -H "Content-Type: application/json" \
  -d '{"email": "admin@test.com", "password": "password123"}'
```

Save the `access_token` from the response:

```bash
JWT=$(curl -s -X POST "$API_URL/auth/v1/token?grant_type=password" \
  -H "apikey: $ANON_KEY" \
  -H "Content-Type: application/json" \
  -d '{"email": "admin@test.com", "password": "password123"}' \
  | python3 -c "import sys,json; print(json.load(sys.stdin)['access_token'])")
```

### Decode JWT payload

```bash
echo "$JWT" | cut -d. -f2 | python3 -c "
import sys,base64,json
payload=sys.stdin.read().strip()
payload+='='*(-len(payload)%4)
print(json.dumps(json.loads(base64.urlsafe_b64decode(payload)),indent=2))
"
```

## REST API (Items)

All requests need `apikey` header + `Authorization: Bearer <jwt>` for user context.

### List all items

```bash
curl -s "$API_URL/rest/v1/items?select=title,owner_id" \
  -H "apikey: $ANON_KEY" \
  -H "Authorization: Bearer $JWT"
```

### Filter items

```bash
# Exact match
curl -s "$API_URL/rest/v1/items?title=eq.Admin%20Item%201&select=title" \
  -H "apikey: $ANON_KEY" -H "Authorization: Bearer $JWT"

# Pattern match + ordering
curl -s "$API_URL/rest/v1/items?title=like.*Editor*&order=title.asc&select=title" \
  -H "apikey: $ANON_KEY" -H "Authorization: Bearer $JWT"
```

### Create item (POST)

```bash
curl -s -X POST "$API_URL/rest/v1/items" \
  -H "apikey: $ANON_KEY" -H "Authorization: Bearer $JWT" \
  -H "Content-Type: application/json" \
  -H "Prefer: return=representation" \
  -d '{"title": "New Item", "content": "Item content", "owner_id": "<your-user-id>"}'
```

### Update item (PATCH)

```bash
curl -s -X PATCH "$API_URL/rest/v1/items?id=eq.<item-id>" \
  -H "apikey: $ANON_KEY" -H "Authorization: Bearer $JWT" \
  -H "Content-Type: application/json" \
  -H "Prefer: return=representation" \
  -d '{"title": "Updated Title"}'
```

### Delete item (DELETE)

```bash
curl -s -X DELETE "$API_URL/rest/v1/items?id=eq.<item-id>" \
  -H "apikey: $ANON_KEY" -H "Authorization: Bearer $JWT"
```

## RLS Verification

### Anon access (should return empty array)

```bash
curl -s "$API_URL/rest/v1/items" -H "apikey: $ANON_KEY"
# Returns: []
```

### Viewer cannot create (should return 403)

```bash
curl -s -X POST "$API_URL/rest/v1/items" \
  -H "apikey: $ANON_KEY" -H "Authorization: Bearer $VIEWER_JWT" \
  -H "Content-Type: application/json" \
  -d '{"title": "Should Fail", "owner_id": "<viewer-id>"}'
# Returns: 403 with RLS violation message
```

## Test Users

| Email | Password | Role | User ID |
|-------|----------|------|---------|
| admin@test.com | password123 | admin | a1111111-1111-1111-1111-111111111111 |
| editor@test.com | password123 | editor | b2222222-2222-2222-2222-222222222222 |
| viewer@test.com | password123 | viewer | c3333333-3333-3333-3333-333333333333 |
