## ADDED Requirements

### Requirement: Public bucket
The system SHALL have a `public` storage bucket accessible for read without authentication.

#### Scenario: Public bucket exists
- **WHEN** listing storage buckets via API
- **THEN** a bucket named `public` exists with `public: true`

#### Scenario: Anonymous read access
- **WHEN** requesting a file URL from the `public` bucket without auth
- **THEN** the file is served successfully

### Requirement: Private bucket
The system SHALL have a `private` storage bucket that requires authentication for all operations.

#### Scenario: Private bucket exists
- **WHEN** listing storage buckets via API
- **THEN** a bucket named `private` exists with `public: false`

#### Scenario: Authenticated upload
- **WHEN** an authenticated user uploads a file to `private/<user_id>/file.txt`
- **THEN** the file is stored successfully

#### Scenario: Unauthenticated access denied
- **WHEN** requesting a file from `private` bucket without auth
- **THEN** the request is rejected with 401

### Requirement: Storage RLS policies
Storage access SHALL be controlled by RLS policies on `storage.objects`.

#### Scenario: User can only manage own files in private bucket
- **WHEN** an editor tries to delete a file uploaded by another user in the `private` bucket
- **THEN** the operation is denied by RLS

#### Scenario: Admin can manage all files
- **WHEN** an admin deletes any file in the `private` bucket
- **THEN** the operation succeeds
