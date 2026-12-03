# Repository Guidelines

## Project Overview
- Personal Fish 4.x dotfiles repo cloned directly into `~/.config/fish`. This directory **is** the live config: editing a tracked file changes the user's real shell for new sessions. No deploy step, no rollback safety net.
- Multi-machine history: originated on macOS, now Linux. Prefer portable paths (`$HOME`, XDG fallbacks); existing machine-specific exceptions are guarded.
- Stack: Fish 4.x, Fisher, Starship, zoxide, vendored nvm.fish, SDKMAN via Fisher, Linux Homebrew, pyenv, Bun, Android SDK, Flutter, Volta. Starship's own config lives outside the repo at `~/.config/starship.toml`.

## Architecture & Data Flow
- Load order: `conf.d/*.fish` auto-sourced → `config.fish` → `functions/<name>.fish` autoloaded on first call → `completions/<cmd>.fish` loaded on demand. Event handlers (`--on-variable PWD`, Fisher uninstall events) run only on triggers.
- `config.fish:1-5` holds interactive-only init (`starship init fish | source`, `zoxide init fish | source`). Everything after it also runs in non-interactive shells: secrets, theme, `EDITOR`, Homebrew shellenv, PATH, aliases, pyenv/SDKMAN/Android/Flutter/Volta setup. Do not assume non-interactive startup is inert.
- Git helpers live in `functions/g*.fish` with shared logic in `functions/__git.*.fish`; default branch resolution comes from `functions/__git.default_branch.fish`. The abbreviations in `__git.init.fish` are currently never registered — do not assume they exist.
- nvm: `conf.d/nvm.fish` sets `XDG_DATA_HOME`, `nvm_data`, and `nvm_mirror` only when unset. Vendored `functions/nvm.fish`, `_nvm_*.fish`, and `completions/nvm.fish` read `.nvmrc`/`.node-version`, cache lists in `$nvm_data/.index`, and mutate PATH plus `nvm_current_version` on activation.
- SDKMAN: `conf.d/sdk.fish` resolves `SDKMAN_DIR`, bridges to bash through `functions/__sdkman-noexport-init.sh`, and optionally hooks `PWD`; `functions/sdk.fish` delegates to that shim. Never source the `.sh` file from fish.
- z: `conf.d/z.fish` defines the data dir, `z`/`zo` wrappers, and a `PWD` hook; zoxide is also initialized in `config.fish`. Duplicate z-style behavior is pre-existing.
- Fisher bookkeeping: `fish_plugins` lists desired plugins; gitignored `fish_variables` stores universal `_fisher_<plugin>_files` manifests naming owned paths.

## Key Directories
- `config.fish` — main startup file; interactive guard at top, unconditional setup below.
- `conf.d/` — auto-sourced snippets: `nvm.fish` (repo-owned defaults), `sdk.fish` and `z.fish` (Fisher-managed).
- `functions/` — one function per file, autoloaded by name. Repo-owned: `grename.fish`, `gwip.fish`, `gtest.fish`, `toggle_*.fish`, `__git.*.fish`. Plugin/vendored: `fisher.fish`, `sdk.fish`, `nvm.fish`, `_nvm_*.fish`, `__z*.fish`, `man.fish`, `peco_*.fish`, `extract.fish`.
- `completions/` — `complete -c` / `complete --command` definitions: `bun.fish` (repo-owned); `fisher.fish`, `nvm.fish`, `sdk.fish` (plugin/vendored).
- `themes/` — Fisher-managed `Dracula Official.theme`.
- `fish_plugins`, `.secrets.fish.example`, `README.md`, `AGENTS.md` — tracked config/docs. `secrets.fish`, `fish_variables`, `__pycache__/`, `*.backup`, `conf.d.backup`, `.agents/`, `.claude/` are gitignored or local.
- `zsh_to_fish.py` — untracked one-off Python importer; keep unless the user asks to remove it.

## Development Commands
- Syntax check: `fish -n ~/.config/fish/config.fish` or `fish -n ~/.config/fish/functions/grename.fish`.
- Isolated parse check: `fish --no-config --no-execute ~/.config/fish/config.fish` (does not load user config/plugins).
- Format check: `fish_indent --check path/to/file.fish` (no execution).
- Reload current shell: `source ~/.config/fish/config.fish`; fresh non-interactive shell: `fish -c 'echo $EDITOR'`.
- Plugin ops: `fisher install <owner>/<repo>` (updates `fish_plugins`), `fisher update`, `fisher list`, `fisher remove <plugin>`. Never hand-edit `fish_plugins`.
- Exercise a changed function in a clean shell: `fish --no-config -c 'source ~/.config/fish/functions/foo.fish; foo <args>'`. For git helpers that commit, stash, or delete branches (`gwip`, `gbda`, `gtest`), use a throwaway git repo.
- Importer: `python3 zsh_to_fish.py --dry-run` before `python3 zsh_to_fish.py`; the real run mutates the user's `fish_history`.

