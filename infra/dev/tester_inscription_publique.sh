#!/bin/bash
# Verifie que la page d'accueil (une autre adresse) peut s'inscrire a la liste d'attente.
set -uo pipefail
cd "$(dirname "$0")"
H=http://localhost:9101
echo "--- listes publiques"
curl -s "$H/api/public/lists"; echo
UUID="$(curl -s "$H/api/public/lists" | python3 -c 'import sys,json; print(json.load(sys.stdin)[0]["uuid"])')"
echo "--- preuve d'autorisation (preflight)"
curl -s -i -X OPTIONS "$H/api/public/subscription" -H 'Origin: http://localhost:8786' | head -6
echo "--- inscription depuis la page"
curl -s -X POST "$H/api/public/subscription" -H 'Content-Type: application/json' -H 'Origin: http://localhost:8786' \
  -d "{\"email\":\"page.essai@example.org\",\"name\":\"Essai page\",\"list_uuids\":[\"$UUID\"]}"; echo
echo "--- l'administration n'est pas exposee ici"
curl -s -o /dev/null -w '%{http_code}\n' "$H/admin"
