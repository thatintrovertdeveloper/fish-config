# Fish Shell Configuration

Personal Fish shell configuration with custom functions, completions, and plugins.

## 🚀 Features

- **Custom Git Functions**: WIP commits, branch cleanup/renaming, tag/log helpers, and staged-change testing
- **Fisher Plugins**: Seven plugins tracked in `fish_plugins`; install and sync with `fisher`
- **Interactive Tools**: Starship prompt and zoxide directory jumping, guarded by `status is-interactive`
- **Node Version Management**: Vendored `nvm.fish`; defaults live in `conf.d/nvm.fish`
- **Shell Environment**: Homebrew on macOS (Apple Silicon `/opt/homebrew`, Intel `/usr/local`) and Linux (`/home/linuxbrew/.linuxbrew`), pyenv, SDKMAN, Bun, Android SDK (macOS `~/Library/Android/sdk`, Linux `~/Android/Sdk`), Flutter, Volta, and mise via `fish_add_path`/guarded init
- **Completions**: Tab completions for `bun`, `fisher`, `nvm`, `sdk`, and `openspec` (generated: `openspec completion generate fish > completions/openspec.fish`)

## 📁 Structure

```
.
├── AGENTS.md             # Assistant guidelines: architecture, commands, conventions
├── README.md             # This file
├── config.fish           # Main startup file (interactive guard + env/PATH setup)
├── fish_plugins          # Fisher plugin list
├── .secrets.fish.example # Template for local secrets.fish
├── conf.d/               # Auto-sourced snippets: nvm defaults, sdk, z
├── functions/            # Autoloaded functions: git helpers, nvm, toggles, plugin helpers
├── completions/          # Tab completions: bun, fisher, nvm, sdk
├── themes/               # Fisher-managed Dracula theme
├── zsh_to_fish.py        # One-off zsh history importer (not part of startup)
└── .gitignore            # Ignores secrets, local state, and backups
```

Repo-owned code sits alongside Fisher/vendored files; `fisher update` can overwrite plugin-managed paths. See `AGENTS.md` before editing those files.

## 🛠 Installation

1. **Backup your current config** (if you have one):
   ```fish
   mv ~/.config/fish ~/.config/fish.backup
   ```

2. **Clone this repository**:
   ```fish
   git clone https://github.com/thatintrovertdeveloper/fish-config.git ~/.config/fish
   ```

3. **Install Fisher** (if not already installed):
   ```fish
   curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher install jorgebucaran/fisher
   ```

4. **Install plugins**:
   ```fish
   fisher update
   ```

5. **Create secrets file** (optional):
   ```fish
   touch ~/.config/fish/secrets.fish
   ```
   Add your API keys and sensitive environment variables to this file.

> This repository **is** the live Fish config: after cloning, edits take effect in new shells. Use `.secrets.fish.example` as the template for `secrets.fish`.

## 🔧 Custom Functions

### Git Workflow
- `gwip` — Create a work-in-progress commit
- `gunwip` — Undo the last WIP commit
- `gbage` — List local branches with commit dates and authors
- `gbda` — Delete local branches merged into HEAD, including squashed merges
- `grename old new` — Rename a branch locally and on `origin`
- `grt` — Go to the repository root
- `gtl [prefix]` — List tags matching a prefix
- `glp <pretty-format>` — Run `git log --pretty=<format>`
- `gtest <command>` — Run a command against staged changes only; stashes and restores the working tree

### Utilities
- `nvm <command>` — Node version management (vendored `nvm.fish`)
- `extract <archive>` — Extract archives including `.tar.gz`, `.tar.bz2`, `.zip`, `.gz`, and `.bz2`
- `peco_select_history`, `peco_kill` — Interactive history and process selection (plugin-provided)
- `toggle_display`, `toggle_sketchybar`, `toggle_aerospace_padding` — Machine-specific display/window toggles (macOS origin)

## 🔒 Security

- `secrets.fish` is gitignored and sourced by `config.fish` when present; use fish syntax (`set -gx KEY value`) and never print or commit its contents
- `fish_variables`, `__pycache__/`, `*.backup`, `.agents/`, and `.claude/` are local/gitignored
- Plugin-managed files can be overwritten by `fisher update`; change plugins upstream or re-apply local edits afterward

## 📦 Plugins

- [Fisher](https://github.com/jorgebucaran/fisher) — plugin manager (vendored at `functions/fisher.fish`)
- [dracula/fish](https://github.com/dracula/fish) — Dracula theme
- [sdkman-for-fish](https://github.com/reitzig/sdkman-for-fish) — SDKMAN integration (`@v2.1.0`)
- [z](https://github.com/jethrokuan/z) — directory jumper (`z`/`zo`)
- [fish-colored-man](https://github.com/decors/fish-colored-man) — colored man pages
- [plugin-peco](https://github.com/oh-my-fish/plugin-peco) — peco selection helpers
- [plugin-extract](https://github.com/oh-my-fish/plugin-extract) — archive extraction

`nvm.fish`, Starship, and zoxide are vendored or external tools, not Fisher plugins.

## ✅ Validation

There is no build or test suite. Validate changes with Fish syntax/format checks and by exercising the changed function:

```fish
fish -n ~/.config/fish/config.fish
fish --no-config --no-execute ~/.config/fish/functions/grename.fish
fish_indent --check ~/.config/fish/functions/grename.fish
source ~/.config/fish/config.fish
fish -c 'echo $EDITOR'
```

Use a throwaway git repo for mutating helpers such as `gwip`, `gbda`, and `gtest`. Avoid `fisher update` during verification; it uses the network and rewrites plugin files. See `AGENTS.md` for full conventions.

## 🤝 Contributing

Feel free to fork this repository and customize it for your own needs. Pull requests for improvements are welcome!

## 📄 License

This configuration is provided as-is for personal use. Feel free to adapt and modify as needed.
