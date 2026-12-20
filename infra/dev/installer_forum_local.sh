#!/bin/bash
# Installe Discourse (forum) pour les essais locaux, avec envoi des mails vers la fausse boite (Mailpit).
# A lancer dans Ubuntu (WSL) en root. Adresse : http://forum.localhost/
# Aucune donnee reelle. Rien n'est ouvert sur internet (pas de certificat, pas de nom de domaine public).
set -euo pipefail

cd /var
if [ ! -d /var/discourse ]; then
  git clone --depth 1 https://github.com/discourse/discourse_docker.git /var/discourse
fi
cd /var/discourse

python3 - <<'PY'
import re
src = open("samples/standalone.yml", encoding="utf-8").read()
src = src.replace('  - "443:443" # https\n', '')
src = re.sub(r'.*"templates/web\.ssl\.template\.yml".*\n', '', src)
src = re.sub(r'.*"templates/web\.letsencrypt\.ssl\.template\.yml".*\n', '', src)
src = re.sub(r"DISCOURSE_HOSTNAME: .*", "DISCOURSE_HOSTNAME: 'forum.localhost'", src)
src = re.sub(r"DISCOURSE_DEVELOPER_EMAILS: .*", "DISCOURSE_DEVELOPER_EMAILS: 'admin@example.org'", src)
src = re.sub(r"#?DISCOURSE_SMTP_ADDRESS: .*", "DISCOURSE_SMTP_ADDRESS: 172.17.0.1", src)
src = re.sub(r"#?DISCOURSE_SMTP_PORT: .*", "DISCOURSE_SMTP_PORT: 1025", src)
src = re.sub(r"#?DISCOURSE_SMTP_USER_NAME: .*\n", "", src)
src = re.sub(r"#?DISCOURSE_SMTP_PASSWORD: .*\n", "", src)
src = re.sub(r"#?DISCOURSE_SMTP_ENABLE_START_TLS: .*", "DISCOURSE_SMTP_ENABLE_START_TLS: false", src)
src = re.sub(r"#?LETSENCRYPT_ACCOUNT_EMAIL: .*\n", "", src)
src = re.sub(r"#?DISCOURSE_NOTIFICATION_EMAIL: .*\n", "", src)
src = re.sub(r"UNICORN_WORKERS: .*", "UNICORN_WORKERS: 2", src)
src = re.sub(r"db_shared_buffers: .*", "db_shared_buffers: '128MB'", src)
open("containers/app.yml", "w", encoding="utf-8").write(src)
PY

grep -nE 'HOSTNAME|SMTP|"80:80"|443|letsencrypt|ssl' containers/app.yml || true
./launcher bootstrap app
./launcher start app
echo "FORUM PRET : http://forum.localhost/"
