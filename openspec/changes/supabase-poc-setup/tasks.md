## 1. Local Setup

- [x] 1.1 Instalar Supabase CLI (npm install -g supabase o brew)
- [x] 1.2 Ejecutar `supabase init` en la raíz del proyecto
- [x] 1.3 Ejecutar `supabase start` y verificar que todos los servicios están healthy
- [x] 1.4 Verificar acceso a Studio (puerto 54323), API (54321), y PostgreSQL (54322)
- [x] 1.5 Documentar los endpoints y claves (anon key, service_role key) generados

## 2. Schema y Migraciones

- [x] 2.1 Crear migración con el enum type `app_role` (admin, editor, viewer)
- [x] 2.2 Crear migración con la tabla `user_roles` (id, user_id FK, role, created_at)
- [x] 2.3 Crear migración con la tabla `items` (id, owner_id FK, title, content, created_at, updated_at)
- [x] 2.4 Verificar migraciones con `supabase db reset`
- [x] 2.5 Verificar las tablas en Studio y via psql

## 3. Autenticación

- [x] 3.1 Crear trigger para asignar rol `viewer` por defecto al registrar un nuevo usuario (INSERT en `user_roles`)
- [x] 3.2 Crear trigger para sincronizar el rol de `user_roles` a `auth.users.raw_app_meta_data.user_role`
- [x] 3.3 Crear seed.sql con 3 usuarios de prueba (admin, editor, viewer) y sus roles
- [x] 3.4 Probar registro via curl POST a `/auth/v1/signup`
- [x] 3.5 Probar login via curl POST a `/auth/v1/token?grant_type=password`
- [x] 3.6 Verificar que el JWT decodificado contiene `app_metadata.user_role`

## 4. Row Level Security

- [x] 4.1 Habilitar RLS en tablas `items` y `user_roles`
- [x] 4.2 Crear política RLS para admin: full CRUD en `items`
- [x] 4.3 Crear política RLS para editor: SELECT all + INSERT/UPDATE/DELETE propios en `items`
- [x] 4.4 Crear política RLS para viewer: solo SELECT en `items`
- [x] 4.5 Crear política RLS que deniegue acceso a rol anon en `items`
- [x] 4.6 Crear políticas RLS para `user_roles` (lectura propia, admin lee todo)
- [x] 4.7 Probar cada política con curl usando JWT de cada rol

## 5. API REST

- [x] 5.1 Verificar que PostgREST expone `/rest/v1/items` y `/rest/v1/user_roles`
- [x] 5.2 Probar GET con filtros (eq, like, order) en `/rest/v1/items`
- [x] 5.3 Probar POST, PATCH, DELETE en `/rest/v1/items` con JWT de editor
- [x] 5.4 Verificar que RLS se aplica correctamente a través de la API (editor no puede borrar items de admin)
- [x] 5.5 Probar request sin auth (anon key solo) y verificar que no retorna datos
- [x] 5.6 Documentar los comandos curl usados en cada prueba

## 6. Realtime

- [x] 6.1 Habilitar realtime en tabla `items` (agregar a publicación `supabase_realtime`)
- [x] 6.2 Probar subscripción a INSERT events (via Studio o script)
- [x] 6.3 Probar subscripción a UPDATE y DELETE events
- [x] 6.4 Verificar que realtime respeta RLS para el subscriber

## 7. Storage

- [x] 7.1 Crear bucket `public` (público para lectura)
- [x] 7.2 Crear bucket `private` (requiere auth)
- [x] 7.3 Crear políticas RLS en `storage.objects` para bucket `private` (usuario gestiona sus ficheros, admin gestiona todos)
- [x] 7.4 Probar upload de fichero a bucket `public` y verificar acceso anónimo por URL
- [x] 7.5 Probar upload/download a bucket `private` con usuario autenticado
- [x] 7.6 Verificar que un editor no puede borrar ficheros de otro usuario en `private`

## 8. Edge Functions (Opcional)

- [x] 8.1 Crear Edge Function con `supabase functions new hello`
- [x] 8.2 Implementar función que cree un Supabase client y consulte `items`
- [x] 8.3 Servir localmente con `supabase functions serve` y probar via curl
- [x] 8.4 Documentar diferencias observadas respecto a la documentación de Deno Deploy

## 9. Migración Local → Cloud

- [ ] 9.1 Crear proyecto en supabase.com (cuenta gratuita)
- [ ] 9.2 Ejecutar `supabase link --project-ref <project_id>` para vincular local con cloud
- [ ] 9.3 Ejecutar `supabase db push` para aplicar migraciones al cloud
- [ ] 9.4 Configurar auth en cloud (actualizar URLs si es necesario)
- [ ] 9.5 Repetir pruebas de auth (signup, login, JWT claims) contra la API cloud
- [ ] 9.6 Repetir pruebas de RLS (admin/editor/viewer) contra la API cloud
- [ ] 9.7 Probar storage en cloud y documentar diferencias con local (minio vs S3)
- [ ] 9.8 Documentar todas las diferencias encontradas entre local y cloud
