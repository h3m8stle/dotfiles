HISTFILE="${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history"
# zsh won't create the parent directory, and silently loses history without it.
[[ -d "${HISTFILE:h}" ]] || mkdir -p "${HISTFILE:h}"
HISTSIZE=10000
SAVEHIST=10000
