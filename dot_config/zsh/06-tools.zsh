# Source a tool's init script from a cache instead of spawning the tool for every
# shell. Usage: _source_cached <tool> <config file or ""> <init args...>
# The resolved binary path is part of the cache name, so a Homebrew upgrade (new
# Cellar path) regenerates it; so does a newer binary or config file.
# To reset: rm -r ~/.cache/zsh/init
_source_cached() {
  local tool=$1 config=$2 bin=${commands[$1]:A}
  shift 2
  local dir="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/init"
  local cache="$dir/$tool${bin//\//%}.zsh"

  if [[ ! -s "$cache" || "$bin" -nt "$cache" || ( -n "$config" && "$config" -nt "$cache" ) ]]; then
    [[ -d "$dir" ]] || command mkdir -p "$dir"
    # Write then rename, so a parallel shell never reads a partial file.
    if "$tool" "$@" >| "$cache.$$" && [[ -s "$cache.$$" ]]; then
      command rm -f "$dir/$tool%"*.zsh(N)
      command mv -f "$cache.$$" "$cache"
    else
      command rm -f "$cache.$$"
      return 1
    fi
  fi
  source "$cache"
}

# mise
if command -v mise >/dev/null 2>&1; then
  eval "$(mise activate zsh)"
fi

# zoxide
if command -v zoxide >/dev/null 2>&1; then
  _source_cached zoxide "" init zsh
fi

# atuin
if command -v atuin >/dev/null 2>&1; then
  [[ -t 1 ]] && _source_cached atuin "$XDG_CONFIG_HOME/atuin/config.toml" init zsh
fi

# fzf
if command -v fzf >/dev/null 2>&1; then
  [[ -t 1 ]] && _source_cached fzf "" --zsh
fi

# starship
if command -v starship >/dev/null 2>&1; then
  [[ -t 1 ]] && _source_cached starship "" init zsh --print-full-init
fi
