-- 4.1: Enable RLS on public tables
ALTER TABLE public.items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_roles ENABLE ROW LEVEL SECURITY;

-- Helper function to get current user's role from JWT
CREATE OR REPLACE FUNCTION public.get_my_role()
RETURNS text AS $$
    SELECT COALESCE(
        current_setting('request.jwt.claims', true)::jsonb -> 'app_metadata' ->> 'user_role',
        'anon'
    );
$$ LANGUAGE sql STABLE SECURITY DEFINER;

-- ============================================
-- ITEMS TABLE POLICIES
-- ============================================

-- 4.2: Admin full CRUD on items
CREATE POLICY "admin_all_items" ON public.items
    FOR ALL
    TO authenticated
    USING (public.get_my_role() = 'admin')
    WITH CHECK (public.get_my_role() = 'admin');

-- 4.3: Editor SELECT all + INSERT/UPDATE/DELETE own items
CREATE POLICY "editor_select_items" ON public.items
    FOR SELECT
    TO authenticated
    USING (public.get_my_role() = 'editor');

CREATE POLICY "editor_insert_items" ON public.items
    FOR INSERT
    TO authenticated
    WITH CHECK (
        public.get_my_role() = 'editor'
        AND owner_id = auth.uid()
    );

CREATE POLICY "editor_update_items" ON public.items
    FOR UPDATE
    TO authenticated
    USING (
        public.get_my_role() = 'editor'
        AND owner_id = auth.uid()
    )
    WITH CHECK (
        public.get_my_role() = 'editor'
        AND owner_id = auth.uid()
    );

CREATE POLICY "editor_delete_items" ON public.items
    FOR DELETE
    TO authenticated
    USING (
        public.get_my_role() = 'editor'
        AND owner_id = auth.uid()
    );

-- 4.4: Viewer read-only on items
CREATE POLICY "viewer_select_items" ON public.items
    FOR SELECT
    TO authenticated
    USING (public.get_my_role() = 'viewer');

-- 4.5: Anon role gets no access (RLS denies by default when no policy matches)
-- No policy for anon role = no access. This is implicit with RLS enabled.

-- ============================================
-- USER_ROLES TABLE POLICIES
-- ============================================

-- 4.6: Admin can read all roles, others can only read their own
CREATE POLICY "admin_read_all_roles" ON public.user_roles
    FOR SELECT
    TO authenticated
    USING (public.get_my_role() = 'admin');

CREATE POLICY "user_read_own_role" ON public.user_roles
    FOR SELECT
    TO authenticated
    USING (user_id = auth.uid());

-- Only admin can modify roles
CREATE POLICY "admin_manage_roles" ON public.user_roles
    FOR ALL
    TO authenticated
    USING (public.get_my_role() = 'admin')
    WITH CHECK (public.get_my_role() = 'admin');
