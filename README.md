# Dotfiles — Environnement Dev Full-Stack

Configuration complète et reproductible de mon environnement de développement.
Stack : **Windows 11 + WSL2/Ubuntu + Docker + VSCode**, pour du dev Angular, Laravel, Next.js/Vite.

## Pourquoi ce repo existe

Pour ne jamais avoir à reconfigurer une machine à la main. Si je change de PC, si je réinstalle
Windows, ou si je dois monter un nouvel environnement : ce repo permet de tout restaurer en
quelques commandes plutôt qu'en plusieurs heures.

---

## Architecture générale

```
Windows 11 (interface)
├── VSCode              → éditeur, connecté à WSL2
├── Docker Desktop       → moteur Docker (backend WSL2)
├── DBeaver              → client base de données universel
├── Insomnia             → client API
├── Windows Terminal      → terminal unifié
│
└── WSL2
    └── Ubuntu (environnement Linux réel)
        ├── zsh + oh-my-zsh
        ├── git
        ├── nvm + Node LTS
        ├── pnpm
        ├── Angular CLI
        └── Docker CLI → parle à Docker Desktop
            └── Conteneurs : mysql, mongodb, redis, phpmyadmin
```

**Règle d'or du setup** : tout ce qui touche au code (langages, git, gestionnaires de paquets,
outils CLI) vit dans WSL2/Ubuntu. Windows ne garde que les logiciels avec interface graphique.

---

## Contenu du repo

```
dotfiles/
├── README.md                          → ce fichier
├── install.sh                         → installation automatique (à lancer dans WSL2/Ubuntu)
├── vscode/
│   ├── settings.json                  → configuration complète VSCode
│   └── extensions.txt                 → liste de toutes les extensions à installer
├── zsh/
│   └── .zshrc                         → config shell, alias, plugins
├── git/
│   └── .gitconfig                     → config git globale (alias, comportements)
├── wsl/
│   └── .wslconfig                     → répartition RAM/CPU de WSL2
├── docker/
│   └── docker-compose.yml             → stack de bases de données de dev (mysql, mongo, redis, phpmyadmin)
└── scripts/
    ├── install-vscode-extensions.sh   → installe toutes les extensions d'un coup
    └── npm-globals.txt                → paquets npm à installer globalement
```

---

## Installation sur une nouvelle machine — étapes complètes

### 0. Prérequis Windows (à installer manuellement, pas de CLI universelle)

#### 0.1 — Installer WSL2 + Ubuntu (Windows neuf, jamais eu WSL avant)

Ouvre **PowerShell en administrateur** (clic droit sur le menu Démarrer → Terminal (Admin)) :

```powershell
wsl --install -d Ubuntu
```

Cette commande fait plusieurs choses automatiquement :
- Active les fonctionnalités Windows nécessaires (Plateforme de machine virtuelle, Sous-système Windows pour Linux)
- Télécharge et installe le noyau Linux de WSL2
- Télécharge et installe la distribution Ubuntu

**Redémarre Windows** quand demandé (obligatoire, sinon WSL2 ne fonctionne pas).

Après le redémarrage, Ubuntu se lance automatiquement dans une fenêtre de terminal et demande de créer un compte :
```
Enter new UNIX username: (choisis un nom, ex: jeremy)
New password: (mot de passe pour ce compte Linux, différent du mot de passe Windows)
Retype new password:
```

> Ce compte Linux est **local à Ubuntu**, aucun lien avec ton compte Microsoft/Windows.
> Retiens bien ce mot de passe — il est redemandé pour toute commande `sudo`.

**Vérifie que tout est bien en place :**
```powershell
wsl -l -v
```
Tu dois voir `Ubuntu` avec `VERSION 2` (pas 1).

**Mets à jour WSL pour avoir la dernière version du moteur :**
```powershell
wsl --update
```

#### 0.2 — Si WSL est déjà installé mais pas Ubuntu (autre distro présente)

```powershell
wsl --install -d Ubuntu
```

#### 0.3 — Vérifier que la virtualisation est activée (si l'installation échoue)