## Code Conventions & Common Patterns
- Fish 4.x syntax only. Never paste bash/zsh (`export X=...`, `eval "$(... shellenv)"`, `[[ ]]`, `autoload`, `compdef`). Translate to `set -gx X ...`, `tool init fish | source`, and `fish_add_path`; sourced `.sh` init scripts generally cannot work in fish.
- One function per `functions/<name>.fish`, declared `function <name> -d "<description>"` (or `--description`). Named args use `-a name`; private helpers use `__` prefix; vendored nvm helpers use `_nvm`.
- Guards/defaults: `set --query X || set --global X "$default"`. Interactive work goes inside `if status is-interactive`; PATH additions via `fish_add_path` (dedupes, skips missing dirs); tool init via `tool init fish | source`.
- Error handling/flow: early exit with `or return`, chaining with `and`, quoted variables (`test -n "$foo"`), and `command` to bypass aliases. Use `status current-function` in usage messages (not the removed `status -u`).
- Portable in-place edits: `sed -i.bak 's/.../' file` plus backup cleanup. `sed -i ''` is not portable and fails from Fish on this machine.
- Do not restyle vendored/plugin-owned files or mass-format pre-existing files. Format new code with `fish_indent`.
- README function descriptions are sometimes stale; verify behavior in `functions/<name>.fish` before relying on them.

## Important Files
- `config.fish:1-5` interactive init; `:9-12` secrets guard; `:19-22` Homebrew; `:25,42,53,57,61,68` PATH additions; `:48` note that `sdkman-init.sh` cannot be sourced by fish.
- `conf.d/nvm.fish:1-4` nvm defaults; `conf.d/sdk.fish` bash bridge; `conf.d/z.fish` z/PWD hook.
- `functions/__git.default_branch.fish` shared branch logic; `functions/grename.fish` two-arg rename with push logic; `functions/gwip.fish`, `gtest.fish`, `gbda.fish` mutating git helpers.
- `fish_plugins` (desired plugins) and `fish_variables` (installed state, gitignored). The README clone URL/plugin list is stale; trust `git config --get remote.origin.url` and `fish_plugins`.
- `.secrets.fish.example` is the tracked template; `secrets.fish` is local/gitignored — never print or edit its contents.
- `zsh_to_fish.py` (Python 3 stdlib) parses `~/.zsh_history`, appends deduplicated entries to `fish_history`, and supports `--dry-run`.

## Runtime/Tooling Preferences
- Required for clean interactive startup: Fish 4.x, Starship, zoxide; Fisher for plugin sync. Starship config is outside the repo (`~/.config/starship.toml`).
- Guarded/optional: Linux Homebrew (`test -f /home/linuxbrew/.linuxbrew/bin/brew`), pyenv, SDKMAN, Bun, Android SDK, Flutter, Volta, local bins via `fish_add_path`. Missing dirs are skipped.
- XDG: prefer `$XDG_DATA_HOME` with `$HOME/.local/share` fallback (`conf.d/nvm.fish`, `conf.d/z.fish`, `zsh_to_fish.py`).
- Multi-machine: prefer `$HOME`; do not introduce `/Users/...`. Existing absolute paths (`/opt/android-studio`, `/home/linuxbrew/...`) are deliberate/guarded — do not "portabilize" without a request.
- macOS-origin helpers (`toggle_display`, `toggle_sketchybar`, `toggle_aerospace_padding`) call macOS tools and edit `~/.aerospace.toml`; treat them as machine-specific.

## Testing & QA
- No build/test system: no manifest, test directories, CI, or test framework. "Testing" here means `fish -n` plus launching fish and exercising the changed function.
- `functions/gtest.fish` runs a command against staged changes; it is not a repo test runner.
- Validation order: parse (`fish --no-config --no-execute` or `fish -n`) → format check (`fish_indent --check`) → narrow non-mutating behavioral checks. Keep checks away from the live shell and history.
- Pre-existing `fish_indent --check` noise in vendored files (`conf.d/sdk.fish`, `completions/bun.fish`, `__sdkman-noexport-init.sh`, `*.backup`) — do not mass-fix.
- Live-config risk: syntax-check before writing, keep new init inside existing guards, and avoid `fisher update` during verification (network access plus it can overwrite plugin-managed files, including locally modified `extract.fish`/`peco_select_history.fish`).
- Never print, stage, or delete gitignored local state: `secrets.fish`, `fish_variables`, `__pycache__`, `.agents/`, `.claude/`.
