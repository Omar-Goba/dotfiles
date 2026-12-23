#!/usr/bin/env zsh
# Shared by mux [query] and the tmux workspace popup.
emulate -L zsh
for tool in tmux fzf; do
  command -v "$tool" >/dev/null || { print -u2 "Missing $tool"; exit 1; }
done
source "${0:A:h:h:h:h}/shell/git.zsh" || exit 1

typeset -A sessions counts names
typeset -a rows dirs
# Keep the machine-readable fields out of the searchable display.
while IFS=$'\t' read -r id name dir; do
  [[ -n $id ]] || continue
  names[$name]=1
  sessions[${dir:A}]=$id
  counts[$id]=$(( ${counts[$id]:-0} + 1 ))
done < <(tmux list-panes -a -F $'#{session_id}\t#{session_name}\t#{session_path}' 2>/dev/null)

current=$(tmux display-message -p '#{session_id}' 2>/dev/null)
while IFS=$'\t' read -r id name dir; do
  [[ -n $id ]] || continue
  mark='+'
  [[ -n $TMUX && $id == $current ]] && mark='*'
  branch=$(builtin cd -- "$dir" 2>/dev/null && git symbolic-ref --short -q HEAD 2>/dev/null)
  plural=s
  [[ ${counts[$id]} == 1 ]] && plural=" "
  printf -v label '%s %-18s %-14s %2d pane%s  %s' "$mark" "$name" "$branch" "${counts[$id]:-0}" "$plural" "${dir/#$HOME/~}"
  rows+=("$id"$'\t'"$dir"$'\t'"$label")
done < <(tmux list-sessions -F $'#{session_id}\t#{session_name}\t#{session_path}' 2>/dev/null)

dirs=("$PWD")
if command -v zoxide >/dev/null; then
  dirs+=("${(@f)$(zoxide query -l 2>/dev/null)}")
fi
for base in "$HOME" "$HOME"/{Developer,dev,projects,work,code}; do
  dirs+=("$base"/*(N/))
done
typeset -A seen
for dir in "$dirs[@]"; do
  [[ -d $dir ]] || continue
  dir=${dir:A}
  [[ -n ${sessions[$dir]} || -n ${seen[$dir]} || $dir == *$'\t'* || $dir == *$'\n'* ]] && continue
  seen[$dir]=1
  rows+=("-"$'\t'"$dir"$'\t'"- ${dir/#$HOME/~}")
done

query=${1:-}
heading='enter open   ctrl-n new session   ctrl-w worktrees'
while true; do
  choice=$(print -rl -- "${rows[@]}" | fzf --reverse --height=90% --no-multi \
    --color='fg:#65a472,fg+:#acff91,bg+:#0c3017,hl:#44eaff,hl+:#44eaff,prompt:#28fe14,pointer:#28fe14' \
    --prompt='WORK > ' --pointer='>' --header="$heading" --query="$query" \
    --delimiter=$'\t' --with-nth=3.. --expect=ctrl-n,ctrl-w) || exit 0
  key=${choice%%$'\n'*}
  IFS=$'\t' read -r id dir label <<< "${choice#*$'\n'}"
  [[ $key == ctrl-w ]] || break

  typeset -a trees
  trees=()
  while IFS= read -r -d '' field; do
    case $field in
      'worktree '*) tree=${field#worktree }; branch=detached ;;
      'branch '*) branch=${field#branch refs/heads/} ;;
      bare) tree='' ;;
      '') [[ -d $tree ]] && trees+=("-"$'\t'"$tree"$'\t'"$branch  ${tree/#$HOME/~}") ;;
    esac
  done < <(builtin cd -- "$dir" && git worktree list --porcelain -z 2>/dev/null)
  if (( $#trees )); then
    rows=("$trees[@]")
    query=''
    heading='WORKTREES   enter open   ctrl-n new session'
  else
    heading='No worktrees here. Select a repository and press ctrl-w.'
  fi
done

if [[ $id == - ]]; then id=${sessions[${dir:A}]}; fi
if [[ -z $id || $key == ctrl-n ]]; then
  [[ -d $dir ]] || { print -u2 "Missing directory: $dir"; exit 1; }
  base=${dir:t}
  [[ $base == main || $base == master || -n ${names[$base]} ]] && base="${dir:h:t}-$base"
  base=${base//[^[:alnum:]_-]/_}
  name=${base:-workspace}
  integer suffix=1
  while [[ -n ${names[$name]} ]]; do name="$base-$((++suffix))"; done
  id=$(tmux new-session -dP -F '#{session_id}' -s "$name" -c "$dir") || exit 1
fi
if [[ -n $TMUX ]]; then
  tmux switch-client -t "$id"
else
  tmux attach-session -t "$id"
fi
