## ADDED Requirements

### Requirement: Realtime enabled on items table
The `items` table SHALL have realtime enabled for INSERT, UPDATE, and DELETE events.

#### Scenario: Realtime publication configured
- **WHEN** checking `supabase_realtime` publication
- **THEN** the `items` table is included in the publication

### Requirement: Receive change events
Clients SHALL receive real-time notifications when items are created, updated, or deleted.

#### Scenario: INSERT event received
- **WHEN** a new item is inserted into `items`
- **THEN** subscribed clients receive a payload with `eventType: "INSERT"` and the new row data

#### Scenario: UPDATE event received
- **WHEN** an item is updated in `items`
- **THEN** subscribed clients receive a payload with `eventType: "UPDATE"` and old/new row data

#### Scenario: DELETE event received
- **WHEN** an item is deleted from `items`
- **THEN** subscribed clients receive a payload with `eventType: "DELETE"` and the old row data

### Requirement: Realtime respects RLS
Realtime events SHALL be filtered according to the subscriber's RLS policies.

#### Scenario: Viewer receives only permitted events
- **WHEN** a viewer subscribes to `items` changes
- **THEN** they receive events only for rows they have SELECT access to per RLS
