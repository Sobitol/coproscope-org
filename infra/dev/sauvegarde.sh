#!/bin/bash
# Sauvegarde chiffree (restic, libre) de la liste de mails et du forum.
# A lancer dans Ubuntu (WSL) en root. Le depot de sauvegarde est local pour les essais ;
# sur le vrai serveur il sera un espace de stockage externe.
set -euo pipefail
cd "$(dirname "$0")"
set -a; . ./.env; set +a

DEPOT="${DEPOT_SAUVEGARDE:-/root/sauvegardes_essai}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

command -v restic >/dev/null || { apt-get update -qq && apt-get install -y -qq restic; }

if [ -z "${RESTIC_PASSWORD:-}" ]; then
  echo "RESTIC_PASSWORD=$(openssl rand -hex 16)" >> .env
  set -a; . ./.env; set +a
fi
export RESTIC_PASSWORD RESTIC_REPOSITORY="$DEPOT"
[ -d "$DEPOT" ] || restic init

# 1. Liste de mails : copie complete de la base
docker exec dev-base-1 pg_dump -U listmonk -Fc listmonk > "$TMP/listmonk.dump"

# 2. Forum : sauvegarde integrante de Discourse (base et fichiers)
docker exec app discourse backup >/dev/null 2>&1 || true
DERNIERE="$(ls -t /var/discourse/shared/standalone/backups/default/*.tar.gz 2>/dev/null | head -1 || true)"
[ -n "$DERNIERE" ] && cp "$DERNIERE" "$TMP/forum.tar.gz"

restic backup "$TMP" --tag essai
restic forget --keep-daily 7 --keep-weekly 4 --prune >/dev/null
restic snapshots | tail -4
