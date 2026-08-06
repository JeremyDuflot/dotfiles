#!/bin/bash
# ============================================================
# Installe toutes les extensions VSCode listées dans extensions.txt
# À exécuter depuis PowerShell ou le terminal Windows (pas WSL2)
# Prérequis : VSCode installé + commande "code" disponible dans le PATH
# Usage : bash install-vscode-extensions.sh
# ============================================================

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
EXTENSIONS_FILE="$DOTFILES_DIR/vscode/extensions.txt"

while IFS= read -r extension; do
  # Ignore les lignes vides et les commentaires
  [[ -z "$extension" || "$extension" == \#* ]] && continue
  echo "Installation de : $extension"
  code --install-extension "$extension"
done < "$EXTENSIONS_FILE"

echo "Toutes les extensions ont été installées."
