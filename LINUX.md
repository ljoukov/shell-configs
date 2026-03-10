# Linux Shell Prompt Configuration

This repo currently captures the bash prompt used on machine `us1` and the reusable snippet for applying it to a new machine.

Current prompt shape:

```text
us1@ [03:34] ~ $
```

The prompt is git-aware, with reliable coloring and proper cursor/line wrapping.

## What Changed

- Fixed incorrect escaping around color codes so Bash counts prompt width correctly.
- Ensured the prompt updates every time (dynamic `$(...)` evaluation in `PS1`).
- Git status coloring logic:
  - Red: unstaged or untracked changes.
  - Yellow: staged-only changes.
  - Blue: clean but ahead of upstream (or no upstream set).
  - Magenta: clean but behind upstream.
  - Green: clean and in sync with upstream.
- Colored the entire “(branch*)” (including parentheses); star appears when dirty.
- zsh prompt code was removed; only Bash is configured.

## Why These Changes

- Bash requires wrapping non-printing sequences (ANSI color codes) in `\[ ... \]` so it can compute the prompt length for line wrapping and backspacing.
- The Git logic distinguishes between staged vs. unstaged changes and upstream sync state, which is a common and useful convention.
- Using `\$(...)` inside `PS1` defers command substitution until prompt render time (so Git state changes are reflected immediately).

## Recommended Install On A New Machine

Clone this repo and source the reusable prompt snippet from `~/.bashrc`:

```bash
[ -f "$HOME/shell-configs/bash/prompt.sh" ] && . "$HOME/shell-configs/bash/prompt.sh"
```

Then apply the change:

```bash
source ~/.bashrc
```

The reusable implementation lives in `bash/prompt.sh`. Machine-specific notes for the current source machine live in `machines/us1/bash-prompt.md`.

## Prompt Snippet

```bash
# Git prompt helpers for Bash
# Printable text: e.g., " (main*)"
git_prompt_text() {
  git rev-parse --is-inside-work-tree &>/dev/null || return
  local branch dirty_char=""
  branch=$(git symbolic-ref --short -q HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null || echo "HEAD")
  if ! git diff --quiet --ignore-submodules -- || \
     ! git diff --cached --quiet --ignore-submodules -- || \
     [ -n "$(git ls-files --others --exclude-standard 2>/dev/null)" ]; then
    dirty_char="*"
  fi
  printf " (%s%s)" "$branch" "$dirty_char"
}

# Color for state
git_prompt_color() {
  git rev-parse --is-inside-work-tree &>/dev/null || return
  local has_unstaged=0 has_staged=0
  if ! git diff --quiet --ignore-submodules --; then has_unstaged=1; fi
  if [ $has_unstaged -eq 0 ] && [ -n "$(git ls-files --others --exclude-standard 2>/dev/null)" ]; then has_unstaged=1; fi
  if ! git diff --cached --quiet --ignore-submodules --; then has_staged=1; fi
  if (( has_unstaged == 1 )); then
    printf '\033[0;31m' # Red: unstaged/untracked
    return
  fi
  if (( has_staged == 1 )); then
    printf '\033[0;33m' # Yellow: staged only
    return
  fi
  # Clean working tree: decide by upstream sync
  local upstream_missing=0 ahead=0 behind=0
  if git rev-parse --abbrev-ref --symbolic-full-name @{u} &>/dev/null; then
    local counts
    counts=$(git rev-list --left-right --count HEAD...@{u} 2>/dev/null) || counts=""
    if [[ $counts =~ ^([0-9]+)[[:space:]]+([0-9]+)$ ]]; then
      ahead=${BASH_REMATCH[1]}
      behind=${BASH_REMATCH[2]}
    fi
  else
    upstream_missing=1
  fi
  if (( behind > 0 )); then
    printf '\033[0;35m' # Magenta: behind remote
  elif (( ahead > 0 )) || (( upstream_missing == 1 )); then
    printf '\033[0;34m' # Blue: ahead or no upstream
  else
    printf '\033[0;32m' # Green: clean and in sync
  fi
}

git_prompt_reset() { printf '\033[0m'; }

# Base colors for the rest of the prompt (wrap non-printing sequences!)
GRAY="\[\033[0;90m\]"
PALE_BLUE="\[\033[38;5;117m\]"
CYAN="\[\033[0;36m\]"
RESET="\[\033[0m\]"

# Prompt: machine prefix, time, cwd, then git segment.
export PS1="${PALE_BLUE}us1@${RESET} ${GRAY}[\A]${RESET} ${CYAN}\w${RESET}\[\$(git_prompt_color)\]\$(git_prompt_text)\[\$(git_prompt_reset)\] \$ "
```

## Quick Validation

```bash
# 1) Clean repo -> green
git status -s

# 2) Add unstaged change -> red
echo x >> file; git status -s

# 3) Stage only -> yellow
git add file; git status -s

# 4) Commit but don’t push (ahead) -> blue
git commit -m test; git status -sb

# 5) Behind upstream (after someone else pushed) -> magenta
git fetch; git status -sb
```

## Notes

- We removed any zsh prompt changes and left `~/.zshrc` minimal, as requested.
- Performance: all checks are local (`git diff`, `git rev-list` with existing upstream). No network calls are triggered by the prompt.
- Extendable: we can add arrows like `↑n`/`↓m` next to the branch, or stash count, following the same structure.
