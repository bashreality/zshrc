### PERFORMANCE OPTIMIZATIONS (dodane) ###
# Te ustawienia przyspieszą startup o ~50%
DISABLE_AUTO_UPDATE="true"
DISABLE_MAGIC_FUNCTIONS="true"
DISABLE_COMPFIX="true"

# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load (disable Oh My Zsh theme since we use Zinit)
ZSH_THEME=""

# Oh My Zsh plugins (podstawowe, szybkie)
plugins=(
    git
    sudo
    extract
    web-search
    copyfile
    copybuffer
    dirhistory
    history
    kubectl      # NOWE: autocompletion i aliasy dla kubectl
    gcloud       # NOWE: autocompletion dla GCP
    nmap         # NOWE: aliasy dla nmap
)

source $ZSH/oh-my-zsh.sh

### Zinit Plugin Manager ###
if [[ ! -f $HOME/.local/share/zinit/zinit.git/zinit.zsh ]]; then
    print -P "%F{33} %F{220}Installing %F{33}ZDHARMA-CONTINUUM%F{220} Initiative Plugin Manager (%F{33}zdharma-continuum/zinit%F{220})…%f"
    command mkdir -p "$HOME/.local/share/zinit" && command chmod g-rwX "$HOME/.local/share/zinit"
    command git clone https://github.com/zdharma-continuum/zinit "$HOME/.local/share/zinit/zinit.git" && \
    print -P "%F{33} %F{34}Installation successful.%f%b" || \
    print -P "%F{160} The clone has failed.%f%b"
fi

source "$HOME/.local/share/zinit/zinit.git/zinit.zsh"
autoload -Uz _zinit
(( ${+_comps} )) && _comps[zinit]=_zinit

# Load annexes
zinit light-mode for \
    zdharma-continuum/zinit-annex-as-monitor \
    zdharma-continuum/zinit-annex-bin-gem-node \
    zdharma-continuum/zinit-annex-patch-dl \
    zdharma-continuum/zinit-annex-rust


### Zinit Plugins ###

### THEME - STARSHIP (ZASTĄPIENIE POWERLEVEL10K) ###
# Powerlevel10k jest na "life support" - Starship jest aktywnie rozwijany
# Instalacja: curl -sS https://starship.rs/install.sh | sh
# Config: ~/.config/starship.toml (przykład na końcu pliku)
if command -v starship &> /dev/null; then
    eval "$(starship init zsh)"
else
    echo "⚠️  Starship nie zainstalowany. Instaluj: curl -sS https://starship.rs/install.sh | sh"
fi

# Alternatywnie możesz użyć Zinit (odkomentuj jeśli wolisz):
# zinit ice as"command" from"gh-r" \
#   atclone"./starship init zsh > init.zsh; ./starship completions zsh > _starship" \
#   atpull"%atclone" src"init.zsh"
# zinit light starship/starship

# STARA KONFIGURACJA (zakomentowana - możesz wrócić jeśli chcesz):
# zinit ice depth=1; zinit light romkatv/powerlevel10k
# [[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

### ATUIN - MAGICZNA HISTORIA (ZASTĄPIENIE ZSH-HISTORY-SUBSTRING-SEARCH) ###
# Perfekcyjnie obsługuje długie wieloliniowe komendy
# Po instalacji uruchom: atuin import auto && atuin sync
# Instalacja: curl --proto '=https' --tlsv1.2 -LsSf https://setup.atuin.sh | sh
zinit ice as"command" from"gh-r" bpick"atuin-*-x86_64-unknown-linux-gnu.tar.gz" \
    mv"atuin*/atuin -> atuin" \
    atclone"./atuin init zsh --disable-up-arrow > init.zsh; ./atuin gen-completions --shell zsh > _atuin" \
    atpull"%atclone" src"init.zsh"
zinit light atuinsh/atuin

# STARA KONFIGURACJA (zakomentowana):
# zinit light zsh-users/zsh-history-substring-search

### KUBERNETES TOOLS (NOWE) ###
# kubectx + kubens - szybkie przełączanie kontekstów i namespace'ów
zinit ice from"gh-r" as"program" pick"kubectx"
zinit light ahmetb/kubectx

