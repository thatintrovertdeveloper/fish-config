if status is-interactive
    # Prompt and navigation helpers only need to load in interactive shells
    if type -q starship
        starship init fish | source
    end
    if type -q zoxide
        zoxide init fish | source
    end
end

set fish_greeting ""

# Source sensitive API keys from separate file (not tracked in git)
if test -f "$__fish_config_dir/secrets.fish"
    source "$__fish_config_dir/secrets.fish"
end

# Theme
fish_config theme choose "Dracula Official"

set -gx EDITOR nvim

# Homebrew: Apple Silicon (/opt/homebrew), Intel (/usr/local), Linuxbrew; skip silently on machines without it
for brew_bin in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew
    if test -x $brew_bin
        $brew_bin shellenv fish | source
        break
    end
end

# Add Bun and Volta global bin directories to PATH (skipped if they don't exist)
fish_add_path "$HOME/.bun/bin" "$HOME/.volta/bin"

alias vim='nvim'
alias vi='nvim'
alias claude-squad='cs'
alias gpsup='git push --set-upstream origin main'
alias t='tmux'
alias ta='tmux attach'
alias tl='tmux list-sessions'
alias ts='tmux new-session'
alias tk='tmux kill-session'
switch (uname -s)
    case Linux
        # pbcopy/pbpaste are macOS-only commands; provide them via xclip on Linux
        if type -q xclip
            alias pbcopy='xclip -selection clipboard'
            alias pbpaste='xclip -selection clipboard -o'
        end
        alias convert-linux="~/Git/media-converter/convert_linux.sh"
        alias gearlever='flatpak run it.mijorus.gearlever'
    case Darwin
        # Native pbcopy/pbpaste need no alias on macOS
        alias convert-macos="~/Git/media-converter/convert_macos.sh"
end
# PYENV
set -gx PYENV_ROOT "$HOME/.pyenv"
fish_add_path "$PYENV_ROOT/bin"
if type -q pyenv
    pyenv init - fish | source
end

# SDKMan
# NOTE: sdkman-init.sh is a bash script and cannot be sourced by fish.
set --query SDKMAN_DIR || set -gx SDKMAN_DIR "$HOME/.sdkman"

# Android (macOS SDK default differs from Linux)
if test -d "$HOME/Library/Android/sdk"; or test (uname -s) = Darwin
    set -gx ANDROID_HOME "$HOME/Library/Android/sdk"
else
    set -gx ANDROID_HOME "$HOME/Android/Sdk"
end
fish_add_path "$ANDROID_HOME/emulator" "$ANDROID_HOME/platform-tools" "$ANDROID_HOME/tools" "$ANDROID_HOME/tools/bin"

# Flutter
set -gx FLUTTER_HOME "$HOME/flutter"
fish_add_path "$FLUTTER_HOME/bin" "$HOME/development/flutter/bin"

# Ionic Capacitor / Android Studio JBR (macOS .app bundle vs Linux /opt)
switch (uname -s)
    case Darwin
        set -gx CAPACITOR_ANDROID_STUDIO_PATH "/Applications/Android Studio.app/Contents/MacOS/studio"
        set -l studio_jbr "/Applications/Android Studio.app/Contents/jbr/Contents/Home"
    case Linux
        set -gx CAPACITOR_ANDROID_STUDIO_PATH /opt/android-studio/bin/studio
        set -l studio_jbr /opt/android-studio/jbr
end
if test -n "$studio_jbr"; and test -d "$studio_jbr"
    set -gx JAVA_HOME "$studio_jbr"
else if test -d "$SDKMAN_DIR/candidates/java/current"
    set -gx JAVA_HOME "$SDKMAN_DIR/candidates/java/current"
end

# OpenCode / Strix / user-local tools (fish_add_path skips dirs that don't exist)
fish_add_path "$HOME/.opencode/bin" "$HOME/.strix/bin" "$HOME/.local/bin"
if type -q mise
    mise activate fish | source
end
