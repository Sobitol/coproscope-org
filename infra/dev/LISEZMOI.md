# Essais en local

Tout tourne sur un seul poste, avec de fausses données, et rien n'est ouvert sur internet.

| Adresse | Ce que c'est |
|---|---|
| http://localhost:9100/subscription/form | Formulaire d'inscription à la liste d'attente (Listmonk) |
| http://localhost:9100/admin | Administration de la liste de mails |
| http://forum.localhost/ | Forum (Discourse) |
| http://localhost:8125/ | Fausse boîte aux lettres : tous les mails du site arrivent ici et n'en sortent jamais |

## Mise en route (Ubuntu dans WSL, en root)

1. Copier `.env.example` en `.env` et remplir les mots de passe (le fichier `.env` reste sur le poste).
2. `docker compose --env-file .env up -d` : liste de mails et fausse boîte.
3. `python3 regler_et_essayer_listmonk.py` : règle l'envoi vers la fausse boîte et fait une inscription d'essai.
4. `bash installer_forum_local.sh` : installe le forum (plusieurs minutes, environ 4 Go).
5. `bash creer_admin_forum.sh` : crée le compte administrateur du forum ; le mot de passe est généré dans `.env`.

## À faire ensuite

- Passer les écrans et les mails en français.
- Brancher les connexions Google et GitHub (au moment de la mise en ligne : elles demandent l'adresse publique).
- Sauvegarde et remise en place d'essai.