WSL2 nécessite la virtualisation activée au niveau du BIOS/UEFI. Si `wsl --install` échoue :
1. Redémarre et entre dans le BIOS (touche Suppr/F2/F10 selon la carte mère, souvent affiché au démarrage)
2. Cherche une option **Intel VT-x** ou **AMD-V** (parfois nommée "Virtualization Technology")
3. Active-la, sauvegarde, redémarre

#### 0.4 — Reste des logiciels (interfaces graphiques, à installer manuellement)

| Logiciel | Lien |
|----------|------|
| Docker Desktop | https://www.docker.com/products/docker-desktop/ |
| VSCode | https://code.visualstudio.com/ |
| Windows Terminal | Microsoft Store (souvent déjà présent sur Windows 11) |
| DBeaver Community | https://dbeaver.io/download/ |
| Insomnia | https://insomnia.rest/download |
| PowerShell 7 | `winget install Microsoft.PowerShell` |
| Police JetBrains Mono | https://www.jetbrains.com/mono/ (télécharger, extraire, installer tous les .ttf) |
| GitHub CLI (Windows) | `winget install GitHub.cli` (optionnel si déjà géré côté WSL2) |

**Pour Docker Desktop**, après installation :
1. Lance Docker Desktop
2. `Settings > General` → coche **"Use the WSL 2 based engine"**
3. `Settings > Resources > WSL Integration` → active le switch sur **Ubuntu**
4. Apply & Restart

### 1. Cloner ce repo dans Ubuntu (WSL2)

```bash
wsl
cd ~
git clone https://github.com/TON_USERNAME/dotfiles.git
cd dotfiles
```

### 2. Lancer l'installation automatique

```bash
chmod +x install.sh
./install.sh
```

Ce script installe automatiquement :
- zsh + oh-my-zsh + plugins (autosuggestions, syntax highlighting)
- NVM + Node LTS
- pnpm (via corepack)
- Outils CLI (ripgrep, fd, bat, jq, htop, tmux)
- Paquets npm globaux (Angular CLI, npm-check-updates)
- Configure les liens symboliques (.zshrc, .gitconfig)
- Copie le docker-compose.yml de base dans ~/dev/databases

### 3. Étapes manuelles restantes (impossibles à scripter depuis WSL2)

**Sur Windows :**

1. Copie `wsl/.wslconfig` vers `C:\Users\<TonNom>\.wslconfig`
   Adapte `memory=` et `processors=` selon la RAM de la nouvelle machine.

2. Dans VSCode : `Ctrl+Shift+P` → `Open User Settings JSON` → colle le contenu de `vscode/settings.json`

3. Installe toutes les extensions VSCode d'un coup :
   ```powershell
   bash scripts/install-vscode-extensions.sh
   ```
   (nécessite que la commande `code` soit dans le PATH Windows — activable depuis VSCode :
   `Ctrl+Shift+P` → `Shell Command: Install 'code' command in PATH`)

4. Édite `~/.gitconfig` (dans WSL2) avec ton vrai nom et email :
   ```bash
   nano ~/.gitconfig
   ```

5. Redémarre WSL2 pour appliquer le `.wslconfig` :
   ```powershell
   wsl --shutdown
   wsl
   ```

6. Vérifie que Docker Desktop utilise bien le backend WSL2 :
   `Settings > General > Use the WSL 2 based engine` ✓
   `Settings > Resources > WSL Integration` → active `Ubuntu` ✓

7. Authentifie GitHub CLI (permet de faire `git push` et `gh repo create` sans mot de passe) :
   ```bash
   gh auth login
   ```
   Choisir : `GitHub.com` → `HTTPS` → `Login with a web browser`.
   Un code à usage unique s'affiche, et `wslview` (installé par `install.sh`) ouvre automatiquement
   la page d'autorisation dans le navigateur Windows. Colle le code, valide, reviens au terminal,
   appuie sur Entrée. Vérifie avec `gh auth status`.

---

## Utilisation quotidienne

### Lancer les bases de données de dev
```bash
cd ~/dev/databases
docker compose up -d       # démarre mysql, mongodb, redis, phpmyadmin
docker compose down        # arrête tout (données conservées dans les volumes)
```

