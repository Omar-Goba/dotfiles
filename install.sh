#!/usr/bin/env bash
# Bootstrap this repository on macOS and Debian-family Linux distributions.
set -Eeuo pipefail

readonly SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
readonly MARKER_START='# >>> dotfiles bootstrap >>>'
readonly MARKER_END='# <<< dotfiles bootstrap <<<'

DRY_RUN=0
ASSUME_YES=0
NO_PACKAGES=0
NO_TUI=0
DOCTOR=0
SETUP_EDITOR=0
RESTORE_DIR=''
PROFILE_CSV=''
OS=''
PACKAGE_MANAGER=''
BACKUP_ROOT="${DOTFILES_BACKUP_DIR:-$HOME/.dotfiles-backups}"
BACKUP_DIR=''
declare -a PROFILES=()
declare -a PACKAGES=()
declare -a CASKS=()

usage() {
  cat <<'EOF'
Usage: ./install.sh [options]

Install this dotfiles repository into the current user's home directory.

Options:
  --profile NAME[,NAME]  Select core, editor, terminal, writing, agents, arcade, or all
  --dry-run              Show packages, links, and backups without changing anything
  --no-packages          Link configuration only
  --no-tui               Use defaults/flags without the interactive chooser
  --yes                  Do not ask for confirmation
  --doctor               Report configuration and dependency health
  --setup-editor         Restore locked Neovim plugins after installation
  --restore DIRECTORY    Restore a backup created by this installer
  -h, --help             Show this help
EOF
}

say() { printf '%s\n' "$*"; }
info() { printf '\033[38;5;141m›\033[0m %s\n' "$*"; }
ok() { printf '\033[38;5;78m✓\033[0m %s\n' "$*"; }
warn() { printf '\033[38;5;214m!\033[0m %s\n' "$*" >&2; }
die() { printf '\033[38;5;203m✗ %s\033[0m\n' "$*" >&2; exit 1; }

run() {
  if (( DRY_RUN )); then
    printf '  [dry-run]'; printf ' %q' "$@"; printf '\n'
  else
    "$@"
  fi
}

detect_platform() {
  case "$(uname -s)" in
    Darwin) OS='macos'; PACKAGE_MANAGER='brew' ;;
    Linux)
      [[ -r /etc/debian_version ]] || die 'Only Debian-family Linux distributions are supported.'
      OS='debian'; PACKAGE_MANAGER='apt'
      ;;
    *) die "Unsupported operating system: $(uname -s)" ;;
  esac
}

has_profile() {
  local wanted=$1 profile
  for profile in "${PROFILES[@]:-}"; do [[ $profile == "$wanted" ]] && return 0; done
  return 1
}

add_profile() {
  local profile=$1
  case "$profile" in
    all) PROFILES=(core editor terminal writing agents arcade) ;;
    core|editor|terminal|writing|agents|arcade)
      has_profile "$profile" || PROFILES+=("$profile")
      ;;
    *) die "Unknown profile: $profile" ;;
  esac
}

parse_profiles() {
  local profile
  [[ -n $PROFILE_CSV ]] || return 0
  local old_ifs=$IFS
  IFS=',' read -r -a requested <<< "$PROFILE_CSV"
  IFS=$old_ifs
  for profile in "${requested[@]}"; do add_profile "$profile"; done
}

