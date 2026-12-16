# CodeWhisperer pre block. Keep at the top of this file.
# [[ -f "${HOME}/Library/Application Support/codewhisperer/shell/zshrc.pre.zsh" ]] && builtin source "${HOME}/Library/Application Support/codewhisperer/shell/zshrc.pre.zsh"

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# MacOS only
eval "$(/opt/homebrew/bin/brew shellenv)"

# Set the directory we want to store zinit and plugins
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"

# Download Zinit, if it's not there yet
if [ ! -d "$ZINIT_HOME" ]; then
   mkdir -p "$(dirname $ZINIT_HOME)"
   git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi

# Source/Load zinit
source "${ZINIT_HOME}/zinit.zsh"

# Add in Powerlevel10k
zinit ice depth=1; zinit light romkatv/powerlevel10k

# Add in zsh plugins
zinit light zsh-users/zsh-syntax-highlighting
zinit light zsh-users/zsh-completions
zinit light zsh-users/zsh-autosuggestions
zinit light Aloxaf/fzf-tab

# Snippets (OMZP:: is name space for Oh My Zsh plugins)
# https://github.com/ohmyzsh/ohmyzsh/tree/master/plugins
zinit snippet OMZP::git
zinit snippet OMZP::conda
zinit snippet OMZP::ssh
zinit snippet OMZP::thefuck
zinit snippet OMZP::command-not-found

# Load completions
autoload -Uz compinit && compinit

zinit cdreplay -q

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# Completion styling
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu no

# set list-colors to enable filename colorizing
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
# force zsh not to show completion menu, which allows fzf-tab to capture the unambiguous prefix
zstyle ':completion:*' menu no

# preview directory's content with eza when completing cd
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath'

zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'eza --color $realpath'

# Keybindings
bindkey '^y' autosuggest-accept
bindkey '^p' history-search-backward # allows search autocompletion of current prefix only
bindkey '^n' history-search-forward

# >>> conda initialize >>>
# !! Contents within this block are managed by 'conda init' !!
__conda_setup="$('/Users/ekuo/anaconda3/bin/conda' 'shell.zsh' 'hook' 2> /dev/null)"
if [ $? -eq 0 ]; then
    eval "$__conda_setup"
else
    if [ -f "/Users/ekuo/anaconda3/etc/profile.d/conda.sh" ]; then
        . "/Users/ekuo/anaconda3/etc/profile.d/conda.sh"
    else
        export PATH="/Users/ekuo/anaconda3/bin:$PATH"
    fi
fi
unset __conda_setup
# <<< conda initialize <<<

conda config --set auto_activate_base false

# history
HISTFILE='/Users/ekuo/.zsh_history_zen'
HISTSIZE=999999
SAVEHIST=$HISTSIZE
HISTDUP=erase
setopt appendhistory
setopt sharehistory
setopt hist_ignore_space
setopt hist_find_no_dups

export EDITOR='nvim'
export VISUAL='nvim'

# ls aliases
alias l='eza -lah'
alias la='eza -lAh'
alias ll='eza -lh'
alias ls='eza -G'

# program aliases
alias lg='lazygit'

alias z='__zoxide_z'
alias zi='__zoxide_zi'

alias v='nvim'
alias nv='NO_AUTO_SESSION=1 nvim' # no auto-session vim

alias bat='bat -A'
alias md='mdless'

alias ca='conda activate'

alias p='procs'

alias nf='neofetch'

alias cursor='cursor-agent'

alias savelife='~/LifeVault/.commit_push.bash'
alias sl='~/LifeVault/.commit_push.bash'
alias lifepull='echo "please use sp instead"'
alias sp='~/LifeVault/.pull.bash'
alias lgst='~/LifeVault/.gstatus.bash'

alias src='source ~/.zshrc'

# tmux
alias tl='tmux ls'
alias tn='tmux new -s'
alias ta='tmux a -t'

# project aliases
apovo() {
    cd ~/Github/Panacea/
    source bin/activate

    echo "Start which server?"
    echo "  [b] Backend"
    echo "  [f] Frontend"
    echo "  [n] None (just activate environment)"
    read -r "choice?Enter choice (b/f/n): "

    case "$choice" in
        b|B)
            echo "Starting backend server..."
            python -m backend.app
            ;;
        f|F)
            echo "Starting frontend server..."
            npm run web
            ;;
        n|N|"")
            echo "Environment activated. No server started."
            ;;
        *)
            echo "Invalid choice. Environment activated, no server started."
            ;;
    esac
}

