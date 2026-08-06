#!/bin/bash
# ============================================================
# Script d'installation automatique — Environnement Dev complet
# À exécuter DANS Ubuntu (WSL2), pas sur Windows
# Usage : bash install.sh
# ============================================================

set -e

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=== 1/8 : Mise à jour du système ==="
sudo apt update && sudo apt upgrade -y
sudo apt install -y curl git build-essential zsh

echo "=== 2/8 : Installation oh-my-zsh ==="
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

echo "=== 3/8 : Plugins zsh (autosuggestions + syntax highlighting) ==="
git clone https://github.com/zsh-users/zsh-autosuggestions ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions 2>/dev/null || true
git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting 2>/dev/null || true

echo "=== 4/8 : NVM + Node LTS ==="
if [ ! -d "$HOME/.nvm" ]; then
  curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
fi
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
nvm install --lts
nvm use --lts

echo "=== 5/8 : pnpm (via corepack - méthode officielle) ==="
# NOTE : si "npm install -g pnpm" a été utilisé avant, ça crée des conflits
# EEXIST avec corepack. Toujours passer par corepack en premier.
corepack disable 2>/dev/null || true
corepack enable
corepack prepare pnpm@latest --activate

echo "=== 6/8 : Outils CLI pro ==="
sudo apt install -y ripgrep fd-find bat jq htop tmux wslu gh

echo "=== 6bis/8 : Navigateur par défaut pour WSL2 (ouvre les liens sur Windows) ==="
if ! grep -q "BROWSER=\"wslview\"" "$HOME/.zshrc" 2>/dev/null; then
  echo 'export BROWSER="wslview"' >> "$HOME/.zshrc"
fi

echo "=== 7/8 : Paquets npm globaux ==="
# pnpm est géré par corepack (étape 5), on ne le réinstalle pas ici
while read -r package; do
  [ -n "$package" ] && [ "$package" != "pnpm" ] && npm install -g "$package"
done < "$DOTFILES_DIR/scripts/npm-globals.txt"

echo "=== 8/8 : Liens symboliques des configs ==="
ln -sf "$DOTFILES_DIR/zsh/.zshrc" "$HOME/.zshrc"
ln -sf "$DOTFILES_DIR/git/.gitconfig" "$HOME/.gitconfig"
mkdir -p "$HOME/dev/databases"
cp "$DOTFILES_DIR/docker/docker-compose.yml" "$HOME/dev/databases/docker-compose.yml"

chsh -s $(which zsh)

echo ""
echo "============================================"
echo " Installation terminée !"
echo "============================================"
echo ""
echo "ÉTAPES MANUELLES RESTANTES :"
echo "1. Redémarre ton terminal (ou 'exec zsh')"
echo "2. Édite ~/.gitconfig avec ton vrai nom/email"
echo "3. Sur Windows : copie wsl/.wslconfig vers C:\\Users\\<toi>\\.wslconfig"
echo "4. Sur Windows : copie vscode/settings.json dans VSCode (Ctrl+Shift+P > Open User Settings JSON)"
echo "5. Installe les extensions VSCode : bash scripts/install-vscode-extensions.sh"
echo "6. Installe Docker Desktop manuellement (pas de CLI officielle pour Windows)"
echo "7. Installe JetBrains Mono manuellement depuis jetbrains.com/mono"
echo ""
