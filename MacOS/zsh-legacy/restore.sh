#!/bin/zsh -f
# Full revert: put the original (pre-speedup) zsh config back in ~.
# The current ~/.zshenv, ~/.zprofile and ~/.zshrc are first saved to ~/.zsh-backup-<timestamp>/.
# ~/.p10k.zsh is not touched: the speedup never changed it.
# Undo this revert: copy the files from that backup dir (or from DotFiles/MacOS/) back to ~.
set -eu
src=${0:A:h}
bak=$HOME/.zsh-backup-$(date +%Y%m%d-%H%M%S)
mkdir -p $bak
for f in .zshenv .zprofile .zshrc; do
  [[ -e $HOME/$f ]] && cp -p $HOME/$f $bak/
  cp -p $src/$f $HOME/$f
done
print "Restored the original .zshenv, .zprofile and .zshrc from $src"
print "Previous versions saved in $bak"
print "Open a new tab (or run: exec zsh -l) to use them."
