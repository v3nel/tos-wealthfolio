# Wealthfolio for TOS 7 App Center

Packaging repository: **tos-wealthfolio** — https://github.com/v3nel/tos-wealthfolio

This tree builds two TerraMaster TOS 7 App Center Docker packages for [Wealthfolio](https://github.com/afadil/wealthfolio), a private, local-first personal finance tracker (investments, net worth, spending). The server needs a secret key and a password before it starts. One archive per architecture, from the same sources: `x86_64` (AMD64) and `aarch64` (ARM64).

The packaging in this repository (Compose templates, language file, icon, build scripts and this README) is Copyright (c) 2026 Venel, under the MIT License in `LICENSE`. Wealthfolio itself remains Copyright (c) Wealthfolio contributors, AGPL-3.0. This repository does not vendor the application. See `NOTICE`.

`publisher` in `config.ini` and `auth` in all 26 language sections are `Venel`. `help` stays the upstream issue tracker, https://github.com/afadil/wealthfolio/issues. `official` stays https://wealthfolio.app. No `TZ` value is set: the NAS decides the timezone (guide chapter 9, rule 7).

Pinned image, Docker Hub only: `afadil/wealthfolio:3.13.1`.

| TOS architecture | OCI manifest |
|---|---|
| `x86_64` (linux/amd64) | `sha256:de81c74af1e16ab08287f9f0dde8fcf250419ba333e09ee9eeaa08a3115d0434` |
| `aarch64` (linux/arm64) | `sha256:5b2e07cc15aab209e148c40b28ed6ccfe5d5c2a59ebc69d13e3038b27c69c4e4` |

Host port `18088`, user `1000:1000`, `cap_drop: ALL`, `no-new-privileges`. **It holds financial data, so it fails closed**: without `WF_AUTH_PASSWORD_HASH` the server refuses to start (`Refusing to start: listening on non-loopback address 0.0.0.0:8088 without authentication`, verified). Run `scripts/prepare-config.sh` first: it writes `data/secret.key` and `data/admin_password.txt` and prints the `WF_AUTH_PASSWORD_HASH=` line to paste into the installed Compose (each `$` doubled).

Build both archives and run the official self-test: `make`. Official self-test on 9 December 2026 (`TOSAppSelfTestingTool` 1.0.3), both archives and both source directories: **check passed, 1 warning** (`D16`: relative `./data` bind mount, a supported form per guide 9.3).

| Archive | SHA-256 |
|---|---|
| `dist/wealthfolio_x86_64.tar.gz` | `c98332734302534909849b46564949e3d73003ace253f22db4a3d886eb8d927a` |
| `dist/wealthfolio_aarch64.tar.gz` | `d01034aeec0edbda0031cded7a53efdd9aefcec1e26257fc476c931dbc5e9964` |

The same sums are in `SHA256SUMS`. The build is reproducible. Not verified on a real TOS NAS: see the test table below.

---

# Paquet TOS 7 App Center pour Wealthfolio

Paquet Docker pour le centre d'applications TerraMaster TOS 7 : [Wealthfolio](https://github.com/afadil/wealthfolio) (AGPL-3.0), suivi de finances personnelles privé et local (placements, patrimoine, dépenses). Le serveur exige une clé secrète et un mot de passe pour démarrer. Deux archives, `x86_64` (AMD64) et `aarch64` (ARM64), à partir des mêmes sources.

Guide suivi : [terramaster-tos/tos-app-pkg-tools](https://github.com/terramaster-tos/tos-app-pkg-tools) **v2.7**, chapitres 8, 9, 15 et 16. Outil officiel : `TOSAppSelfTestingTool` **v1.0.3-beta**.

## Ce qui a été construit

Chaque archive contient exactement les quatre fichiers du chapitre 9.2 : `config.ini`, `wealthfolio.lang` (26 langues), `wealthfolio.svg` (icône originale, pas le logo amont) et `docker-compose.yml` (Compose 3.8, image épinglée par empreinte, utilisateur `1000:1000`, contrôle de santé).

| Chemin | Contenu |
|---|---|
| `package/templates/` | Modèles `config.ini` et `docker-compose.yml` |
| `package/common/` | Fichier de langue et icône |
| `package/x86_64/`, `package/aarch64/` | Arbres rendus |
| `image-lock.json` | Version et empreintes SHA-256 |
| `scripts/build.sh`, `Makefile` | Construction et contrôle |
| `dist/` | Archives, sommes SHA-256, rapports de l'outil officiel |
| `LICENSE` / `NOTICE` | MIT pour le packaging (Venel) ; Wealthfolio reste AGPL-3.0 |

L'identifiant est `wealthfolio`. Catégories : `Utilities`, `Web_Services`. Interface web sur le port `18088` : `path` = `http://${ip}:18088`, `open_path` = `true`, `x-app-meta` présent.

## Version épinglée

Image `afadil/wealthfolio:3.13.1` (Docker Hub), index `sha256:a51bf08440ec3c517b728e4d5a7d9134cc564e1749eec45bd4f0b7f39573336e`, résolue le 9 décembre 2026. Chaque paquet épingle le manifeste de son architecture (tableau ci-dessus), pas l'index. L'étiquette `latest` n'est pas utilisée. L'image fixe déjà `User 1000:1000` et contient `wget`, utilisé pour le contrôle de santé. Le hash du mot de passe est propre à chaque installation et ne peut donc pas figurer dans le Compose du paquet.

## Construire

```bash
make
```

Le script télécharge `TOSAppSelfTestingTool_amd64` v1.0.3-beta (SHA-256 vérifié), régénère les arbres, produit des archives reproductibles et relance l'outil officiel.

## Installation et utilisation

1. Installer et activer **DockerEngine**, puis installer l'archive qui correspond au processeur (`uname -m` : `x86_64` ou `aarch64`).
2. **Avant le premier démarrage**, lancer `sudo sh scripts/prepare-config.sh /Volume1`. Il écrit `data/secret.key` (clé maîtresse aléatoire) et `data/admin_password.txt` (mot de passe aléatoire : le lire, puis **supprimer le fichier**), puis affiche la ligne `WF_AUTH_PASSWORD_HASH=…`. Le hash est calculé par `argon2` s'il est installé, sinon par `docker run authelia/authelia:4.39.28 authelia crypto hash generate argon2` (image téléchargée, réseau sortant requis). Le script ne remplace jamais une clé existante.
3. Éditer le Compose installé (`<volume>/@apps/DockerEngine/application/wealthfolio/docker-compose.yml`) : remplacer la ligne `WF_AUTH_PASSWORD_HASH=` par celle affichée (les `$` y sont déjà doublés en `$$`) et régler `WF_CORS_ALLOW_ORIGINS` sur l'adresse ouverte dans le navigateur (par exemple `http://192.168.1.10:18088`). Recréer le conteneur.
4. Ouvrir `http://<ip-du-nas>:18088` et se connecter avec le mot de passe du fichier.

Une application Docker n'est pas mise à jour par la plateforme (chapitre 9.6.2) : nouvelle version = désinstallation puis réinstallation. Les données sont conservées sauf si l'utilisateur coche la suppression.

## Données et droits

| Élément | Valeur |
|---|---|
| Utilisateur du conteneur | `1000:1000` |
| Capacités | `cap_drop: ALL`, `no-new-privileges` |
| Données | `./data` vers `/data` : base `wealthfolio.db`, `secret.key`, `profiles.json` |
| Réseau | port hôte `18088` vers le port conteneur `8088`, HTTP |
| Limites | 1 CPU, 512 Mo |
| Contrôle de santé | `wget` sur `/` |
| Sortant | l'application contacte `api.wealthfolio.app` (variable d'image `CONNECT_API_URL`) pour ses fonctions en ligne |
| Absents | `privileged`, `network_mode: host`, `docker.sock`, `cap_add`, fuseau `TZ` |

Perdre `data/secret.key` rend les secrets chiffrés (clés d'API de courtiers) illisibles : le sauvegarder avec la base. Le mot de passe protège l'accès web ; ne pas exposer le port sur Internet sans reverse proxy HTTPS (le cookie de session n'est « Secure » que derrière `X-Forwarded-Proto: https`).

## Ce qui a été testé

| Test | Résultat |
|---|---|
| `TOSAppSelfTestingTool -c` sur les deux archives et les deux dossiers | **check passed**, 1 avertissement (`D16`, `./data`) |
| `docker compose config` sur le Compose rendu | Valide (Compose v5.7.1 ; clé `version` signalée obsolète, conservée car le chapitre 9 exige un Compose 3.8) |
| `x86_64`, de bout en bout (script, collage du hash, démarrage) | Conteneur `healthy`, UID 1000, connexion avec le mot de passe généré acceptée (200), mauvais mot de passe refusé (401), API sans jeton refusée (401) |
| `aarch64` (**émulation QEMU**), mêmes étapes | Mêmes résultats |
| Démarrage avec `WF_AUTH_PASSWORD_HASH` vide | Le serveur refuse de démarrer (comportement voulu) |
| Installation réelle sur un NAS TOS 7 | **Non faite** : aucun NAS ni VM TOS disponible |

Avertissement `D16` de l'outil officiel : montage relatif `./data`, forme que le guide (chapitre 9.3) cite comme prise en charge. Dans ce bac à sable, le hash a été calculé avec l'image Authelia déjà présente ; la voie `argon2` n'a pas pu être essayée. Aucune donnée financière réelle n'a été saisie.

## Liste de contrôle avant soumission (chapitre 16)

| Contrôle | État |
|---|---|
| `config.ini` JSON valide, champs exigés présents, `low_version` = `7.0` | Fait |
| `open_path: true`, `path` en `http://${ip}:18088`, `x-app-meta` présent | Fait |
| `depend` contient `DockerEngine` ; `relation` contient `docker` et `DockerEngine` | Fait |
| 26 langues, `name`/`auth`/`descript` non vides, UTF-8 sans BOM, LF | Fait |
| Icône SVG nommée comme l'identifiant, moins de 50 balises | Fait |
| Image Docker Hub épinglée par empreinte, pas de `latest`, pas de `ghcr.io` | Fait |
| Pas de root, `privileged`, réseau host ni `docker.sock` ; aucun secret dans le Compose | Fait |
| Aucun port système réservé | Fait |
| Dépôt public avec une Release contenant les deux archives | À faire par le propriétaire |
| Identifiant `wealthfolio` libre sur le portail développeur | À vérifier par le propriétaire |
| Essai sur un vrai TOS 7 (x86_64 et aarch64) | À faire |
