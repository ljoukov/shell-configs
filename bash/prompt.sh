# Bash prompt copied from machine us1.
# Source this file from ~/.bashrc on machines that should use the same prompt.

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

git_prompt_color() {
  git rev-parse --is-inside-work-tree &>/dev/null || return
  local has_unstaged=0 has_staged=0
  if ! git diff --quiet --ignore-submodules --; then has_unstaged=1; fi
  if [ "$has_unstaged" -eq 0 ] && [ -n "$(git ls-files --others --exclude-standard 2>/dev/null)" ]; then has_unstaged=1; fi
  if ! git diff --cached --quiet --ignore-submodules --; then has_staged=1; fi
  if (( has_unstaged == 1 )); then
    printf '\033[0;31m'
    return
  fi
  if (( has_staged == 1 )); then
    printf '\033[0;33m'
    return
  fi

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
    printf '\033[0;35m'
  elif (( ahead > 0 )) || (( upstream_missing == 1 )); then
    printf '\033[0;34m'
  else
    printf '\033[0;32m'
  fi
}

git_prompt_reset() {
  printf '\033[0m'
}

GRAY="\[\033[0;90m\]"
PALE_BLUE="\[\033[38;5;117m\]"
CYAN="\[\033[0;36m\]"
RESET="\[\033[0m\]"

export PS1="${PALE_BLUE}us1@${RESET} ${GRAY}[\A]${RESET} ${CYAN}\w${RESET}\[\$(git_prompt_color)\]\$(git_prompt_text)\[\$(git_prompt_reset)\] \$ "
