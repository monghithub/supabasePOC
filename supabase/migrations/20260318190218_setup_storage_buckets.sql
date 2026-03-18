-- 7.1: Create public bucket
INSERT INTO storage.buckets (id, name, public)
VALUES ('public', 'public', true);

-- 7.2: Create private bucket
INSERT INTO storage.buckets (id, name, public)
VALUES ('private', 'private', false);

-- 7.3: Storage RLS policies for public bucket
-- Anyone can read from public bucket
CREATE POLICY "public_bucket_read" ON storage.objects
    FOR SELECT
    USING (bucket_id = 'public');

-- Authenticated users can upload to public bucket
CREATE POLICY "public_bucket_upload" ON storage.objects
    FOR INSERT
    TO authenticated
    WITH CHECK (bucket_id = 'public');

-- 7.3: Storage RLS policies for private bucket
-- Users can read their own files (path starts with their user_id)
CREATE POLICY "private_bucket_read_own" ON storage.objects
    FOR SELECT
    TO authenticated
    USING (
        bucket_id = 'private'
        AND (storage.foldername(name))[1] = auth.uid()::text
    );

-- Users can upload to their own folder
CREATE POLICY "private_bucket_upload_own" ON storage.objects
    FOR INSERT
    TO authenticated
    WITH CHECK (
        bucket_id = 'private'
        AND (storage.foldername(name))[1] = auth.uid()::text
    );

-- Users can update their own files
CREATE POLICY "private_bucket_update_own" ON storage.objects
    FOR UPDATE
    TO authenticated
    USING (
        bucket_id = 'private'
        AND (storage.foldername(name))[1] = auth.uid()::text
    );

-- Users can delete their own files
CREATE POLICY "private_bucket_delete_own" ON storage.objects
    FOR DELETE
    TO authenticated
    USING (
        bucket_id = 'private'
        AND (storage.foldername(name))[1] = auth.uid()::text
    );

-- Admin can manage all files in private bucket
CREATE POLICY "private_bucket_admin_all" ON storage.objects
    FOR ALL
    TO authenticated
    USING (
        bucket_id = 'private'
        AND public.get_my_role() = 'admin'
    )
    WITH CHECK (
        bucket_id = 'private'
        AND public.get_my_role() = 'admin'
    );
