#!/bin/bash
# Instala la configuración de Traefik para Supabase
# Ejecutar con: sudo bash traefik-conf.d/install.sh

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "=== Instalando config Traefik para Supabase ==="

# 1. Copiar config de Supabase
cp "$SCRIPT_DIR/supabase.yml" /etc/traefik/conf.d/supabase.yml
echo "[OK] /etc/traefik/conf.d/supabase.yml"

# 2. Actualizar oauth2-proxy.yml con las entradas de Supabase
cp "$SCRIPT_DIR/oauth2-proxy-updated.yml" /etc/traefik/conf.d/oauth2-proxy.yml
echo "[OK] /etc/traefik/conf.d/oauth2-proxy.yml (actualizado con supabase)"

echo ""
echo "=== Traefik recargará automáticamente (watch: true) ==="
echo ""
echo "URLs disponibles:"
echo "  Studio:  https://supabase.titan.monghit.com (OAuth2)"
echo "  API:     https://supabase-api.titan.monghit.com (JWT)"
echo "  LAN:     http://supabase.titan / http://supabase-api.titan"
echo ""
echo "DNS: *.monghit.com wildcard ya cubre ambos subdominios."
