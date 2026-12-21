#!/bin/bash
# Essai de remise en place : restaure la derniere sauvegarde dans une base jetable
# et compare le nombre d'inscrits avec celui de la base en service.
# Une sauvegarde qu'on n'a jamais restauree ne compte pas.
set -euo pipefail
cd "$(dirname "$0")"
set -a; . ./.env; set +a
export RESTIC_PASSWORD RESTIC_REPOSITORY="${DEPOT_SAUVEGARDE:-/root/sauvegardes_essai}"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"; docker exec dev-base-1 psql -U listmonk -d postgres -c "DROP DATABASE IF EXISTS essai_restauration" >/dev/null 2>&1 || true' EXIT

restic restore latest --target "$TMP"
DUMP="$(find "$TMP" -name listmonk.dump | head -1)"
[ -n "$DUMP" ] || { echo "ECHEC : pas de copie de la base dans la sauvegarde"; exit 1; }

docker exec dev-base-1 psql -U listmonk -d postgres -c "DROP DATABASE IF EXISTS essai_restauration" >/dev/null
docker exec dev-base-1 psql -U listmonk -d postgres -c "CREATE DATABASE essai_restauration" >/dev/null
docker exec -i dev-base-1 pg_restore -U listmonk -d essai_restauration --no-owner < "$DUMP"

ATTENDU="$(docker exec dev-base-1 psql -U listmonk -d listmonk -tAc 'SELECT count(*) FROM subscribers')"
OBTENU="$(docker exec dev-base-1 psql -U listmonk -d essai_restauration -tAc 'SELECT count(*) FROM subscribers')"
echo "inscrits en service : $ATTENDU ; inscrits restaures : $OBTENU"
[ "$ATTENDU" = "$OBTENU" ] && echo "RESTAURATION OK" || { echo "ECHEC : les nombres different"; exit 1; }
[ -f "$(find "$TMP" -name forum.tar.gz | head -1)" ] && echo "sauvegarde du forum presente" || echo "ATTENTION : pas de sauvegarde du forum"
