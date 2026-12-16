. "$HOME/.cargo/env"

# _evalcache NAME DEP CMD...: source the output of CMD, cached in ~/.cache/zsh-evalcache.
# For init commands whose output never changes (conda hook, zoxide init, brew shellenv), this
# skips spawning them on every new shell. The cache is rebuilt whenever file DEP is newer than it.
# Clear everything with: rm -rf ~/.cache/zsh-evalcache
_evalcache() {
  local name=$1 dep=$2; shift 2
  local f=${XDG_CACHE_HOME:-$HOME/.cache}/zsh-evalcache/$name.zsh
  if [[ ! -s $f || $dep -nt $f ]]; then
    mkdir -p ${f:h} && "$@" >| $f 2>/dev/null && zcompile $f 2>/dev/null
  fi
  source $f
}

# Same effect as `eval "$(/opt/homebrew/bin/brew shellenv)"`, without running brew.
# brew prints nothing when PATH already starts with its bin dirs, so do the same.
_brew_shellenv() {
  [[ "$PATH:" == /opt/homebrew/bin:/opt/homebrew/sbin:* ]] && return
  _evalcache brew-shellenv /opt/homebrew/Library/Homebrew/cmd/shellenv.sh \
    env PATH=/usr/bin:/bin /opt/homebrew/bin/brew shellenv zsh
}
