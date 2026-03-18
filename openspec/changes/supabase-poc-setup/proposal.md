## Why

Necesitamos evaluar Supabase como plataforma BaaS (Backend as a Service) antes de adoptarlo en proyectos reales. El objetivo es entender su arquitectura, capacidades y modelo de trabajo mediante una POC práctica que cubra los pilares fundamentales: autenticación, seguridad a nivel de fila (RLS), APIs automáticas, storage y despliegue local-a-cloud.

## What Changes

- Instalación y configuración de Supabase en local con Docker (vía Supabase CLI)
- Creación de un esquema de base de datos con modelo de usuarios, roles e items
- Configuración de autenticación con GoTrue (registro, login, JWT, roles custom)
- Implementación de políticas Row Level Security (RLS) diferenciadas por rol (admin/editor/viewer)
- Validación de la API REST autogenerada por PostgREST con RLS aplicado
- Pruebas de Realtime (subscripciones a cambios via WebSocket)
- Configuración de Storage para ficheros con políticas de acceso
- Exploración de Edge Functions con Deno runtime (si da tiempo)
- Migración del entorno local a cuenta gratuita en supabase.com
- Todas las pruebas se realizan via Supabase Studio y curl/Postman (sin frontend)

## Capabilities

### New Capabilities
- `local-setup`: Instalación y configuración de Supabase local con Docker y CLI en servidor Ubuntu
- `data-schema`: Esquema PostgreSQL con tablas de usuarios, roles e items, gestionado via migraciones SQL
- `user-auth`: Autenticación y gestión de usuarios con GoTrue (registro, login, JWT, roles custom)
- `row-level-security`: Políticas RLS diferenciadas por rol (admin: CRUD total, editor: CRUD propio + READ global, viewer: solo READ)
- `rest-api`: Validación de la API REST autogenerada por PostgREST con RLS aplicado
- `realtime`: Subscripciones a cambios en tablas via WebSocket/Realtime
- `file-storage`: Storage de ficheros con políticas de acceso por rol
- `edge-functions`: Edge Functions con Deno runtime (alcance exploratorio, opcional)
- `cloud-migration`: Migración del entorno local a supabase.com con `supabase link` + `supabase db push`

### Modified Capabilities

(Ninguna — proyecto greenfield)

## Impact

- **Infraestructura**: Docker y Supabase CLI en servidor BOSGAME M5 con Ubuntu (~12 contenedores, consumo relevante de RAM)
- **Base de datos**: PostgreSQL local (puerto 54322) con esquema custom y migraciones en `supabase/migrations/`
- **Dependencias**: Supabase CLI, Docker, docker-compose
- **Servicios**: Kong (API Gateway), GoTrue (Auth), PostgREST (REST API), Realtime, Storage (minio local), Edge Runtime (Deno)
- **Cloud**: Cuenta gratuita en supabase.com para fase 2 de migración
- **Diferencias local/cloud a tener en cuenta**: Storage usa minio (local) vs S3 (cloud), Edge Functions pueden tener diferencias sutiles con Deno Deploy, configuración de auth providers y URLs cambia
