# >>> Claude Code Router CLI >>>
# Added by Claude Code Router. Enables the ccr-app command in new shells.
set -l ccr_bin "$HOME/.claude-code-router/bin"
if not contains $ccr_bin $PATH
    set -gx PATH $ccr_bin $PATH
end
# <<< Claude Code Router CLI <<<
