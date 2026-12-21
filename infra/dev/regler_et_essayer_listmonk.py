#!/usr/bin/env python3
"""Regle Listmonk pour les essais locaux (envoi vers la fausse boite) et fait un essai d'inscription.

Aucune donnee reelle : l'adresse d'essai est fictive. Lit .env dans le dossier courant.
Usage : python3 regler_et_essayer_listmonk.py
"""
import http.cookiejar
import json
import re
import urllib.parse
import urllib.request

BASE = "http://localhost:9100"
MAILPIT = "http://localhost:8125"


def lire_env(chemin=".env"):
    valeurs = {}
    with open(chemin, encoding="utf-8") as f:
        for ligne in f:
            ligne = ligne.strip()
            if ligne and not ligne.startswith("#") and "=" in ligne:
                cle, val = ligne.split("=", 1)
                valeurs[cle] = val
    return valeurs


jar = http.cookiejar.CookieJar()
ouvreur = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(jar))


def appel(url, donnees=None, methode=None, json_corps=None):
    entetes = {}
    corps = None
    if json_corps is not None:
        corps = json.dumps(json_corps).encode()
        entetes["Content-Type"] = "application/json"
    elif donnees is not None:
        corps = urllib.parse.urlencode(donnees).encode()
    requete = urllib.request.Request(url, data=corps, headers=entetes, method=methode)
    with ouvreur.open(requete, timeout=30) as reponse:
        return reponse.read().decode()


env = lire_env()

# 1. Connexion a l'administration
page = appel(BASE + "/admin/login")
nonce = next((c.value for c in jar if c.name == "nonce"), "")
if not nonce:
    m = re.search(r'name="nonce" value="([^"]+)"', page)
    nonce = m.group(1) if m else ""
appel(
    BASE + "/admin/login",
    donnees={
        "username": env["LISTMONK_ADMIN_USER"],
        "password": env["LISTMONK_ADMIN_PASSWORD"],
        "nonce": nonce,
        "next": "/admin",
    },
)
print("connexion administration : ok")

# 2. Reglages : envoi vers la fausse boite, adresse du site
reglages = json.loads(appel(BASE + "/api/settings"))["data"]
reglages["app.root_url"] = BASE
reglages["app.lang"] = "fr"
smtp = reglages["smtp"][0]
smtp.update(
    {
        "enabled": True,
        "host": "fausse-boite",
        "port": 1025,
        "auth_protocol": "none",
        "tls_type": "none",
        "username": "",
        "password": "",
    }
)
appel(BASE + "/api/settings", methode="PUT", json_corps=reglages)
print("reglages envoyes (envoi vers la fausse boite)")

import time

time.sleep(6)  # Listmonk redemarre apres un changement de reglages

# 3. Liste publique a double confirmation
listes = json.loads(appel(BASE + "/api/lists"))["data"]["results"]
publique = next(l for l in listes if l["type"] == "public" and l["optin"] == "double")
if publique["name"] == "Opt-in list":
    appel(
        BASE + "/api/lists/%d" % publique["id"],
        methode="PUT",
        json_corps={
            "name": "Liste d'attente CoproScope",
            "type": "public",
            "optin": "double",
            "tags": publique.get("tags") or [],
            "description": "Soyez prévenu de l'ouverture de CoproScope.",
        },
    )
    publique["name"] = "Liste d'attente CoproScope"
print("liste d'essai :", publique["name"])

# 4. Inscription d'essai par le formulaire public
adresse = "essai.inscrit@example.org"
appel(
    BASE + "/subscription/form",
    donnees={"email": adresse, "name": "Inscrit d'essai", "l": publique["uuid"], "nonce": ""},
)
time.sleep(4)

# 5. La fausse boite a-t-elle recu le mail de confirmation ?
messages = json.loads(urllib.request.urlopen(MAILPIT + "/api/v1/messages", timeout=15).read())
for m in messages["messages"]:
    print("mail recu :", m["Subject"], "->", [d["Address"] for d in m["To"]])
if not messages["messages"]:
    print("AUCUN MAIL RECU")
