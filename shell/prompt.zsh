#!/bin/zsh

# Returns the current battery percentage as an integer followed by a '%'.
# Uses pmset or ioreg (macOS specific). If neither command is available or no valid data is found,
# no output is produced.
function get_battery() {
    local current_bat percentage
    if command -v pmset >/dev/null 2>&1; then
        # Extract battery percentage from pmset output.
        current_bat="$(pmset -g ps | grep -o '[0-9]\+%' | tr -d '%')"
    elif command -v ioreg >/dev/null 2>&1; then
        local _battery_info _max_cap _cur_cap
        _battery_info="$(ioreg -n AppleSmartBattery 2>/dev/null)"
        _max_cap=$(echo "$_battery_info" | awk '/MaxCapacity/ {print $NF}')
        _cur_cap=$(echo "$_battery_info" | awk '/CurrentCapacity/ {print $NF}')
        if [[ -n "$_max_cap" && "$_max_cap" -gt 0 ]]; then
            current_bat=$(awk -v cur="$_cur_cap" -v max="$_max_cap" 'BEGIN { printf "%.2f", (cur/max)*100 }')
        fi
    else
        return 0
    fi
    # Truncate decimal and output percentage if valid.
    percentage="${current_bat%%.*}"
    if [[ -n "$percentage" && "$percentage" =~ ^[0-9]+$ ]]; then
        echo "${percentage}%"
    fi
}

# Use the shared git wrapper, including ._repo layouts. Only compare local refs.
function _dotfiles_prompt_git() {
  _dotfiles_branch=''
  command -v git >/dev/null || return 0
  local branch counts ahead behind
  if branch=$(git symbolic-ref --quiet --short HEAD 2>/dev/null); then
    counts=$(GIT_NO_LAZY_FETCH=1 git rev-list --left-right --count 'HEAD...@{upstream}' 2>/dev/null) || counts=''
  else
    branch=$(git rev-parse --short HEAD 2>/dev/null) || return 0
  fi
  _dotfiles_branch=" %F{#44eaff}{${branch//\%/%%}"
  if [[ -n $counts ]]; then
    read -r ahead behind <<< "$counts"
    (( ahead )) && _dotfiles_branch+=" %F{#acff91}↑$ahead"
    (( behind )) && _dotfiles_branch+=" %F{#ffcf66}↓$behind"
  fi
  _dotfiles_branch+="%F{#44eaff}}%f"
}

zmodload zsh/datetime
autoload -Uz add-zsh-hook
function _dotfiles_prompt_start() {
  typeset -g _dotfiles_started=$EPOCHREALTIME
}

function _dotfiles_prompt_ready() {
  local elapsed env_name
  _dotfiles_context=''
  if [[ -n $VIRTUAL_ENV || -n $CONDA_DEFAULT_ENV ]]; then
    env_name=${VIRTUAL_ENV:t}
    env_name=${env_name:-$CONDA_DEFAULT_ENV}
    _dotfiles_context+=" %F{#b39aff}(${env_name//\%/%%})%f"
  fi
  if [[ -n $_dotfiles_started ]]; then
    (( elapsed = EPOCHREALTIME - _dotfiles_started ))
    if (( elapsed >= 2 )); then
      printf -v elapsed '%.1fs' "$elapsed"
      _dotfiles_context+=" %F{#ffcf66}$elapsed%f"
    fi
    unset _dotfiles_started
  fi
  _dotfiles_prompt_git
}

add-zsh-hook preexec _dotfiles_prompt_start
add-zsh-hook precmd _dotfiles_prompt_ready
setopt promptsubst
# Expand dynamic data once. Keep the timestamp and arrow in sync with copy-last.
PS1='%F{#65a472}[%D{%H:%M:%S}]%f '
[[ -n $SSH_CONNECTION || -n $SSH_TTY ]] && PS1+='%F{#ffcf66}%n@%m%f '
PS1+='%B%F{#28fe14}%2~%f%b${_dotfiles_branch}${_dotfiles_context}
 %B%(?.%F{#28fe14}.%F{#ff7468})->%f%b '
