#!/usr/bin/env zsh

# Use Bitwarden SSH agent for signing commits
export SSH_AUTH_SOCK="$HOME/.bitwarden-ssh-agent.sock"

# Discover unique Git root paths from open process working directories
ACTIVE_REPOS=$(lsof -u "$(whoami)" -a -d cwd -F n 2>/dev/null \
  | sed -n 's/^n//p' \
  | while read -r dir; do
      if git -C "$dir" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        git -C "$dir" rev-parse --show-toplevel 2>/dev/null
      fi
    done \
  | sort -u)

# Exit if no open Git repositories are found
if [[ -z "$ACTIVE_REPOS" ]]; then
  exit 0
fi

# Process each active Git repository found
while IFS= read -r REPO_DIR; do
  [[ -z "$REPO_DIR" ]] && continue
  cd "$REPO_DIR" || continue

  # Skip if mid-conflict/rebase
  if [[ -d ".git/rebase-merge" || -d ".git/rebase-apply" || -f ".git/MERGE_HEAD" ]]; then
    continue
  fi

  # Skip unless currently on a "wip/*" branch
  CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD 2>/dev/null)
  if [[ "$CURRENT_BRANCH" != wip/* ]]; then
    continue
  fi

  # Stage and commit working tree changes
  if [[ -n $(git status --porcelain) ]]; then
    git add -A
    git commit -m "Auto-WIP sync: $(date '+%Y-%m-%d %H:%M:%S')"
  fi

  # Pull with rebase, aborting if conflicts occur
  if ! git pull --rebase origin "$CURRENT_BRANCH" >/dev/null 2>&1; then
    git rebase --abort >/dev/null 2>&1
    continue
  fi

  # Push to GitHub
  git push -u origin "$CURRENT_BRANCH" >/dev/null 2>&1

done <<< "$ACTIVE_REPOS"
