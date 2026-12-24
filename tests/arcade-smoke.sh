#!/usr/bin/env bash
# Check the opt-in independently of network access and the developer's checkout.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd -P)"
tmp="$(mktemp -d "${TMPDIR:-/tmp}/dotfiles-arcade.XXXXXX")"
trap '/bin/rm -rf "$tmp"' EXIT
export HOME="$tmp/home" XDG_DATA_HOME="$tmp/data dir"
mkdir -p "$HOME" "$tmp/repo"
cp "$root/install.sh" "$tmp/repo/"
install_arcade() {
  "$tmp/repo/install.sh" --profile arcade --no-tui --yes "$@"
}
link="$XDG_DATA_HOME/tmux/phosphor-arcade"
install_arcade --dry-run | grep 'submodule update --init -- arcade' >/dev/null
[[ ! -e $link && ! -e $tmp/repo/arcade ]]
if install_arcade --doctor &>/dev/null; then exit 1; fi
mkdir -p "$tmp/repo/arcade/phosphor"
touch "$tmp/repo/arcade/phosphor/__main__.py"
install_arcade --dry-run >/dev/null
[[ ! -e $link ]]
install_arcade >/dev/null
install_arcade >/dev/null
install_arcade --doctor >/dev/null
[[ -L $link && $link -ef "$tmp/repo/arcade" ]]
[[ ! -e $HOME/.zshrc && ! -e $HOME/.config ]]
unlink "$link"
mkdir "$link"
if install_arcade &>/dev/null; then exit 1; fi
[[ -d $link && ! -L $link ]]
echo 'Arcade opt-in, repeat install and collision checks passed.'