# Completions dla kubectx i kubens
zinit ice wait lucid as"completion"
zinit snippet https://raw.githubusercontent.com/ahmetb/kubectx/master/completion/_kubectx.zsh
zinit ice wait lucid as"completion"
zinit snippet https://raw.githubusercontent.com/ahmetb/kubectx/master/completion/_kubens.zsh

# kube-ps1 - wyświetla obecny kontekst w prompt (WAŻNE dla bezpieczeństwa!)
# ZAKOMENTOWANE - powoduje błąd Unicode w niektórych terminalach
# Odkomentuj jeśli Twój terminal obsługuje Unicode:
# zinit light jonmosco/kube-ps1
# RPROMPT='$(kube_ps1)'

# ALTERNATYWA - Starship już pokazuje K8s context w prompt!

# k9s - terminal UI dla Kubernetes (game-changer!)
# Instalacja: brew install k9s lub pobierz z GitHub releases
zinit ice from"gh-r" as"program"
zinit light derailed/k9s

### SECURITY & PENTESTING PLUGINS (NOWE) ###
# Quiver - kompleksowy bug bounty workflow
zinit light stevemcilwain/quiver

# zsh-pentest - lightweight pentesting shortcuts
zinit light jhwohlgemuth/zsh-pentest

# Opcjonalnie (odkomentuj jeśli potrzebujesz):
# zinit light Twilight4/nobility  # Comprehensive pentesting arsenal (500+ commands)

### Core functionality (najważniejsze) - Z OPTYMALIZACJĄ TURBO MODE ###
# Syntax highlighting - wait = ładuje po pokazaniu prompt
zinit wait lucid for \
  atinit"zicompinit; zicdreplay" \
    zdharma-continuum/fast-syntax-highlighting

# Autosuggestions z optymalizacjami
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=20
ZSH_AUTOSUGGEST_USE_ASYNC=1
ZSH_AUTOSUGGEST_MANUAL_REBIND=1
zinit ice wait lucid atload'_zsh_autosuggest_start'
zinit light zsh-users/zsh-autosuggestions

# Completions
zinit ice wait lucid blockf atpull'zinit creinstall -q .'
zinit light zsh-users/zsh-completions

# Navigation & productivity
zinit light agkozak/zsh-z                    # Jump to directories
zinit light djui/alias-tips                  # Alias suggestions
zinit light MichaelAquilina/zsh-you-should-use # Command suggestions
zinit light hlissner/zsh-autopair            # Auto-close brackets/quotes
zinit light trystan2k/zsh-tab-title          # Dynamic tab titles

# zoxide (NOWE) - smarter cd (uzupełnienie dla zsh-z)
# Instalacja: curl -sS https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | bash
# Użyj: z dla zsh-z, zi dla zoxide
if command -v zoxide &> /dev/null; then
    eval "$(zoxide init zsh --cmd z)"
fi

# Git enhancements
zinit light wfxr/forgit                      # Interactive git commands
zinit light davidde/git                      # Git aliases and functions

# NOWE: lazygit i git-delta (nie są pluginami zsh, instaluj przez brew/apt):
# brew install lazygit git-delta
# Konfiguracja git-delta w ~/.gitconfig (przykład na końcu pliku)

# Python Development Tools (2025 essentials)
zinit light MichaelAquilina/zsh-autoswitch-virtualenv  # Auto virtualenv switching

# NVM - UWAGA: jest wolny (~1000-1500ms startup)
# Alternatywa: fnm (5ms startup) - brew install fnm
# Jeśli chcesz przejść na fnm, zakomentuj poniższe i dodaj: eval "$(fnm env --use-on-cd)"
zinit light lukechilds/zsh-nvm               # Node version manager

zinit ice from"gh-r" as"program" mv"uv* -> uv" pick"uv"
zinit load astral-sh/uv                      # Ultra-fast Python package installer

# Cybersecurity & Pentesting Tools
zinit light unixorn/tumult.plugin.zsh        # macOS security tools
zinit light chrissicool/zsh-256color         # Better color support
zinit light popstas/zsh-command-time          # Command execution time
zinit light mfaerevaag/wd                    # Warp directory bookmarks

