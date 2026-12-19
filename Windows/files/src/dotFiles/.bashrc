#!/bin/bash -x
# .bashrc

# If not running interactively, don't do anything
[ -z "$PS1" ] && return

# Source global definitions. Git Bash has no /etc/bashrc (that is the Linux
# one); its own /etc/profile already runs for login shells, so nothing is sourced
# here.

# Load custom dotfiles
for file in ~/.{path,aliases,functions,extra,exports}; do
  # shellcheck disable=SC1090
  [[ -r "${file}" ]] && [[ -f "${file}" ]] && source "${file}"
done

# McFly configuration
export MCFLY_RESULTS=100
export MCFLY_KEY_SCHEME=vim
export MCFLY_RESULTS_SORT=LAST_RUN
export MCFLY_FUZZY=2
export MCFLY_PROMPT="❯"
export MCFLY_HISTORY="{{ .User.home }}/.bash_history"

export PROMPT_COMMAND="history -a; history -n"

# xset -dpms is omitted: it is an X11 monitor power command and there is no X
# server on Windows.

# Starship prompt
if [ "$TERM" != "linux" ] && command -v starship >/dev/null 2>&1; then
  eval "$(starship init bash)"
fi
