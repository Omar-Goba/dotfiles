#!/usr/bin/env bash
# Exercise the editor profile offline with a miniature release and isolated home.
set -Eeuo pipefail
root=$(cd "$(dirname "$0")/.." && pwd -P)
tmp=$(mktemp -d "${TMPDIR:-/tmp}/nvim-install.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/home" DOTFILES_BACKUP_DIR="$tmp/backups"
export PATH="$tmp/tools:$HOME/.local/bin:$PATH"
mkdir -p "$tmp/tools" "$tmp/release/bin" "$HOME/.local/bin" "$tmp/repo/config/neovim"
cp "$root/install.sh" "$tmp/repo/"
cd "$tmp/repo"
for tool in btop fastfetch gh git tmux; do mkdir "config/$tool"; done
cp "$root/config/neovim/.nvim-version" config/neovim/
echo '{}' > config/neovim/lazy-lock.json
export version=$(<config/neovim/.nvim-version)
cat > "$tmp/release/bin/nvim" <<'STUB'
#!/usr/bin/env bash
if [[ $1 == --version ]]; then
  echo "NVIM v$version"
else
  echo "$NVIM_APPNAME $*" > "$HOME/setup"
fi
STUB
cat > "$tmp/tools/curl" <<'STUB'
#!/usr/bin/env bash
echo "$*" >> "$HOME/downloads"
cp "$HOME/archive" "${!#}"
STUB
chmod +x "$tmp/tools/curl" "$tmp/release/bin/nvim"
tar -czf "$HOME/archive" -C "$tmp" release
if command -v sha256sum >/dev/null; then
  digest=$(sha256sum "$HOME/archive")
else
  digest=$(shasum -a 256 "$HOME/archive")
fi
awk -v hash="${digest%% *}" '{print hash, $2}' "$root/config/neovim/nvim.sha256" > config/neovim/nvim.sha256
link="$HOME/.local/bin/nvim"
printf '#!/bin/sh\necho "NVIM v0.0.1"\n' > "$link"
chmod +x "$link"
install_editor() { ./install.sh --profile editor --no-tui --yes "$@" > "$tmp/log" 2>&1; }

install_editor --dry-run --setup-editor
grep -q 'Lazy! restore' "$tmp/log"
[[ ! -e $HOME/downloads && ! -e $HOME/.zshrc ]]
install_editor --no-packages
[[ ! -e $HOME/downloads && ! -L $link ]]
if ./install.sh --doctor > "$tmp/log" 2>&1; then exit 1; fi
grep -q "expected $version, found 0.0.1" "$tmp/log"

cp "$HOME/archive" "$tmp/good"
echo broken > "$HOME/archive"
if install_editor; then exit 1; fi
[[ ! -L $link && ! -d $HOME/.local/opt/nvim-$version ]]
mv "$tmp/good" "$HOME/archive"
install_editor --setup-editor
[[ $(readlink "$link") == "$HOME/.local/opt/nvim-$version/bin/nvim" ]]
grep -Fxq 'neovim --headless +Lazy! restore +qa' "$HOME/setup"
grep -q 'Managed Neovim:' "$tmp/log"
install_editor
[[ $(wc -l < "$HOME/downloads") -eq 2 ]]
backups=("$tmp"/backups/*)
backup=${backups[0]}
./install.sh --restore "$backup" --yes --no-tui > "$tmp/log"
[[ $("$link" --version) == 'NVIM v0.0.1' ]]
echo 'Neovim installer test passed'
