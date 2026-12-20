# Plan du site coproscope.org

État : plan validé dans ses grandes lignes par le propriétaire le 20/12/2026. Rien n'est encore installé, loué ni payé. Les points marqués « à vérifier » le sont avant toute mise en œuvre.

## But

Un site public pour CoproScope :

1. une page d'accueil qui présente le projet ;
2. un recueil des adresses mail des personnes intéressées (liste d'attente), avec confirmation par mail ;
3. une interface d'administration pour la personne qui tient le site ;
4. un forum pour la communauté.

## Principes

- **Tout en logiciel libre.** Seule exception acceptée : le service d'envoi de mails (voir plus bas), remplaçable sans rien casser.
- **Rien de personnel dans ce dépôt public** : ni adresse mail, ni message, ni sauvegarde, ni mot de passe, ni clé d'accès.
- **Reprendre des briques existantes** plutôt que d'écrire du code.
- **Tout le réglage est écrit dans ce dépôt**, pour qu'un autre serveur puisse être remonté à l'identique.

## Les briques

| Besoin | Brique | Licence | Remarque |
|---|---|---|---|
| Page d'accueil | Page statique (en cours d'écriture dans une autre session) | — | Mise en ligne par GitHub Pages ou par le serveur, à trancher |
| Liste de mails et administration | Listmonk | AGPL-3.0 | Double confirmation d'inscription ; export et effacement par inscrit à vérifier sur la version actuelle |
| Forum et modération | Discourse | GPL-2.0 | Au moins 2 Go de mémoire ; l'envoi de mails est indispensable |
| HTTPS automatique et aiguillage | Caddy | Apache-2.0 | Un sous-domaine par outil |
| Sauvegardes chiffrées | restic | BSD-2 | Copie quotidienne hors du serveur |
| Surveillance | Uptime Kuma | MIT | Alerte par mail si un service tombe |
| Serveur | Un VPS OVH « VPS-1 », 4 Go, environ 4,57 € TTC par mois | — | Prix à confirmer à la commande |

Les licences sont citées de mémoire : à revérifier dans les dépôts de chaque projet avant publication.

## Adresses

- `coproscope.org` : la page d'accueil ;
- `forum.coproscope.org` : le forum ;
- `liste.coproscope.org` : la liste de mails et son administration ;
- `etat.coproscope.org` : la surveillance (réservée à l'administrateur).

Le domaine est réservé chez OVH. Les enregistrements DNS se posent avec le connecteur OVH.

## Envoi de mails

Choix : **un relais d'envoi externe**, authentifié, plutôt qu'un envoi direct depuis le serveur.

- OVH indique que le port 25 sortant est bloqué par défaut sur son infrastructure, et une adresse de serveur neuve n'a aucune réputation.
- Offres gratuites annoncées par des comparatifs, à vérifier sur les pages officielles : environ 200 mails par jour (Mailjet), 300 par jour (Brevo).
- Réglages obligatoires sur le domaine : SPF, DKIM, DMARC, enregistrement inverse du serveur.
- Lien de désinscription en un clic dans chaque lettre (à vérifier dans Listmonk).
- Adresse d'envoi dédiée (par exemple `lettre@coproscope.org`), distincte de toute boîte personnelle.
- Taux de plaintes visé : sous 0,3 %.
- Démarrage progressif : pas de gros envoi le premier jour.
- Test de la lettre avant chaque campagne.

## Connexion au forum

Au lancement : **mail et mot de passe, Google, GitHub.**

- Pas de Facebook au lancement : validation de l'application lourde, et lien inutile entre le forum et le compte.
- Pas de FranceConnect : habilitation de l'État, ouverture au privé très restrictive. À reconsidérer plus tard.
- Les clés d'accès Google et GitHub sont créées par l'administrateur lui-même et saisies directement sur le serveur, jamais dans ce dépôt.
- La page de confidentialité dit que Google et GitHub savent que la personne se connecte au forum.

## Administration

Deux écrans séparés au début : celui de Listmonk (inscrits, envois) et celui de Discourse (membres, modération, réglages). Un service de connexion unique n'est pas prévu : pour une seule personne qui administre, il ajouterait un outil à maintenir. Discourse sait déjà se brancher sur un tel service si on en ajoute un plus tard. Double authentification obligatoire sur les comptes d'administration.

## Sécurité

- connexion au serveur par clé uniquement, pas de mot de passe ;
- pare-feu : seuls les ports du web et de l'accès d'administration sont ouverts ;
- mises à jour de sécurité automatiques du système ;
- anti-spam à l'inscription (piste : une solution libre de vérification sans traceur, à choisir) ;
- mots de passe et clés dans un fichier de secrets sur le serveur, jamais dans le dépôt.

## Sauvegardes

Copie chiffrée chaque nuit de la base de Listmonk, de la base de Discourse et de leurs fichiers, vers un espace de stockage externe au serveur. Le lieu et son coût seront proposés avant toute commande. Un essai de remise en place est fait avant l'ouverture au public.

## Données personnelles

- Registre des traitements : modèle officiel de la CNIL, une fiche par activité (liste de mails, forum, site).
- Texte d'information aux inscrits : à partir des exemples officiels de la CNIL, adaptés.
- Mentions légales : rédigées à partir de Légifrance, avec la date de la version lue. **Elles demandent le nom de la personne ou de la structure qui édite le site : choix de l'administrateur, à faire avant l'ouverture au public.**
- Durée de conservation des adresses et procédure d'effacement à écrire.
- Pas de statistiques de visite au lancement, donc pas de bandeau de cookies à prévoir.

## Chantiers

| N° | Chantier | Dépend de | Ce que l'administrateur doit faire |
|---|---|---|---|
| 1 | Page d'accueil | — | Valider la page |
| 2 | Serveur, adresses, HTTPS, sécurité | Commande du serveur | Confirmer la commande |
| 3 | Mails : relais, SPF/DKIM/DMARC | 2 | Ouvrir le compte chez le relais |
| 4 | Liste d'attente (Listmonk) | 2, 3 | Valider le formulaire |
| 5 | Forum (Discourse) et connexions | 2, 3 | Créer les accès Google et GitHub |
| 6 | Sauvegardes et surveillance | 2 | Confirmer le lieu et le coût du stockage |
| 7 | Données personnelles et mentions légales | 4, 5 | Choisir l'éditeur du site |
| 8 | Licence du dépôt | — | Choisir parmi deux options expliquées |

## Points à vérifier avant de s'y fier

- exports et effacement par inscrit dans Listmonk (source de 2019 seulement) ;
- désinscription en un clic dans Listmonk ;
- outils d'export et d'effacement des données d'un membre dans Discourse ;
- cohabitation de Discourse avec Caddy sur le même serveur (Discourse a son propre installateur) ;
- prix et limites gratuites des relais d'envoi, sur leurs pages officielles ;
- licences de chaque brique.
