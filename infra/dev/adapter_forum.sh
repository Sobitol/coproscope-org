#!/bin/bash
# Applique la thematique CoproScope au forum local. A lancer dans Ubuntu (WSL) en root.
set -euo pipefail
cd "$(dirname "$0")"
set -a; . ./.env; set +a
cp forum_thematique.rb /var/discourse/shared/standalone/forum_thematique.rb
docker exec -u discourse -e FORUM_ADMIN_USER app bash -lc 'cd /var/www/discourse && RAILS_ENV=production bundle exec rails runner /shared/forum_thematique.rb' 2>&1 | tail -12
rm -f /var/discourse/shared/standalone/forum_thematique.rb
