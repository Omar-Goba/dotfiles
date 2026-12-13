#!/usr/bin/env bash
# Exercise interactive ZLE and tmux with a file in place of the real clipboard.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd -P)
export ZDOTDIR="$(mktemp -d "${TMPDIR:-/tmp}/copy-last.XXXXXX")"
unset TMUX
server() { tmux -S "$ZDOTDIR/socket" "$@"; }
trap 'server kill-server 2>/dev/null || true; /bin/rm -rf "$ZDOTDIR"' EXIT
cat > "$ZDOTDIR/.zshrc" <<'ZSH'
setopt promptsubst
source ./shell/functions.zsh
source ./shell/prompt.zsh
export PATH="$ZDOTDIR:$PATH"
ZSH
printf '#!/bin/sh\ncat > "$ZDOTDIR/result"\n' > "$ZDOTDIR/pbcopy"
chmod +x "$ZDOTDIR/pbcopy"
server -f /dev/null new-session -d -x 56 -y 15 -c "$root" 'zsh -i'
wait_prompt() {
  for _ in {1..60}; do
    if server capture-pane -p | grep -q '^ -> *$'; then return; fi
    sleep .05
  done
  server capture-pane -p
  exit 1
}
expect_copy() {
  printf '%s' "$2" > "$ZDOTDIR/expected"
  server send-keys C-x "$1"
  for _ in {1..60}; do
    if cmp -s "$ZDOTDIR/expected" "$ZDOTDIR/result"; then return; fi
    sleep .05
  done
  server capture-pane -p
  exit 1
}
cmd='print stdout; print -u2 stderr; false'
wait_prompt
server send-keys "$cmd" Enter
wait_prompt
server send-keys draft
expect_copy C-y "$cmd"$'\nstdout\nstderr'
expect_copy C-o $'stdout\nstderr'
expect_copy c "$cmd"
server capture-pane -p | grep -q ' -> draft'
long=123456789012345678901234567890123456789012345678901234567890
server send-keys C-u "print $long" Enter
wait_prompt
expect_copy C-y "print $long"$'\n'"$long"
server send-keys 'print "first' Enter
sleep .15
server send-keys 'second"' Enter
wait_prompt
expect_copy C-y $'print "first\nsecond"\nfirst\nsecond'
echo 'Copy widgets passed.'