render_header() {
  printf '\n\033[1;38;5;141m'
  cat <<'EOF'
       _       _    __ _ _
    __| | ___ | |_ / _(_) | ___  ___
   / _` |/ _ \| __| |_| | |/ _ \/ __|
  | (_| | (_) | |_|  _| | |  __/\__ \
   \__,_|\___/ \__|_| |_|_|\___||___/
EOF
  printf '\033[0m  %s · %s\n\n' "$OS" "${PACKAGE_MANAGER}"
}

choose_profiles() {
  (( NO_TUI )) && return 0
  [[ -n $PROFILE_CSV ]] && return 0
  if command -v gum >/dev/null 2>&1 && [[ -t 0 ]]; then
    mapfile -t PROFILES < <(printf '%s\n' core editor terminal writing agents arcade | gum choose --no-limit --header 'Select profiles (space toggles, enter confirms)')
  elif [[ -t 0 ]]; then
    PROFILES=(core editor terminal)
    local choice profile
    while true; do
      printf '\n\033[1;38;5;141m  Configure your setup\033[0m\n'
      for profile in core editor terminal writing agents arcade; do
        if has_profile "$profile"; then
          printf '  \033[38;5;78m[x]\033[0m %-8s' "$profile"
        else
          printf '  \033[38;5;245m[ ]\033[0m %-8s' "$profile"
        fi
        case "$profile" in
          core) say ' shell, Git, fuzzy search, navigation' ;;
          editor) say ' Neovim' ;;
          terminal) say ' tmux and terminal tools' ;;
          writing) say ' Pandoc and XeLaTeX' ;;
          arcade) say ' optional Phosphor Arcade for tmux' ;;
          agents) say ' Pi extensions and settings' ;;
        esac
      done
      read -r -p 'Toggle [c/e/t/w/p/g], [a]ll, or [enter] to continue: ' choice
      case "$choice" in
        '') break ;;
        a|A) PROFILES=(core editor terminal writing agents arcade) ;;
        c|C) profile=core ;;
        e|E) profile=editor ;;
        t|T) profile=terminal ;;
        w|W) profile=writing ;;
        p|P) profile=agents ;;
        g|G) profile=arcade ;;
        *) warn 'Choose c, e, t, w, p, g, a, or Enter.'; continue ;;
      esac
      [[ $choice == a || $choice == A ]] && continue
      if has_profile "$profile"; then
        local -a kept=()
        local selected
        for selected in "${PROFILES[@]}"; do [[ $selected != "$profile" ]] && kept+=("$selected"); done
        PROFILES=("${kept[@]}")
      else
        PROFILES+=("$profile")
      fi
    done
  else
    PROFILES=(core editor terminal)
  fi
  ((${#PROFILES[@]})) || die 'Choose at least one profile.'
}

collect_packages() {
  PACKAGES=()
  CASKS=()
  if [[ $OS == macos ]]; then
    if has_profile core; then PACKAGES+=(git zsh fzf fd ripgrep zoxide eza); fi
    if has_profile terminal; then PACKAGES+=(tmux gh btop fastfetch uv); fi
    if has_profile writing; then PACKAGES+=(pandoc); CASKS+=(mactex-no-gui); fi
  else
    if has_profile core; then PACKAGES+=(git zsh curl ca-certificates fzf fd-find ripgrep); fi
    if has_profile editor && ! has_profile core && ! command -v curl >/dev/null; then
      PACKAGES+=(curl ca-certificates)
    fi
    if has_profile terminal; then PACKAGES+=(tmux btop); fi
    if has_profile writing; then PACKAGES+=(pandoc texlive-xetex); fi
  fi
}

ensure_brew() {
  command -v brew >/dev/null 2>&1 && return
  if (( DRY_RUN )); then
    info 'Would install Homebrew from https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh'
    return
  fi
  command -v curl >/dev/null 2>&1 || die 'curl is required to bootstrap Homebrew.'
  info 'Installing Homebrew from its official installer'
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [[ -x /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
  else
    die 'Homebrew installed but was not found in a supported prefix. Open a new shell and rerun the installer.'
  fi
}

read_nvim_pin() {
  local pin="$SCRIPT_DIR/config/neovim/.nvim-version"
  [[ -r $pin ]] || die "Missing Neovim pin: $pin"
  NVIM_VERSION=$(<"$pin")
  [[ $NVIM_VERSION =~ ^[0-9]+[.][0-9]+[.][0-9]+$ ]] || die "Invalid Neovim version in $pin"
  NVIM_DIR="$HOME/.local/opt/nvim-$NVIM_VERSION"
}

nvim_version() {
  "$1" --version | awk 'NR == 1 && $1 == "NVIM" { sub(/^v/, "", $2); print $2 }'
}

download_nvim() (
  local platform=linux arch archive expected stage
  [[ $OS == macos ]] && platform=macos
  case "$(uname -m)" in
    x86_64|amd64) arch=x86_64 ;;
    arm64|aarch64) arch=arm64 ;;
    *) die "Unsupported Neovim architecture: $(uname -m)" ;;
  esac
  archive="nvim-$platform-$arch.tar.gz"
  expected=$(awk -v name="$archive" '$2 == name {print $1}' "$SCRIPT_DIR/config/neovim/nvim.sha256")
  [[ $expected =~ ^[0-9a-f]{64}$ ]] || die "Missing or invalid checksum for $archive"
  command -v curl >/dev/null || die 'Install curl and CA certificates to download Neovim.'
  mkdir -p "$HOME/.local/opt"
  stage=$(mktemp -d "$HOME/.local/opt/.nvim.XXXXXX")
  trap 'rm -rf "$stage"' EXIT
  cd "$stage"
  curl -fsSL --retry 3 "https://github.com/neovim/neovim/releases/download/v$NVIM_VERSION/$archive" -o "$archive"
  if command -v sha256sum >/dev/null; then
    echo "$expected  $archive" | sha256sum -c -
  else
    echo "$expected  $archive" | shasum -a 256 -c -
  fi
  mkdir release
  tar -xzf "$archive" -C release --strip-components=1
  [[ $(nvim_version ./release/bin/nvim) == "$NVIM_VERSION" ]] || die "Expected Neovim $NVIM_VERSION"
  mv release "$NVIM_DIR"
)

install_nvim() {
  local binary="$NVIM_DIR/bin/nvim" link="$HOME/.local/bin/nvim"
  if [[ -e $NVIM_DIR || -L $NVIM_DIR ]]; then
    [[ -x $binary && $(nvim_version "$binary") == "$NVIM_VERSION" ]] ||
      die "Unexpected contents in $NVIM_DIR. Move it aside and retry."
    ok "Neovim $NVIM_VERSION already installed"
  elif (( DRY_RUN )); then
    say "  [dry-run] Download and verify Neovim $NVIM_VERSION in $NVIM_DIR"
  else
    download_nvim
  fi
  link_target "$binary" "$link"
  export PATH="$HOME/.local/bin:$PATH"
}

install_packages() {
  (( NO_PACKAGES )) && return
  [[ -n ${PACKAGES[*]:-} ]] || return 0
  if [[ $PACKAGE_MANAGER == brew ]]; then
    ensure_brew
    info "Installing ${#PACKAGES[@]} Homebrew formula(s)"
    run brew install "${PACKAGES[@]}"
    if [[ -n ${CASKS[*]:-} ]]; then
      info "Installing ${#CASKS[@]} Homebrew cask(s)"
      run brew install --cask "${CASKS[@]}"
    fi
  else
    command -v apt-get >/dev/null 2>&1 || die 'apt-get is required on this system.'
    info "Installing ${#PACKAGES[@]} apt package(s)"
    run sudo apt-get update
    run sudo apt-get install -y "${PACKAGES[@]}"
  fi
}

relative_home_path() {
  local path=$1
  printf '%s' "${path#"$HOME"/}"
}

backup_target() {
  local target=$1 relative
  [[ -e $target || -L $target ]] || return 0
  relative=$(relative_home_path "$target")
  if [[ -z $BACKUP_DIR ]]; then
    BACKUP_DIR="$BACKUP_ROOT/$(date +%Y%m%dT%H%M%S)"
    local suffix=1
    while [[ -e $BACKUP_DIR ]]; do
      BACKUP_DIR="$BACKUP_ROOT/$(date +%Y%m%dT%H%M%S)-$suffix"
      ((suffix++))
    done
  fi
  info "Backing up $target"
  run mkdir -p "$BACKUP_DIR/$(dirname "$relative")"
  run mv "$target" "$BACKUP_DIR/$relative"
}

link_target() {
  local source=$1 target=$2
  [[ -e $source || -L $source || ( $DRY_RUN == 1 && $target == "$HOME/.local/bin/nvim" ) ]] || die "Repository source is missing: $source"
  if [[ -L $target && $(readlink "$target") == "$source" ]]; then
    ok "Linked: $target"
    return
  fi
  backup_target "$target"
  info "Linking $target → $source"
  run mkdir -p "$(dirname "$target")"
  run ln -s "$source" "$target"
}

write_zshrc() {
  local zshrc="$HOME/.zshrc" temporary
  local block
  block=$(cat <<EOF
$MARKER_START
export DOTFILES_DIR="$SCRIPT_DIR"
source "\$DOTFILES_DIR/shell/core.zsh"
source "\$DOTFILES_DIR/shell/git.zsh"
source "\$DOTFILES_DIR/shell/functions.zsh"
source "\$DOTFILES_DIR/shell/hoists.zsh"
source "\$DOTFILES_DIR/shell/completions.zsh"
source "\$DOTFILES_DIR/shell/aliases.zsh"
source "\$DOTFILES_DIR/shell/prompt.zsh"
[[ -r "\$DOTFILES_DIR/shell/local.zsh" ]] && source "\$DOTFILES_DIR/shell/local.zsh"
[[ -r "\$DOTFILES_DIR/shell/secrets.env" ]] && source "\$DOTFILES_DIR/shell/secrets.env"
$MARKER_END
EOF
)
  if [[ -f $zshrc ]] && grep -Fqx "$MARKER_START" "$zshrc"; then
    temporary=$(mktemp)
    awk -v start="$MARKER_START" -v end="$MARKER_END" '
      $0 == start { skip=1; next }
      $0 == end { skip=0; next }
      !skip { print }
    ' "$zshrc" > "$temporary"
    if (( DRY_RUN )); then
      info "Updating managed block in $zshrc"
      rm -f "$temporary"
    else
      printf '\n%s\n' "$block" >> "$temporary"
      mv "$temporary" "$zshrc"
    fi
  else
    info "Adding managed shell block to $zshrc"
    if (( ! DRY_RUN )); then printf '\n%s\n' "$block" >> "$zshrc"; fi
  fi
}

activate_configs() {
  link_target "$SCRIPT_DIR/config/btop" "$HOME/.config/btop"
  link_target "$SCRIPT_DIR/config/fastfetch" "$HOME/.config/fastfetch"
  link_target "$SCRIPT_DIR/config/gh" "$HOME/.config/gh"
  link_target "$SCRIPT_DIR/config/git" "$HOME/.config/git"
  link_target "$SCRIPT_DIR/config/neovim" "$HOME/.config/neovim"
  link_target "$SCRIPT_DIR/config/tmux" "$HOME/.config/tmux"
  write_zshrc
}

show_link_plan() {
  local target
  local -a targets=(
    "$HOME/.config/btop"
    "$HOME/.config/fastfetch"
    "$HOME/.config/gh"
    "$HOME/.config/git"
    "$HOME/.config/neovim"
    "$HOME/.config/tmux"
  )
  for target in "${targets[@]}"; do
    if [[ -L $target && $(readlink "$target") == "$SCRIPT_DIR/config/${target##*/}" ]]; then
      say "  keep link: $target"
    elif [[ -e $target || -L $target ]]; then
      say "  backup then link: $target"
    else
      say "  link: $target"
    fi
  done
  if [[ -f $HOME/.zshrc ]] && grep -Fqx "$MARKER_START" "$HOME/.zshrc"; then
    say '  update managed block: ~/.zshrc'
  else
    say '  append managed block: ~/.zshrc'
  fi
}

show_package_plan() {
  (( NO_PACKAGES )) && { say 'Packages: skipped'; return; }
  if has_profile editor; then
    read_nvim_pin
    say "Neovim $NVIM_VERSION: ~/.local/bin/nvim → $NVIM_DIR/bin/nvim"
    local link="$HOME/.local/bin/nvim"
    if [[ -e $link || -L $link ]] && [[ $(readlink "$link" || true) != "$NVIM_DIR/bin/nvim" ]]; then
      say "  backup then replace: $link"
    fi
  fi
  [[ -n ${PACKAGES[*]:-} ]] || return 0
  if [[ $OS == macos ]] && ! command -v brew >/dev/null 2>&1; then
    say 'Package manager: bootstrap Homebrew from its official installer'
  else
    say "Package manager: $PACKAGE_MANAGER"
  fi
  say "Formulae/packages: ${PACKAGES[*]}"
  if [[ -n ${CASKS[*]:-} ]]; then say "Casks: ${CASKS[*]}"; fi
}

doctor() {
  local failed=0 command
  say 'dotfiles doctor'
  for command in zsh git fzf rg; do
    if command -v "$command" >/dev/null 2>&1; then ok "$command: $(command -v "$command")"; else warn "$command is missing"; failed=1; fi
  done
  read_nvim_pin
  local active version
  active=$(command -v nvim || true)
  version=$(nvim_version nvim 2>/dev/null || true)
  if [[ $version == "$NVIM_VERSION" ]]; then
    ok "Neovim $version (pinned)"
  else
    warn "Neovim: expected $NVIM_VERSION, found ${version:-missing or unusable}"
    failed=1
  fi
  if [[ -n $active && $active -ef "$NVIM_DIR/bin/nvim" ]]; then
    ok "Managed Neovim: $active"
  else
    warn "Expected $NVIM_DIR/bin/nvim, resolved ${active:-nothing}. Run ./install.sh --profile editor and check PATH."
    failed=1
  fi
  if [[ -s $SCRIPT_DIR/config/neovim/lazy-lock.json ]]; then
    ok 'Neovim plugin lockfile present'
  else
    warn 'Missing Neovim plugin lockfile'; failed=1
  fi
  if [[ $OS == debian ]] && ! command -v fd >/dev/null 2>&1 && ! command -v fdfind >/dev/null 2>&1; then
    warn 'fd/fdfind is missing'; failed=1
  fi
  for config in btop fastfetch gh git neovim tmux; do
    if [[ -L "$HOME/.config/$config" && $(readlink "$HOME/.config/$config") == "$SCRIPT_DIR/config/$config" ]]; then
      ok "config/$config linked"
    else
      warn "config/$config is not linked to this repository"; failed=1
    fi
  done
  [[ -f $HOME/.zshrc ]] && grep -Fqx "$MARKER_START" "$HOME/.zshrc" && ok '.zshrc managed block present' || { warn '.zshrc managed block missing'; failed=1; }
  return "$failed"
}

setup_editor() {
  (( SETUP_EDITOR )) || return 0
  read_nvim_pin
  [[ -s $SCRIPT_DIR/config/neovim/lazy-lock.json ]] || die 'Missing Neovim plugin lockfile.'
  info 'Restoring locked Neovim plugins'
  if (( DRY_RUN )); then
    say '  [dry-run] nvim --headless "+Lazy! restore" +qa'
  else
    [[ $(nvim_version nvim) == "$NVIM_VERSION" ]] || die "Neovim $NVIM_VERSION is required for --setup-editor."
    NVIM_APPNAME=neovim nvim --headless '+Lazy! restore' +qa
  fi
}

restore() {
  local source=$1 relative target
  local -a managed_paths=(.local/bin/nvim .zshrc .config/btop .config/fastfetch .config/gh .config/git .config/neovim .config/tmux)
  [[ -d $source ]] || die "Backup directory does not exist: $source"
  info "Restoring backup from $source"
  for relative in "${managed_paths[@]}"; do
    local item="$source/$relative"
    [[ -e $item || -L $item ]] || continue
    target="$HOME/$relative"
    [[ -e $target || -L $target ]] && backup_target "$target"
    info "Restoring $target"
    run mkdir -p "$(dirname "$target")"
    run mv "$item" "$target"
  done
}

show_restore_plan() {
  local source=$1 relative
  local -a managed_paths=(.local/bin/nvim .zshrc .config/btop .config/fastfetch .config/gh .config/git .config/neovim .config/tmux)
  [[ -d $source ]] || die "Backup directory does not exist: $source"
  say "Restore from: $source"
  for relative in "${managed_paths[@]}"; do
    [[ -e $source/$relative || -L $source/$relative ]] && say "  restore: ~/$relative"
  done
  return 0
}

confirm() {
  (( ASSUME_YES || DRY_RUN )) && return
  if command -v gum >/dev/null 2>&1 && [[ -t 0 ]]; then
    gum confirm 'Apply this plan?' || exit 0
  elif [[ -t 0 ]]; then
    read -r -p 'Apply this plan? [y/N] ' answer
    [[ $answer =~ ^[Yy]([Ee][Ss])?$ ]] || exit 0
  else
    die 'Non-interactive execution requires --yes.'
  fi
}

parse_args() {
  while (($#)); do
    case "$1" in
      --profile) PROFILE_CSV=${2:?--profile needs a value}; shift 2 ;;
      --dry-run) DRY_RUN=1; shift ;;
      --no-packages) NO_PACKAGES=1; shift ;;
      --no-tui) NO_TUI=1; shift ;;
      --yes) ASSUME_YES=1; shift ;;
      --doctor) DOCTOR=1; shift ;;
      --setup-editor) SETUP_EDITOR=1; shift ;;
      --restore) RESTORE_DIR=${2:?--restore needs a directory}; shift 2 ;;
      -h|--help) usage; exit 0 ;;
      *) die "Unknown option: $1" ;;
    esac
  done
}

setup_agents() {
  local installer="$SCRIPT_DIR/agents/install.sh"
  set --
  if [[ ! -x $installer ]]; then
    if (( DOCTOR )); then die 'Agents submodule is not initialized.'; fi
    run git -C "$SCRIPT_DIR" submodule update --init -- agents
    if (( DRY_RUN )); then return; fi
  fi
  if (( DOCTOR )); then "$installer" --doctor; return; fi
  if (( NO_PACKAGES )); then set -- "$@" --no-packages; fi
  if (( DRY_RUN )); then set -- "$@" --dry-run; fi
  "$installer" "$@"
}

setup_arcade() {
  local source="$SCRIPT_DIR/arcade"
  local link="${XDG_DATA_HOME:-$HOME/.local/share}/tmux/phosphor-arcade"
  if [[ ! -f $source/phosphor/__main__.py ]]; then
    [[ ! -e $source/.git ]] || die 'Existing arcade checkout is incomplete. Check its working tree.'
    (( ! DOCTOR )) || die 'Arcade submodule is not initialized.'
    run git -C "$SCRIPT_DIR" submodule update --init -- arcade
  fi
  if (( ! DRY_RUN )); then
    [[ -f $source/phosphor/__main__.py ]] || die 'Arcade checkout is incomplete.'
    python3 -IB -c 'import curses, sys; sys.exit(sys.version_info < (3, 8))' ||
      die 'Phosphor Arcade needs Python 3.8+ with curses.'
  fi
  if [[ -L $link && $(readlink "$link") == "$source" ]]; then
    ok 'Phosphor Arcade enabled'
    return
  fi
  (( ! DOCTOR )) || die 'Arcade is not enabled for this checkout.'
  [[ ! -e $link && ! -L $link ]] || die "Refusing to replace $link"
  run mkdir -p "${link%/*}"
  run ln -s "$source" "$link"
}

main() {
  parse_args "$@"
  detect_platform
  parse_profiles
  local addons_only=1 profile
  if (( ! DOCTOR )) && [[ -z $RESTORE_DIR ]]; then
    render_header
    choose_profiles
  fi
  for profile in "${PROFILES[@]:-}"; do
    [[ $profile == agents || $profile == arcade ]] || addons_only=0
  done
  if (( DOCTOR )); then
    if has_profile agents; then setup_agents; fi
    if has_profile arcade; then setup_arcade; fi
    if (( addons_only )); then return 0; fi
    doctor
    return
  fi
  if [[ -n $RESTORE_DIR ]]; then show_restore_plan "$RESTORE_DIR"; confirm; restore "$RESTORE_DIR"; return; fi
  collect_packages
  say "Profiles: ${PROFILES[*]}"
  if (( ! addons_only )); then show_package_plan; fi
  say 'Configuration plan:'
  if (( ! addons_only )); then show_link_plan; fi
  if has_profile agents; then
    say '  initialize agents if missing and link Pi files under ~/.pi/agent'
    if (( ! NO_PACKAGES )); then say '  install missing Pi and restore agent dependencies with npm'; fi
  fi
  if has_profile arcade; then
    say '  initialize arcade if missing and enable Alt-Space A (requires Python 3.8+ with curses)'
  fi
  (( DRY_RUN )) && say 'Mode: dry run'
  confirm
  if (( ! addons_only )); then install_packages; fi
  if (( ! NO_PACKAGES )) && has_profile editor; then install_nvim; fi
  if has_profile agents; then setup_agents; fi
  if has_profile arcade; then setup_arcade; fi
  if (( addons_only )); then return 0; fi
  activate_configs
  setup_editor
  if (( ! DRY_RUN )); then
    say
    ok 'Installed. Start a new shell with: exec zsh'
    [[ -n $BACKUP_DIR ]] && info "Backups: $BACKUP_DIR"
    doctor || true
  fi
}

main "$@"
