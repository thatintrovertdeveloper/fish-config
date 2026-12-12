function gbda -d "Delete all branches merged in current HEAD, including squashed"
  # *: current branch, +: current branch on worktree.
  # BSD xargs has no GNU -r/--no-run-if-empty; guard the empty case explicitly.
  set -l merged (git branch --merged | command grep -vE '^\*|^\+|^\s*(master|main|develop)\s*$')
  if test -n "$merged"
    printf '%s\n' $merged | command xargs -n 1 git branch -d
  end

  set -l default_branch (__git.default_branch)
  git for-each-ref refs/heads/ "--format=%(refname:short)" | \
    while read branch
      set -l merge_base (git merge-base $default_branch $branch)
      if string match -q -- '-*' (git cherry $default_branch (git commit-tree (git rev-parse $branch\^{tree}) -p $merge_base -m _))
        git branch -D $branch
      end
    end
end
