#!/bin/bash
# Reglages du forum local : langue francaise, titre. A lancer dans Ubuntu (WSL) en root.
set -euo pipefail
cat > /var/discourse/shared/standalone/reglages.rb <<'RUBY'
SiteSetting.default_locale = "fr"
SiteSetting.title = "Forum CoproScope"
SiteSetting.site_description = "Le forum des utilisateurs de CoproScope"
puts "REGLAGES OK : langue=#{SiteSetting.default_locale} titre=#{SiteSetting.title}"
RUBY
docker exec -u discourse app bash -lc 'cd /var/www/discourse && RAILS_ENV=production bundle exec rails runner /shared/reglages.rb' 2>&1 | tail -3
rm -f /var/discourse/shared/standalone/reglages.rb