# conda_select: interactively switch conda environments with nicer UX
cas() {
    # ----- colors -----
    local RED='\033[0;31m'
    local GREEN='\033[0;32m'
    local YELLOW='\033[1;33m'
    local BLUE='\033[0;34m'
    local NC='\033[0m' # reset

    # ----- conda available? -----
    if ! command -v conda >/dev/null 2>&1; then
        echo -e "${RED}Error: conda is not installed or not in PATH.${NC}"
        return 1
    fi

    # get the raw env list once
    local conda_list
    conda_list="$(conda env list 2>/dev/null)"
    if [ $? -ne 0 ] || [ -z "$conda_list" ]; then
        echo -e "${RED}Error: could not read environments from conda.${NC}"
        return 1
    fi

    # ----- detect current env name -----
    # prefer CONDA_DEFAULT_ENV, fall back to '*' marker in `conda env list`
    local current_env=""
    if [ -n "$CONDA_DEFAULT_ENV" ]; then
        current_env="$CONDA_DEFAULT_ENV"
    else
        current_env="$(echo "$conda_list" | awk '/\*/ {print $1; exit}')"
    fi

    # helper: shorten $HOME in a path for display
    _cas_shorten_path () {
        local p="$1"
        if [ -n "$HOME" ]; then
            printf '%s\n' "${p/#$HOME/~}"
        else
            printf '%s\n' "$p"
        fi
    }

    # arrays
    local -a envs paths pys
    local i=1

    # print header
    echo -e "${BLUE}Available conda environments:${NC}"

    # we'll read conda_list line by line and parse
    # formats we need to handle:
    #   "* base                  /home/.../anaconda3"
    #   "  rl_stuff              /home/.../anaconda3/envs/rl_stuff"
    #   "/abs/path/to/env"
    #
    # Strategy:
    #   1. strip leading "* " or leading spaces
    #   2. split remaining line into tokens
    #   3. if first token starts with "/", then name = basename(path), path = that token
    #      else name = first token, path = last token

    local line raw line_nostar first_token last_token env_name env_path py_version python_exe is_active short_path

    while IFS= read -r line; do
        # skip comments or blank lines
        case "$line" in
            \#*) continue ;;
            '') continue ;;
        esac

        # detect/strip leading star for active env
        is_active=""
        raw="$line"
        # trim leading spaces first
        raw="${raw#"${raw%%[![:space:]]*}"}"
        if [ "${raw#\* }" != "$raw" ]; then
            is_active="*"
            raw="${raw#\* }"
        fi

        # after stripping star + leading spaces, normalize internal spacing
        # we'll squeeze runs of space down to single space
        line_nostar="$(echo "$raw" | tr -s '[:space:]' ' ')"

        # grab first and last field
        first_token="$(echo "$line_nostar" | awk '{print $1}')"
        last_token="$(echo "$line_nostar"  | awk '{print $NF}')"

        if [ "${first_token#/}" != "$first_token" ]; then
            # first token starts with '/', so it's a path-only env
            env_path="$first_token"
            env_name="$(basename "$env_path")"
        else
            env_name="$first_token"
            env_path="$last_token"
        fi

        # compute python version
        py_version="N/A"
        for python_exe in \
            "$env_path/bin/python" \
            "$env_path/bin/python3" \
            "$env_path/python.exe" \
            "$env_path/Scripts/python.exe"
        do
            if [ -f "$python_exe" ]; then
                py_version="$("$python_exe" --version 2>&1 | awk '{print $2}')"
                break
            fi
        done

        envs[$i]="$env_name"
        paths[$i]="$env_path"
        pys[$i]="$py_version"

        short_path="$(_cas_shorten_path "$env_path")"

        # mark active env with [*] if it matches current_env OR we saw '*'
        if [ -n "$current_env" ] && [ "$env_name" = "$current_env" ]; then
            printf "%b%2d) [*] %-22s Py %-10s %s%b\n" \
                "$BLUE" "$i" "$env_name" "$py_version" "$short_path" "$NC"
        elif [ -n "$is_active" ]; then
            printf "%b%2d) [*] %-22s Py %-10s %s%b\n" \
                "$BLUE" "$i" "$env_name" "$py_version" "$short_path" "$NC"
        else
            printf "%2d) %-26s Py %-10s %s\n" \
                "$i" "$env_name" "$py_version" "$short_path"
        fi

        i=$((i+1))
    done <<< "$conda_list"

    local count=$((i-1))
    if [ "$count" -eq 0 ]; then
        echo -e "${RED}No conda environments found.${NC}"
        return 1
    fi

    echo ""
    echo -e "${YELLOW}Enter environment NUMBER to activate.${NC}"
    echo -ne "${YELLOW}(press ENTER to abort): ${NC}"
    read -r selection

    # abort path
    if [ -z "$selection" ]; then
        if [ -n "$current_env" ]; then
            echo -e "${GREEN}No change. Still in '${current_env}'.${NC}"
        else
            echo -e "${GREEN}No environment activated.${NC}"
        fi
        return 0
    fi

    # allow picking by name as well as number
    if ! [[ "$selection" =~ ^[0-9]+$ ]]; then
        local match_index=""
        local idx
        for idx in "${!envs[@]}"; do
            if [ "${envs[$idx]}" = "$selection" ]; then
                match_index="$idx"
                break
            fi
        done
        if [ -z "$match_index" ]; then
            for idx in "${!envs[@]}"; do
                case "${envs[$idx]}" in
                    *"$selection"*)
                        if [ -z "$match_index" ]; then
                            match_index="$idx"
                        else
                            echo -e "${RED}Ambiguous: multiple environments match '$selection'. Please choose by number.${NC}"
                            return 1
                        fi
                        ;;
                esac
            done
        fi
        if [ -z "$match_index" ]; then
            echo -e "${RED}No environment matches '$selection'.${NC}"
            return 1
        fi
        selection="$match_index"
    fi

    # now must be numeric
    if [ "$selection" -lt 1 ] || [ "$selection" -gt "$count" ]; then
        echo -e "${RED}Invalid selection: $selection. Valid range is 1-$count.${NC}"
        return 1
    fi

    local target_env="${envs[$selection]}"
    local target_path="${paths[$selection]}"
    local target_py="${pys[$selection]}"

    # already in that env?
    if [ -n "$current_env" ] && [ "$target_env" = "$current_env" ]; then
        echo -e "${YELLOW}You're already using '${target_env}'. No change.${NC}"
        return 0
    fi

    # activate
    echo -e "${BLUE}Activating: ${target_env}${NC}"
    conda activate "$target_path"

    echo -e "${GREEN}Now using '${target_env}' ($target_path) [Python ${target_py}]${NC}"
}

