#!/bin/bash
# ----------------------------------------------------------------------
# Déploiement continu « pull » pour o2switch.
# Lancé par une tâche cron cPanel toutes les 5 minutes : récupère la
# branche "deploy" (site déjà construit par GitHub Actions) et met à jour
# le dossier web seulement si une nouvelle version est disponible.
# Aucun identifiant n'est nécessaire : le dépôt est public, lecture seule.
# ----------------------------------------------------------------------
set -euo pipefail
umask 022

REPO_URL="${REPO_URL:-https://github.com/webopsway/cap-france2027.git}"
BRANCH="${BRANCH:-deploy}"
# Dossier racine du site (à adapter si le domaine pointe ailleurs que public_html).
TARGET="${TARGET:-$HOME/public_html}"
CACHE="${CACHE:-$HOME/.cache/cap-france2027-deploy}"
STATE="$CACHE.version"
LOCK="$CACHE.lock"

log() { printf '%s %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*"; }

# Garde-fous : on refuse de synchroniser (avec suppression) un dossier
# dangereux, en cas d'erreur de configuration.
TARGET="${TARGET%/}"
case "$TARGET" in
  ""|"/"|"$HOME"|"$HOME/") log "ERREUR : TARGET invalide ($TARGET)"; exit 1 ;;
esac
[ -d "$TARGET" ] || { log "ERREUR : $TARGET n'existe pas"; exit 1; }
command -v git   >/dev/null || { log "ERREUR : git introuvable";   exit 1; }

# Une seule exécution à la fois.
mkdir -p "$(dirname "$CACHE")"
exec 9>"$LOCK"
flock -n 9 || exit 0

# Le dépôt Git local (sans fichiers) est dans $CACHE ; ses fichiers sont
# extraits directement dans $TARGET. Git ne supprime que les fichiers qu'il
# a lui-même publiés : .well-known (certificat SSL), cgi-bin et tout autre
# fichier ajouté à la main dans le dossier web restent intacts.
export GIT_DIR="$CACHE" GIT_WORK_TREE="$TARGET"
if [ ! -f "$CACHE/HEAD" ]; then
  git init --quiet
  git remote add origin "$REPO_URL"
fi

git fetch --quiet --depth 1 origin "$BRANCH"
NEW="$(git rev-parse FETCH_HEAD)"
CUR="$(cat "$STATE" 2>/dev/null || true)"
[ "$NEW" = "$CUR" ] && exit 0   # rien de nouveau

# Contrôle minimal : la version doit contenir une page d'accueil.
git cat-file -e "$NEW:index.html" 2>/dev/null \
  || { log "ERREUR : index.html absent de $NEW, publication annulée"; exit 1; }

git reset --quiet --hard "$NEW"
git gc --quiet --prune=now 2>/dev/null || true

echo "$NEW" > "$STATE"
log "Publié : $(git show "$NEW:VERSION.txt" 2>/dev/null || echo "$NEW")"