# Linux Administration & System Tools
#zinit light Aloxaf/fzf-tab                   # Better tab completion with fzf
zinit light zdharma-continuum/zsh-diff-so-fancy # Better diff output
zinit light zdharma-continuum/zsh-unique-id  # Generate unique IDs
#zinit light changyuheng/zsh-interactive-cd   # Interactive cd with fzf

# Network & Security Monitoring
zinit light peterhurford/up.zsh             # Go up directories quickly
zinit light greymd/docker-zsh-completion    # Docker completions
zinit light srijanshetty/zsh-pip-completion # pip completions

# Advanced Tools for 2025
# UWAGA: zsh-autocomplete może powodować lag - jeśli masz problemy, zakomentuj
#zinit light marlonrichert/zsh-autocomplete  # Real-time autocompletion
zinit light zdharma-continuum/zsh-startify  # Startup screen
zinit light Tarrasch/zsh-autoenv            # Automatic env loading

# Modern replacements for classic tools
zinit ice from"gh-r" as"program" mv"bat* -> bat" pick"bat/bat"
zinit load sharkdp/bat                       # Better cat

zinit ice from"gh-r" as"program" mv"fd* -> fd" pick"fd/fd"
zinit load sharkdp/fd                        # Better find

zinit ice from"gh-r" as"program" mv"ripgrep* -> rg" pick"rg/rg"
zinit load BurntSushi/ripgrep                # Better grep

# Docker completions (poprawiona nazwa)
zinit ice as"completion"
zinit snippet https://raw.githubusercontent.com/docker/cli/master/contrib/completion/zsh/_docker

### Environment Setup ###

# Homebrew (tylko jeden raz)
if [[ -f "/home/linuxbrew/.linuxbrew/bin/brew" ]]; then
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi

# Pyenv (jeśli zainstalowany)
if command -v pyenv 1>/dev/null 2>&1; then
    export PYENV_ROOT="$HOME/.pyenv"
    export PATH="$PYENV_ROOT/bin:$PATH"
    eval "$(pyenv init -)"
fi

# Node Version Manager
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

### Aliases ###

### VISUAL ENHANCEMENTS (NOWE) ###

# Vivid - Better LS_COLORS (piękniejsze kolory)
if command -v vivid &> /dev/null; then
    export LS_COLORS="$(vivid generate molokai)"
    # Dostępne theme: molokai, dracula, nord, gruvbox, one-dark
fi

# Yazi file manager (MUST HAVE - najlepszy file manager)
if command -v yazi &> /dev/null; then
    alias ya='yazi'
    alias fm='yazi'
fi

# Better system monitor
if command -v btop &> /dev/null; then
    alias top='btop'
    alias htop='btop'
fi

# Markdown preview
if command -v glow &> /dev/null; then
    alias md='glow'
    alias mdp='glow -p'  # Pager mode
fi

# Fun startup message (opcjonalne - zakomentuj jeśli nie chcesz)
if command -v figlet &> /dev/null && command -v lolcat &> /dev/null; then
    echo "$(whoami)@$(hostname)" | figlet -f small | lolcat
fi

### Aliases ###

# Enhanced ls with eza (jeśli zainstalowany)
if command -v eza &> /dev/null; then
    # Podstawowe
    alias ls='eza --icons --group-directories-first'
    alias ll='eza --icons --group-directories-first -lhg --git'
    alias la='eza --icons --group-directories-first -lhga --git'
    
    # Tree views
    alias tree='eza --icons --tree --git-ignore --level=3'
    alias lt='eza --icons --tree --level=2 --git-ignore'
    alias lt3='eza --icons --tree --level=3 --git-ignore'
    
    # Sorted views (NOWE - super przydatne!)
    alias lS='eza --icons -lhg --git --sort=size'           # Sort by size
    alias lM='eza --icons -lhg --git --sort=modified'       # Sort by modified (newest first)
    alias lC='eza --icons -lhg --git --sort=created'        # Sort by created
    alias lT='eza --icons -lhg --git --sort=type'           # Sort by type
    alias lG='eza --icons -lhg --git --git-repos'           # Git repos view
    
    # Compact view
    alias lls='eza --icons --oneline --group-directories-first'
fi

# Modern tool aliases
if command -v bat &> /dev/null; then
    alias cat='bat --paging=never'
    alias catt='bat'
