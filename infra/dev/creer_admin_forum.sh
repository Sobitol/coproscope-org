#!/bin/bash
# Cree le compte administrateur du forum local (essais). Le mot de passe est genere et range dans .env (jamais dans Git).
# A lancer dans Ubuntu (WSL) en root, depuis ce dossier.
set -euo pipefail
cd "$(dirname "$0")"
if ! grep -q '^FORUM_ADMIN_PASSWORD=' .env; then
  printf 'FORUM_ADMIN_USER=admin_essai\nFORUM_ADMIN_EMAIL=admin@example.org\nFORUM_ADMIN_PASSWORD=%s\n' "$(openssl rand -hex 12)" >> .env
fi
set -a; . ./.env; set +a

cat > /var/discourse/shared/standalone/creer_admin.rb <<'RUBY'
user = User.find_by_email(ENV["FORUM_ADMIN_EMAIL"]) || User.new
user.email = ENV["FORUM_ADMIN_EMAIL"]
user.username = ENV["FORUM_ADMIN_USER"]
user.password = ENV["FORUM_ADMIN_PASSWORD"]
user.active = true
user.admin = true
user.moderator = true
user.save!
user.activate
EmailToken.where(user_id: user.id).update_all(confirmed: true) rescue nil
puts "ADMIN OK : #{user.username} admin=#{user.admin?}"
RUBY

docker exec -u discourse \
  -e FORUM_ADMIN_EMAIL -e FORUM_ADMIN_USER -e FORUM_ADMIN_PASSWORD \
  app bash -lc 'cd /var/www/discourse && RAILS_ENV=production bundle exec rails runner /shared/creer_admin.rb'
rm -f /var/discourse/shared/standalone/creer_admin.rb
