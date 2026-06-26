#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# Levanta TODO el proyecto Polaris con un solo comando:
#   - Backend (auth, chat, docs, gateway) vía Docker Compose
#   - Frontend (Vite) en http://localhost:5173
#
# Uso:   ./run-all.sh
# Parar: Ctrl+C (detiene el frontend) y luego  docker compose down  (en irvinbot-infra)
# ─────────────────────────────────────────────────────────────────────────────
set -euo pipefail

INFRA_DIR="$(cd "$(dirname "$0")" && pwd)"
FRONT_DIR="$INFRA_DIR/../irvinbot-frontend"

echo "▶ 1/3  Verificando configuración…"
[ -f "$INFRA_DIR/.env" ] || { echo "❌ Falta irvinbot-infra/.env (copia .env.example y complétalo)"; exit 1; }
[ -d "$FRONT_DIR" ]      || { echo "❌ No se encontró irvinbot-frontend junto a irvinbot-infra"; exit 1; }

echo "▶ 2/3  Levantando backend con Docker (auth, chat, docs, gateway)…"
cd "$INFRA_DIR"
docker compose up -d --build

echo ""
echo "    ✅ Backend arriba:"
echo "       gateway → http://localhost:8000   (único punto de entrada del front)"
echo "       auth    → http://localhost:8001/health"
echo "       chat    → http://localhost:8002/health"
echo "       docs    → http://localhost:8003/health"
echo "       logs    → (en irvinbot-infra)  docker compose logs -f"
echo ""

echo "▶ 3/3  Iniciando frontend (Vite)…"
cd "$FRONT_DIR"
[ -d node_modules ] || npm install
echo "    → Abre http://localhost:5173"
npm run dev
