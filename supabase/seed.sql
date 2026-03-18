-- Seed: Create 3 test users with different roles
-- Passwords are all 'password123' for testing
-- Note: phone is omitted (defaults to NULL) to avoid unique constraint conflicts

-- Create admin user
INSERT INTO auth.users (
    id, instance_id, email, encrypted_password, email_confirmed_at,
    raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
    role, aud, confirmation_token,
    email_change, email_change_token_new, email_change_token_current,
    phone_change, phone_change_token, recovery_token
) VALUES (
    'a1111111-1111-1111-1111-111111111111',
    '00000000-0000-0000-0000-000000000000',
    'admin@test.com',
    crypt('password123', gen_salt('bf')),
    now(),
    '{"provider": "email", "providers": ["email"]}',
    '{"name": "Admin User"}',
    now(), now(),
    'authenticated', 'authenticated', '',
    '', '', '', '', '', ''
);

INSERT INTO auth.identities (
    id, user_id, provider_id, identity_data, provider, last_sign_in_at, created_at, updated_at
) VALUES (
    gen_random_uuid(),
    'a1111111-1111-1111-1111-111111111111',
    'admin@test.com',
    jsonb_build_object('sub', 'a1111111-1111-1111-1111-111111111111', 'email', 'admin@test.com'),
    'email',
    now(), now(), now()
);

-- Create editor user
INSERT INTO auth.users (
    id, instance_id, email, encrypted_password, email_confirmed_at,
    raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
    role, aud, confirmation_token,
    email_change, email_change_token_new, email_change_token_current,
    phone_change, phone_change_token, recovery_token
) VALUES (
    'b2222222-2222-2222-2222-222222222222',
    '00000000-0000-0000-0000-000000000000',
    'editor@test.com',
    crypt('password123', gen_salt('bf')),
    now(),
    '{"provider": "email", "providers": ["email"]}',
    '{"name": "Editor User"}',
    now(), now(),
    'authenticated', 'authenticated', '',
    '', '', '', '', '', ''
);

INSERT INTO auth.identities (
    id, user_id, provider_id, identity_data, provider, last_sign_in_at, created_at, updated_at
) VALUES (
    gen_random_uuid(),
    'b2222222-2222-2222-2222-222222222222',
    'editor@test.com',
    jsonb_build_object('sub', 'b2222222-2222-2222-2222-222222222222', 'email', 'editor@test.com'),
    'email',
    now(), now(), now()
);

-- Create viewer user
INSERT INTO auth.users (
    id, instance_id, email, encrypted_password, email_confirmed_at,
    raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
    role, aud, confirmation_token,
    email_change, email_change_token_new, email_change_token_current,
    phone_change, phone_change_token, recovery_token
) VALUES (
    'c3333333-3333-3333-3333-333333333333',
    '00000000-0000-0000-0000-000000000000',
    'viewer@test.com',
    crypt('password123', gen_salt('bf')),
    now(),
    '{"provider": "email", "providers": ["email"]}',
    '{"name": "Viewer User"}',
    now(), now(),
    'authenticated', 'authenticated', '',
    '', '', '', '', '', ''
);

INSERT INTO auth.identities (
    id, user_id, provider_id, identity_data, provider, last_sign_in_at, created_at, updated_at
) VALUES (
    gen_random_uuid(),
    'c3333333-3333-3333-3333-333333333333',
    'viewer@test.com',
    jsonb_build_object('sub', 'c3333333-3333-3333-3333-333333333333', 'email', 'viewer@test.com'),
    'email',
    now(), now(), now()
);

-- The on_auth_user_created trigger will auto-create user_roles with 'viewer' role.
-- Now upgrade admin and editor roles:
UPDATE public.user_roles SET role = 'admin' WHERE user_id = 'a1111111-1111-1111-1111-111111111111';
UPDATE public.user_roles SET role = 'editor' WHERE user_id = 'b2222222-2222-2222-2222-222222222222';
-- viewer@test.com already has 'viewer' role from the trigger

-- Create sample items
INSERT INTO public.items (owner_id, title, content) VALUES
    ('a1111111-1111-1111-1111-111111111111', 'Admin Item 1', 'Content created by admin'),
    ('a1111111-1111-1111-1111-111111111111', 'Admin Item 2', 'Another admin item'),
    ('b2222222-2222-2222-2222-222222222222', 'Editor Item 1', 'Content created by editor'),
    ('b2222222-2222-2222-2222-222222222222', 'Editor Item 2', 'Another editor item'),
    ('c3333333-3333-3333-3333-333333333333', 'Viewer Item 1', 'Content created by viewer via seed');
