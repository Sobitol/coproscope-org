#!/usr/bin/env python3
"""Cree la liste des bêta-testeurs (si absente) et ecrit compteurs.json : deux nombres, rien d'autre.

- « attente » : inscrits CONFIRMES a la liste d'attente du produit fini.
- « testeurs » : inscrits CONFIRMES a la liste des bêta-testeurs.
Seuls les nombres sont ecrits : jamais une adresse, jamais un nom.
Lit .env (LISTMONK_ADMIN_USER / LISTMONK_ADMIN_PASSWORD). Usage :
    python3 deux_listes_et_compteurs.py [chemin_de_sortie.json]
"""
import datetime
import http.cookiejar
import json
import re
import sys
import urllib.parse
import urllib.request

BASE = "http://localhost:9100"
NOM_ATTENTE = "Liste d'attente CoproScope"
NOM_TESTEURS = "Bêta-testeurs CoproScope"
SORTIE = sys.argv[1] if len(sys.argv) > 1 else "compteurs.json"

env = {}
with open(".env", encoding="utf-8") as f:
    for ligne in f:
        ligne = ligne.strip()
        if ligne and not ligne.startswith("#") and "=" in ligne:
            cle, val = ligne.split("=", 1)
            env[cle] = val

jar = http.cookiejar.CookieJar()
ouvreur = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(jar))


def appel(url, donnees=None, methode=None, json_corps=None):
    entetes, corps = {}, None
    if json_corps is not None:
        corps, entetes = json.dumps(json_corps).encode(), {"Content-Type": "application/json"}
    elif donnees is not None:
        corps = urllib.parse.urlencode(donnees).encode()
    requete = urllib.request.Request(url, data=corps, headers=entetes, method=methode)
    with ouvreur.open(requete, timeout=30) as r:
        return r.read().decode()


page = appel(BASE + "/admin/login")
nonce = next((c.value for c in jar if c.name == "nonce"), "")
if not nonce:
    m = re.search(r'name="nonce" value="([^"]+)"', page)
    nonce = m.group(1) if m else ""
appel(BASE + "/admin/login", donnees={"username": env["LISTMONK_ADMIN_USER"], "password": env["LISTMONK_ADMIN_PASSWORD"], "nonce": nonce, "next": "/admin"})

listes = json.loads(appel(BASE + "/api/lists?per_page=all"))["data"]["results"]
par_nom = {l["name"]: l for l in listes}
if NOM_TESTEURS not in par_nom:
    appel(BASE + "/api/lists", methode="POST", json_corps={
        "name": NOM_TESTEURS, "type": "public", "optin": "double", "tags": [],
        "description": "Essayez CoproScope avant tout le monde et dites-nous ce qui ne va pas.",
    })
    listes = json.loads(appel(BASE + "/api/lists?per_page=all"))["data"]["results"]
    par_nom = {l["name"]: l for l in listes}
    print("liste créée :", NOM_TESTEURS)


def confirmes(liste):
    q = urllib.parse.urlencode({"list_id": liste["id"], "subscription_status": "confirmed", "per_page": 1})
    return json.loads(appel(BASE + "/api/subscribers?" + q))["data"]["total"]


resultat = {
    "attente": confirmes(par_nom[NOM_ATTENTE]),
    "testeurs": confirmes(par_nom[NOM_TESTEURS]),
    "mis_a_jour": datetime.date.today().isoformat(),
}
with open(SORTIE, "w", encoding="utf-8", newline="\n") as f:
    json.dump(resultat, f, ensure_ascii=False)
    f.write("\n")
print("compteurs :", resultat)