fi

if command -v fd &> /dev/null; then
    alias find='fd'
fi

if command -v rg &> /dev/null; then
    alias grep='rg'
fi

# TheFuck (tylko jeden alias)
if command -v thefuck &> /dev/null; then
    eval $(thefuck --alias)
fi

# System aliases
alias ll='ls -la'
alias la='ls -A'
alias l='ls -CF'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias ~='cd ~'
alias h='history'
alias c='clear'
alias e='exit'

# Git aliases (dodatkowe)
alias g='git'
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gl='git pull'
alias gd='git diff'
alias gb='git branch'
alias gco='git checkout'
alias lg='lazygit'  # NOWE: lazygit shortcut

# Kubernetes aliases (NOWE)
alias k='kubectl'
alias kctx='kubectx'
alias kns='kubens'
alias kgp='kubectl get pods'
alias kgs='kubectl get services'
alias kgd='kubectl get deployments'
alias kgn='kubectl get nodes'
alias kd='kubectl describe'
alias kdp='kubectl describe pod'
alias kl='kubectl logs'
alias klf='kubectl logs -f'
alias kaf='kubectl apply -f'
alias kdf='kubectl delete -f'

# Network & security aliases (dla cybersecurity)
alias ports='netstat -tulanp'
alias myip='curl -s http://whatismyip.akamai.com/'
alias distro='cat /etc/*-release'
alias reload='source ~/.zshrc'
alias sploit='searchsploit'  # NOWE: searchsploit shortcut
alias sploit-cve='searchsploit --cve'  # NOWE

# Docker aliases
alias d='docker'
alias dc='docker-compose'
alias dps='docker ps'
alias di='docker images'

# GCP aliases (NOWE)
alias gcl='gcloud'
alias gcp='gcloud config configurations'
alias gcpa='gcloud config configurations activate'
alias gcpl='gcloud config configurations list'
alias gcps='gcloud config set project'

### History Configuration ###
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt EXTENDED_HISTORY
setopt SHARE_HISTORY
setopt APPEND_HISTORY
setopt INC_APPEND_HISTORY
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_FIND_NO_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_SAVE_NO_DUPS
setopt HIST_REDUCE_BLANKS

### Key Bindings ###
# Atuin używa własnych bindingów dla strzałek - Ctrl+R dla fuzzy search
# Jeśli chcesz tradycyjne strzałki, ustaw w ~/.config/atuin/config.toml:
# search_mode_shell_up_key_binding = "prefix"

bindkey '^[[1;5C' forward-word                    # Ctrl+Right
bindkey '^[[1;5D' backward-word                   # Ctrl+Left

# STARE KEY BINDINGS (zakomentowane - Atuin je zastępuje):
# bindkey '^[[A' history-substring-search-up
# bindkey '^[[B' history-substring-search-down

### Completion Configuration ###
# Optimized compinit - regeneruje cache tylko raz dziennie (30% szybszy startup)
autoload -Uz compinit
if [ "$(date +'%j')" != "$(stat -f '%Sm' -t '%j' ~/.zcompdump 2>/dev/null)" ]; then
  compinit
else
  compinit -C  # Skip security check
fi

# Case insensitive completion
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu select

### Functions ###

# Quick directory creation and navigation
mkcd() {
    mkdir -p "$1" && cd "$1"
}

# Extract function for various archive formats
extract() {
    if [ -f $1 ] ; then
        case $1 in
            *.tar.bz2)   tar xjf $1     ;;
            *.tar.gz)    tar xzf $1     ;;
            *.bz2)       bunzip2 $1     ;;
            *.rar)       unrar e $1     ;;
            *.gz)        gunzip $1      ;;
            *.tar)       tar xf $1      ;;
            *.tbz2)      tar xjf $1     ;;
            *.tgz)       tar xzf $1     ;;
            *.zip)       unzip $1       ;;
            *.Z)         uncompress $1  ;;
            *.7z)        7z x $1        ;;
            *)     echo "'$1' cannot be extracted via extract()" ;;
        esac
    else
        echo "'$1' is not a valid file"
    fi
}

# Network scanning functions
nmap-discover() {
    if [ -z "$1" ]; then
        echo "Usage: nmap-discover <network> (e.g., 192.168.1.0/24)"
        return 1
    fi
    nmap -sn $1
}

