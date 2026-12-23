#!/usr/bin/env zsh
# Exercise the actual prompt hooks against local refs without a remote.
set -e
source "${0:A:h:h}/shell/git.zsh"
source "${0:A:h:h}/shell/prompt.zsh"
tmp=$(mktemp -d)
trap 'command rm -rf -- "$tmp"' EXIT
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
cd "$tmp"
git init -q -b main
git config user.name Test
git config user.email test@example.invalid
git commit -qm base --allow-empty
git branch upstream
git branch -u upstream >/dev/null

function check_prompt() {
  _dotfiles_prompt_ready
  local actual=$(print -P -- "$_dotfiles_branch" | sed $'s/\033\\[[0-9;]*m//g')
  [[ $actual == "$1" ]] || { print -u2 "Expected '$1', got '$actual'"; exit 1; }
}

check_prompt ' {main}'
echo dirty >file
git add file
check_prompt ' {main}'
git commit -qm local
check_prompt ' {main ↑1}'
git checkout -q upstream
git commit -qm remote --allow-empty
git checkout -q main
check_prompt ' {main ↑1 ↓1}'
git checkout -q --detach
check_prompt " {$(git rev-parse --short HEAD)}"
git checkout -q main
mv .git ._repo
check_prompt ' {main ↑1 ↓1}'
print 'Prompt checks passed.'
