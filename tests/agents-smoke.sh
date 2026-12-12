#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd -P)
export HOME="$(mktemp -d "${TMPDIR:-/tmp}/dotfiles-agents.XXXXXX")"
trap '/bin/rm -rf "$HOME"' EXIT
unset PI_CODING_AGENT_DIR
install_agents() {
  "$root/install.sh" --no-tui --yes --profile agents --no-packages "$@" >/dev/null
}
install_agents --dry-run
test ! -e "$HOME/.pi"
install_agents
install_agents
test -L "$HOME/.pi/agent/keybindings.json"
test ! -e "$HOME/.zshrc"
test ! -e "$HOME/.config/neovim"
test ! -e "$HOME/.pi/agent/npm/node_modules"
echo "Agents-only install and repeat run passed"