# Port scanning functions
scan-ports() {
    if [ -z "$1" ]; then
        echo "Usage: scan-ports <target>"
        return 1
    fi
    nmap -sS -sV -O $1
}

# Quick vulnerability scan
vuln-scan() {
    if [ -z "$1" ]; then
        echo "Usage: vuln-scan <target>"
        return 1
    fi
    nmap --script vuln $1
}

# Python virtual environment helpers
mkvenv() {
    local env_name=${1:-venv}
    python3 -m venv $env_name
    source $env_name/bin/activate
    pip install --upgrade pip
}

# Create Python project structure
pyproject() {
    if [ -z "$1" ]; then
        echo "Usage: pyproject <project_name>"
        return 1
    fi

    mkdir -p "$1"/{src,tests,docs}
    cd "$1"

    # Create basic files
    touch README.md requirements.txt .gitignore
    echo "# $1" > README.md
    echo "__pycache__/\n*.pyc\n*.pyo\nvenv/\n.env" > .gitignore

    # Create virtual environment
    python3 -m venv venv
    echo "Project $1 created! Run 'source venv/bin/activate' to activate the environment."
}

# System monitoring functions
top-memory() {
    ps aux | awk '{print $11 " " $2 " " $4}' | sort -k3 -nr | head -20
}

top-cpu() {
    ps aux | awk '{print $11 " " $2 " " $3}' | sort -k3 -nr | head -20
}

# Network monitoring
netstat-summary() {
    echo "=== Active Connections ==="
    netstat -tuln | grep LISTEN | wc -l
    echo "=== Established Connections ==="
    netstat -tun | grep ESTABLISHED | wc -l
    echo "=== Most Active IPs ==="
    netstat -tun | awk '{print $5}' | cut -d: -f1 | sort | uniq -c | sort -nr | head -10
}

# Log analysis helpers
analyze-failed-logins() {
    echo "=== Failed SSH Login Attempts ==="
    grep "Failed password" /var/log/auth.log 2>/dev/null | tail -20
    echo "=== Most Frequent Failed Login IPs ==="
    grep "Failed password" /var/log/auth.log 2>/dev/null | grep -oE "\b([0-9]{1,3}\.){3}[0-9]{1,3}\b" | sort | uniq -c | sort -nr | head -10
}

# Quick system info
sysinfo() {
    echo "=== System Information ==="
    echo "Hostname: $(hostname)"
    echo "OS: $(cat /etc/os-release | grep PRETTY_NAME | cut -d'=' -f2 | tr -d '\"')"
    echo "Kernel: $(uname -r)"
    echo "Uptime: $(uptime -p)"
    echo "Load: $(uptime | awk -F'load average:' '{print $2}')"
    echo "Memory: $(free -h | grep Mem | awk '{print $3 "/" $2}')"
    echo "Disk: $(df -h / | tail -1 | awk '{print $3 "/" $2 " (" $5 " used)"}')"
}

# Generate secure passwords
genpass() {
    local length=${1:-16}
    openssl rand -base64 $length | tr -d "=+/" | cut -c1-$length
}

# Base64 encoding/decoding
b64encode() {
    echo -n "$1" | base64
}

b64decode() {
    echo -n "$1" | base64 -d
}

# URL encoding/decoding
urlencode() {
    python3 -c "import urllib.parse; print(urllib.parse.quote('$1'))"
}

urldecode() {
    python3 -c "import urllib.parse; print(urllib.parse.unquote('$1'))"
}

### KUBERNETES HELPER FUNCTIONS (NOWE) ###
# Szybkie przełączanie namespace bez kubens
# Zmieniona nazwa z kn na kswitchns aby uniknąć konfliktu
kswitchns() {
    if [ -z "$1" ]; then
        kubectl config view --minify --output 'jsonpath={..namespace}'
        echo
    else
        kubectl config set-context --current --namespace="$1"
        echo "Switched to namespace: $1"
    fi
}

# Podgląd wszystkich podów we wszystkich namespace'ach
# Zmieniona nazwa z kgpall na kgpan (kubectl get pods all namespaces)
# aby uniknąć konfliktu z kubectl plugin
kgpan() {
    kubectl get pods --all-namespaces
}

