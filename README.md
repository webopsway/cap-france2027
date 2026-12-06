# Cap France 2027

Site de propositions pour l’élection présidentielle de 2027.
Site 100 % statique (Jamstack) généré avec [Astro](https://astro.build), hébergé chez o2switch.

## Ajouter une proposition

Créer un fichier Markdown dans `src/content/propositions/`, par exemple `logement-etudiant.md` :

```markdown
---
titre: "Titre de la proposition"
theme: "Logement"          # liste des thèmes : src/content.config.ts
resume: "Résumé en une ou deux phrases (280 caractères max)."
ordre: 10                  # ordre d'affichage
sources:
  - titre: "Nom de la source"
    url: "https://..."
brouillon: false           # true = non publié
---

Texte de la proposition…
```

L’adresse de la page sera `/propositions/logement-etudiant/`.

## Travailler en local

Node.js 22 (voir `.nvmrc`).

```bash
npm ci
npm run dev      # http://localhost:4321
npm run build    # génère dist/
```

## Déploiement continu (mode « pull »)

1. À chaque push sur `main`, GitHub Actions (`.github/workflows/deploy.yml`) construit le site et publie le résultat sur la branche `deploy`.
2. Sur o2switch, une tâche cron lance `deploy/o2switch-pull.sh` toutes les 5 minutes. Le script récupère la branche `deploy` et met à jour le dossier web seulement s’il y a une nouvelle version.

GitHub ne se connecte jamais au serveur : aucun identifiant o2switch n’est stocké sur GitHub, et la liste blanche SSH d’o2switch n’est pas concernée. Le dépôt étant public, le serveur le lit sans clé.

### Installation sur o2switch (une seule fois)

Dans cPanel, ouvrir **Terminal** (ou se connecter en SSH), puis :

```bash
# 1. Vérifier que le serveur peut joindre GitHub
git ls-remote https://github.com/webopsway/cap-france2027.git deploy

# 2. Installer le script hors du dossier web
mkdir -p ~/bin ~/logs
curl -fsSL -o ~/bin/cap-deploy.sh \
  https://raw.githubusercontent.com/webopsway/cap-france2027/main/deploy/o2switch-pull.sh
chmod 700 ~/bin/cap-deploy.sh

# 3. Premier lancement à la main
~/bin/cap-deploy.sh
```

Par défaut le site est publié dans `~/public_html`. Si le domaine pointe vers un autre dossier (domaine additionnel), préfixer la commande : `TARGET=$HOME/mon-dossier ~/bin/cap-deploy.sh`.

Le script ne supprime que les fichiers qu’il a lui-même publiés : `.well-known` (certificat SSL), `cgi-bin` et les autres fichiers posés à la main restent en place. En revanche, les fichiers du site qui portent le même nom (par exemple un `index.html` existant) sont remplacés.

Puis dans cPanel, **Tâches Cron**, ajouter (toutes les 5 minutes) :

```
*/5 * * * * /bin/bash $HOME/bin/cap-deploy.sh >> $HOME/logs/cap-deploy.log 2>&1
```

Le journal `~/logs/cap-deploy.log` indique chaque publication. La version en ligne est visible sur `/VERSION.txt`.

## Sécurité

- `public/.htaccess` : HTTPS obligatoire, HSTS, CSP stricte (aucun script ni style en ligne, aucun contenu tiers), protection contre l’affichage dans une iframe, `nosniff`, fichiers cachés bloqués, pas de listing de dossiers.
- Le build échoue si une page contient du script ou du style en ligne (il serait bloqué par la CSP).
- Actions GitHub épinglées par empreinte (SHA), droits minimaux, `npm audit` à chaque build, mises à jour proposées par Dependabot.
- Aucun secret dans le dépôt.

**HSTS** : n’activer le domaine en production qu’une fois le certificat SSL (AutoSSL) en place, sinon les visiteurs ne pourront plus accéder au site pendant la durée indiquée.
