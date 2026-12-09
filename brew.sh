#!/usr/bin/env bash

set -euo pipefail

echo "→ Vérification de Homebrew..."

if ! command -v brew >/dev/null 2>&1; then
    echo "Erreur : Homebrew n'est pas installé."
    exit 1
fi

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"

echo
STATE_DIR="$HOME/.local/state/dotfiles"
umask 077
mkdir -p -- "$STATE_DIR"
STATE_DIR="$(cd "$STATE_DIR" && pwd -P)"
case "$STATE_DIR/" in
    "$DOTFILES_DIR/"*)
        printf 'L’inventaire Homebrew doit rester hors du dépôt.\n' >&2
        exit 1
        ;;
esac
LOCAL_BREWFILE="$STATE_DIR/Brewfile.local"
if [[ -L "$LOCAL_BREWFILE" || ( -e "$LOCAL_BREWFILE" && ! -f "$LOCAL_BREWFILE" ) ]]; then
    printf 'Impossible de remplacer ce chemin : %s\n' "$LOCAL_BREWFILE" >&2
    exit 1
fi
echo "→ Génération de l’inventaire Homebrew local..."

brew bundle dump \
    --file="$LOCAL_BREWFILE" \
    --force

echo
echo "✓ Inventaire mis à jour : $LOCAL_BREWFILE"