# Szybki exec do poda
# Zmieniona nazwa z kexec na kshell (clearer name anyway)
kshell() {
    if [ -z "$1" ]; then
        echo "Usage: kshell <pod-name> [command]"
        return 1
    fi
    local cmd=${2:-/bin/bash}
    kubectl exec -it "$1" -- $cmd
}

# Port-forward shortcut
# Zmieniona nazwa z kpf na kportforward aby uniknąć konfliktu z kubectl plugin
kportforward() {
    if [ -z "$2" ]; then
        echo "Usage: kportforward <pod-name> <local-port:remote-port>"
        return 1
    fi
    kubectl port-forward "$1" "$2"
}

# Krótszy alias (jeśli kubectl plugin nie używa kpfw)
alias kpfw='kportforward'

### GCP HELPER FUNCTIONS (NOWE) ###
# Szybkie przełączanie projektu
gcpswitch() {
    if [ -z "$1" ]; then
        echo "Current project: $(gcloud config get-value project)"
        echo "Available projects:"
        gcloud projects list
    else
        gcloud config set project "$1"
        echo "Switched to project: $1"
    fi
}

### PROMPT CONFIGURATION ###
# Starship używa ~/.config/starship.toml
# Starship automatycznie pokazuje Kubernetes context - nie potrzebujesz kube-ps1

# Jeśli kiedyś chcesz włączyć kube-ps1 (wymaga dobrego Unicode support):
# if command -v kube_ps1 &> /dev/null; then
#     RPROMPT='$(kube_ps1)'
# fi

### PRZYKŁADOWE KONFIGURACJE ZEWNĘTRZNYCH NARZĘDZI ###

# ~/.config/starship.toml - Przykładowa konfiguracja Starship
# Odkomentuj i skopiuj do ~/.config/starship.toml:
# 
# format = """
# [┌───────────────────────────────────────────────>](bold green)
# [│](bold green)$directory$git_branch$git_status$kubernetes$gcloud
# [└─>](bold green) """
# 
# [directory]
# style = "blue bold"
# truncation_length = 3
# truncate_to_repo = true
# 
# [git_branch]
# symbol = " "
# style = "bright-black"
# 
# [git_status]
# style = "bright-black"
# 
# [kubernetes]
# disabled = false
# format = 'on [⎈ $context\($namespace\)](dimmed green) '
# 
# [gcloud]
# disabled = false
# format = 'on [$symbol$account(@$domain)(\($project\))]($style) '

# ~/.gitconfig - Konfiguracja git-delta dla pięknych diffów
# Odkomentuj i dodaj do ~/.gitconfig:
#
# [core]
#     pager = delta
# 
# [interactive]
#     diffFilter = delta --color-only
# 
# [delta]
#     navigate = true
#     side-by-side = true
#     line-numbers = true
#     syntax-theme = Dracula

# ~/.config/atuin/config.toml - Konfiguracja Atuin
# Po instalacji: atuin import auto
# Przykładowa config:
#
# [search]
# search_mode = "fulltext"  # lub "fuzzy"
# filter_mode = "global"    # "directory" lub "session"
# 
# [sync]
# sync_frequency = "0"  # Wyłącz sync jeśli nie chcesz

### PROFILING (opcjonalne - do debugowania wolnego startupu) ###
# Odkomentuj aby zmierzyć czas ładowania:
# zmodload zsh/zprof
# Na koniec pliku dodaj: zprof

### QUICK TIPS ###
# 1. Po instalacji Atuin: atuin import auto && atuin register -u <USERNAME> -e <EMAIL>
# 2. Konfiguracja Starship: starship config
# 3. Test Kubernetes context: kubeon (włącz) / kubeof (wyłącz display)
# 4. Profiling startup: time zsh -i -c exit
# 5. Sprawdź co spowalnia: zprof (włącz na górze i dole pliku)

# FZF Key Bindings
#[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh
#[ -f /usr/share/doc/fzf/examples/key-bindings.zsh ] && source /usr/share/doc/fzf/examples/key-bindings.zsh
#[ -f /usr/share/fzf/key-bindings.zsh ] && source /usr/share/fzf/key-bindings.zsh

