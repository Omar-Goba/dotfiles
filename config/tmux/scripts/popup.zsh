#!/usr/bin/env zsh
# Small standalone tools for display-popup. Run in the invoking pane's directory.
emulate -L zsh
export NVIM_APPNAME=neovim

function need() {
  command -v "$1" >/dev/null || { print -u2 "Missing $1. Press Esc to close."; exit 1; }
}

case $1 in
  keys)
    need fzf
    # Prefix notes include tmux's own descriptions. Use raw commands for
    # other tables, where list-keys -N can omit the space after the key.
    prefix=$(tmux show-options -gv prefix)
    {
      tmux list-keys -Na -T prefix | awk '{ print "prefix          " $0 }'
      tmux list-keys | awk '
        /^bind-key/ {
          sub(/^bind-key +(-r +)?-T +/, "")
          if ($1 == "prefix") next
          table = $1
          sub(/^[^ ]+ +/, "")
          printf "%-16s%s\n", table, $0
        }'
    } | fzf --reverse --no-multi --prompt='KEYS > ' --pointer='>' \
      --header="prefix = $prefix   root = direct   esc close" \
      --color='prompt:#28fe14,header:#65a472,hl:#44eaff,fg+:#acff91,bg+:#0c3017,pointer:#28fe14' \
      --preview='printf "%s\n" {}' --preview-window=down:4:wrap >/dev/null || [[ $? == 130 ]]
    ;;
  git)
    need lazygit
    source "${0:A:h:h:h:h}/shell/git.zsh" || exit 1
    if ! _find_git_root && root=$(_find_dot_repo_root); then
      export GIT_DIR="$root/._repo" GIT_WORK_TREE="$root"
    fi
    exec lazygit
    ;;
  system)
    need btop
    exec btop
    ;;
  notes)
    need nvim
    umask 077
    notes="${XDG_DATA_HOME:-$HOME/.local/share}/tmux"
    mkdir -p "$notes" || exit 1
    exec nvim -u NONE -i NONE '+colorscheme phosphor' '+set wrap linebreak' -- "$notes/scratch.md"
    ;;
  files)
    need fzf
    need nvim
    if command -v fd >/dev/null; then
      files=(fd -t f --hidden -E .git -E ._repo -0)
    elif command -v fdfind >/dev/null; then
      files=(fdfind -t f --hidden -E .git -E ._repo -0)
    else
      files=(find . -name .git -prune -o -name ._repo -prune -o -type f -print0)
    fi
    file=$("${files[@]}" | fzf --read0 --no-multi --reverse --prompt='FILE > ' \
      --color='prompt:#28fe14,hl:#44eaff,fg+:#acff91,bg+:#0c3017' \
      --preview='head -c 4096 < {} | LC_ALL=C tr -d "\000-\010\013-\037\177"' --preview-window=right:50%:wrap) || exit 0
    exec nvim -- "$file"
    ;;
  docker)
    if command -v lazydocker >/dev/null; then exec lazydocker; fi
    need docker
    need fzf
    containers=$(docker ps -a --format '{{.Names}}\t{{.Image}}\t{{.Status}}') || exit 1
    [[ -n $containers ]] || { print 'No containers. Press Esc to close.'; exit 1; }
    choice=$(fzf --reverse --prompt='DOCKER > ' --no-multi --expect=ctrl-e \
      --color='prompt:#28fe14,hl:#44eaff,fg+:#acff91,bg+:#0c3017' \
      --header='enter logs   ctrl-e shell' <<< "$containers") || exit 0
    container=${choice#*$'\n'}
    container=${container%%$'\t'*}
    if [[ $choice == ctrl-e$'\n'* ]]; then
      exec docker exec -it "$container" sh
    fi
    exec docker logs --tail 200 -f "$container"
    ;;
  *) print -u2 'Expected keys, git, system, notes, files or docker'; exit 1 ;;
esac
