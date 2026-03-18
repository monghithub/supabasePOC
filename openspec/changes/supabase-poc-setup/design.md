## Context

Proyecto greenfield para evaluar Supabase como BaaS. No hay código existente ni infraestructura previa. El entorno es un servidor BOSGAME M5 con Ubuntu y Docker instalado. Las pruebas se harán via Supabase Studio y curl/Postman (sin frontend). El proyecto tiene dos fases: local (Docker) y migración a supabase.com (cuenta gratuita).

## Goals / Non-Goals

**Goals:**
- Entender la arquitectura completa de Supabase (servicios, puertos, interacciones)
- Validar el flujo completo: schema → auth → RLS → API REST → realtime → storage
- Tener migraciones SQL reproducibles para facilitar la migración local → cloud
- Documentar comandos y configuraciones clave para referencia futura
- Verificar que RLS funciona correctamente a través de la API REST autogenerada

**Non-Goals:**
- Construir una aplicación frontend
- Implementar OAuth con proveedores externos (Google, GitHub, etc.)
- Alta disponibilidad o configuración para producción
- Benchmarking de rendimiento
- Integración con CI/CD

## Decisions

### 1. Supabase CLI sobre docker-compose manual

**Decisión**: Usar `supabase init` + `supabase start` en lugar de gestionar docker-compose directamente.

**Alternativas consideradas**:
- Docker-compose manual: más control, pero requiere mantener configuración de ~12 servicios
- Supabase CLI: gestiona todo automáticamente, incluye sistema de migraciones, seed, y `supabase link` para conectar con cloud

**Razón**: La CLI es el camino recomendado por Supabase, simplifica la gestión de migraciones (clave para fase 2), y alinea el flujo de trabajo local con el de producción.

### 2. Modelo de datos: users + roles + items

**Decisión**: Usar un esquema de 3 conceptos — auth.users (gestionado por Supabase), una tabla `user_roles` con enum (admin/editor/viewer), y una tabla `items` con `owner_id`.

**Alternativas consideradas**:
- Roles via JWT claims custom: más limpio para RLS pero requiere Edge Functions o triggers para gestionar
- Roles en tabla separada: permite consultar roles via SQL estándar, más fácil de debugear y entender
- App_metadata en auth.users: posible pero mezcla auth con lógica de negocio

**Razón**: Tabla de roles separada es más explícita, más fácil de entender para la POC, y demuestra bien cómo RLS puede consultar tablas auxiliares. Se complementará con un trigger que sincronice el rol al JWT claim `user_role` para simplificar las políticas RLS.

### 3. Migraciones como ficheros SQL

**Decisión**: Todo el DDL se gestiona via ficheros en `supabase/migrations/` con nombres timestamp.

**Razón**: Es el mecanismo nativo de Supabase CLI, y es exactamente lo que se ejecuta con `supabase db push` en la migración a cloud. Garantiza reproducibilidad.

### 4. Pruebas via curl con JWT

**Decisión**: Documentar scripts curl que obtienen JWT via `/auth/v1/token` y lo usan en llamadas REST con `Authorization: Bearer <token>`.

**Alternativas consideradas**:
- Postman collections: más visual pero menos reproducible en scripts
- Supabase Studio únicamente: no permite validar RLS via API

**Razón**: curl es reproducible, versionable, y demuestra exactamente cómo funciona la autenticación a nivel HTTP.

### 5. Storage con buckets por tipo de acceso

**Decisión**: Crear dos buckets — `public` (acceso lectura sin auth) y `private` (requiere auth, políticas por rol).

**Razón**: Demuestra los dos patrones principales de Storage en Supabase con mínima complejidad.

### 6. Edge Functions como exploración opcional

**Decisión**: Incluir Edge Functions como última fase, sin bloquear el éxito de la POC.

**Razón**: El runtime Deno es el componente con más diferencias entre local y cloud. Explorar si da tiempo, pero no es crítico para la evaluación principal.

## Risks / Trade-offs

- **Consumo de recursos Docker** → El BOSGAME M5 debería tener suficiente RAM, pero monitorizar con `docker stats`. Si hay problemas, parar servicios no esenciales (Inbucket, Logflare).
- **Diferencias local/cloud en Storage** → Minio (local) vs S3 (cloud) pueden tener diferencias sutiles en URLs y comportamiento. Documentar diferencias encontradas.
- **Diferencias local/cloud en Edge Functions** → Deno Deploy puede comportarse diferente al Edge Runtime local. No bloquea la POC pero hay que tenerlo en cuenta.
- **Cuenta gratuita limitada** → La tier gratuita de supabase.com tiene límites (500MB DB, 1GB storage, 50K auth users/mes). Suficiente para POC.
- **Sincronización rol → JWT** → El trigger para poner el rol en JWT claims requiere cuidado para evitar stale tokens. Documentar que el usuario debe re-autenticarse tras cambio de rol.