# functions
yy () {
    local tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
    yazi "$@" --cwd-file="$tmp"
    if cwd="$(cat -- "$tmp")"  && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]
    then
        builtin cd -- "$cwd"
    fi
    rm -f -- "$tmp"
}

tt () {
    local session
    session=$(tmux list-sessions -F "#{session_name}" 2>/dev/null | head -n1)
    if [ -n "$session" ]; then
        tmux attach-session -t "$session"
    else
        echo "No tmux sessions found :("
    fi
}

# Shell Integrations
eval "$(zoxide init zsh)"
eval $(thefuck --alias)

[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# VARS
# export LD_LIBRARY_PATH=$LD_LIBRARY_PATH:/home/nitishgupta/.mujoco/mujoco210/bin
# export MUJOCO_PY_MJPRO_PATH=~/.mujoco/mujoco200
# export MUJOCO_PY_MJKEY_PATH=~/.mujoco/mjkey.txt

# PATH
export UTCS_USERNAME="evankuo"
export PATH="/usr/local/opt/mysql-client/bin:$PATH"
export PATH="$HOME/.cargo/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"
# 

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion


# CodeWhisperer post block. Keep at the bottom of this file.
# [[ -f "${HOME}/Library/Application Support/codewhisperer/shell/zshrc.post.zsh" ]] && builtin source "${HOME}/Library/Application Support/codewhisperer/shell/zshrc.post.zsh"

# Added by Antigravity
export PATH="/Users/ekuo/.antigravity/antigravity/bin:$PATH"

# bun completions
[ -s "/Users/ekuo/.bun/_bun" ] && source "/Users/ekuo/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# The next line updates PATH for the Google Cloud SDK.
if [ -f '/Users/ekuo/dev/EvanKuoCloudNative/google-cloud-sdk/path.zsh.inc' ]; then . '/Users/ekuo/dev/EvanKuoCloudNative/google-cloud-sdk/path.zsh.inc'; fi

# The next line enables shell command completion for gcloud.
if [ -f '/Users/ekuo/dev/EvanKuoCloudNative/google-cloud-sdk/completion.zsh.inc' ]; then . '/Users/ekuo/dev/EvanKuoCloudNative/google-cloud-sdk/completion.zsh.inc'; fi