### Ouvrir un projet dans VSCode connecté à WSL2
```bash
cd ~/dev/mon-projet
code .
```

### Nouveau projet Laravel (via Docker, sans installation locale)
```bash
curl -s "https://laravel.build/mon-projet" | bash
cd mon-projet
./vendor/bin/sail up
```

### Nouveau projet Next.js / Vite
```bash
# Next.js
pnpm create next-app mon-app

# Vite
pnpm create vite mon-app
```

---

## Alias disponibles (définis dans .zshrc)

```
gs      → git status
ga      → git add
gc      → git commit -m
gp      → git push
gl      → git log --oneline --graph --decorate --all

dcu     → docker compose up -d
dcd     → docker compose down
dps     → docker ps
dclean  → nettoie les conteneurs/images Docker inutilisés

dev     → cd ~/dev
ll      → ls -lah
```

---

## Ce qui N'EST PAS dans ce repo (volontairement)

- **Secrets et clés API** — jamais commit, gérés via `.env` locaux ou un gestionnaire de secrets
- **Clés SSH** — générées localement à chaque machine (`ssh-keygen`), jamais partagées
- **Node_modules / vendor** — reconstruits via `pnpm install` / `composer install`
- **Données des bases de données** — vivent dans les volumes Docker, pas dans ce repo

---

## Dépannage — pièges déjà rencontrés

### `corepack enable` → `EACCES: permission denied` sur pnpm
**Cause** : Node installé via `apt` (système) au lieu de NVM. Node système écrit dans
`/usr/bin`, dossier protégé.
**Solution** : toujours installer Node via NVM (`nvm install --lts`), jamais via `apt install nodejs`.
Vérifier avec `which node` → doit pointer vers `~/.nvm/...`, jamais vers `/usr/bin/node`.

### `npm install -g pnpm` → `EEXIST: file already exists`
**Cause** : conflit entre une installation pnpm faite via npm et une autre tentée via corepack
sur la même version Node.
**Solution** : ne jamais mélanger les deux méthodes. Toujours utiliser corepack en premier :
```bash
rm -f ~/.nvm/versions/node/*/bin/pnpm   # nettoie les résidus
corepack disable
corepack enable
corepack prepare pnpm@latest --activate
```

### `pnpm: command not found` après un changement de version Node (NVM)
**Cause** : NVM isole les paquets globaux par version de Node. Changer de version active
(ex: passer d'une version non-LTS installée par erreur à la vraie LTS) fait perdre l'accès
à pnpm installé sur l'ancienne version.
**Solution** : rester sur une seule version LTS par défaut (`nvm alias default 'lts/*'`),
et si changement nécessaire, réinstaller pnpm via corepack sur la nouvelle version active.

### `nvm install --lts` installe une version non-LTS inattendue
**Cause** : `nvm install` sans le flag `--lts` installe la toute dernière version (parfois
en avance sur le cycle LTS officiel).
**Solution** : toujours vérifier après coup avec `node --version` et comparer à
`nvm list-remote --lts` pour confirmer que c'est bien une version marquée LTS.

### Un `node_modules` traîne directement dans `~` (home)
**Cause** : une commande npm/pnpm lancée par erreur depuis le dossier home au lieu d'un
dossier de projet.
**Solution** : `rm -rf ~/node_modules` — aucun projet légitime n'a son node_modules à cet
endroit, ils vivent toujours dans leur dossier de projet respectif.

### `.wslconfig` fait planter WSL au démarrage (`Touche inconnue`)
**Cause** : la clé `autoMemoryReclaim=dropcache` nécessite une version de WSL plus récente
que celle installée.
**Solution** : lancer `wsl --update` en PowerShell admin, ou simplement omettre cette clé
si la mise à jour ne suffit pas (voir `wsl/.wslconfig` dans ce repo — déjà retirée).

---

## Journal des changements majeurs

| Date | Changement |
|------|-----------|
| 2026-08 | Création initiale — nettoyage complet Omen 17, migration vers WSL2/Docker |
| 2026-08 | Stack JS moderne validée (pnpm via corepack, Vite, Next.js 16) + section dépannage |
