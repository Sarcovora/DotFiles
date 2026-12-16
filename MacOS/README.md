# Additional Changes

Use the mocha maroon theme from Catpuccin for LazyGit ([Github](https://github.com/catppuccin/lazygit))

- Use `lazygit --print-config-dir` to show where the config directory is.
- Paste the corresponding file from the lazygit config file in this repo into the `config.yml` there already.

Sample ssh configs:

```sh
Host <nickname1> # <nickname2 (optional)>
  HostName <destination>
  User <username>
  ForwardX11 yes # (optional)
  LocalForward 16006 127.0.0.1:6006 # forwarding for something like summary writer
  SetEnv TERM=xterm-256color # for ghostty
```

## zsh startup

`.zshenv`, `.zprofile` and `.zshrc` here are tuned for fast startup (about 0.12 s until a new
tab can run a command, down from 2 s warm and up to 10 s cold). Install them by copying them to
`~`. `.p10k.zsh` is unchanged from what `p10k configure` wrote; prompt segment tweaks
live in `.zshrc`.

What makes it fast (details in the comments in each file):

- Static init output (conda hook, zoxide init, brew shellenv) is cached in
  `~/.cache/zsh-evalcache` and regenerated when the tool changes. Clear the cache with
  `rm -rf ~/.cache/zsh-evalcache`.
- nvm: the default node goes on PATH at startup. nvm itself loads the first time `nvm` runs.
- zinit plugins, Oh My Zsh snippets and completions load right after the first prompt is
  drawn (turbo mode).
- The p10k `gcloud` and `kubecontext` segments are off. `nvm` is replaced by `nvm_fast`
  (same display, without running `node --version`).
- Installers that edit `.zshrc` (`conda init`, bun, gcloud) may re-add their original lines.
  Delete those again; the comments in `.zshrc` say where each one went.

### Going back to the original config

The original files are kept, byte for byte, in `zsh-legacy/` (and in `~/.zsh-legacy`).

- **Try it in one shell:** run `zsh-legacy`. It opens a shell with the original config from
  a clean environment, like a new tab. `exit` returns to the fast shell.
  It reads `~/.zsh-legacy`. On a new machine, create that first with
  `cp -R ~/Github/DotFiles/MacOS/zsh-legacy ~/.zsh-legacy`.
- **Full revert:** run `~/Github/DotFiles/MacOS/zsh-legacy/restore.sh`. It copies the
  originals back into `~`, saving the current files to `~/.zsh-backup-<timestamp>/` first.
  Then open a new tab.
- **Undo the revert:** copy `.zshenv`, `.zprofile` and `.zshrc` from this folder back to `~`.
