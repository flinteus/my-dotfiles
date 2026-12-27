# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time Oh My Zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
ZSH_THEME="powerlevel10k/powerlevel10k"

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# CASE_SENSITIVE must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment the following line to disable bi-weekly auto-update checks.
# DISABLE_AUTO_UPDATE="true"

# Uncomment the following line to automatically update without prompting.
# DISABLE_UPDATE_PROMPT="true"

# Uncomment the following line to change how often to auto-update (in days).
# export UPDATE_ZSH_DAYS=13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(git zsh-syntax-highlighting zsh-autosuggestions)

if [[ -f "$ZSH/oh-my-zsh.sh" ]]; then
  custom=${ZSH_CUSTOM:-$ZSH/custom}
  [[ -d "$custom/themes/powerlevel10k" ]] || ZSH_THEME=""
  plugins=(git)
  [[ ! -d "$custom/plugins/zsh-autosuggestions" ]] || plugins+=(zsh-autosuggestions)
  [[ ! -d "$custom/plugins/zsh-syntax-highlighting" ]] || plugins+=(zsh-syntax-highlighting)
  source "$ZSH/oh-my-zsh.sh"
else
  autoload -Uz compinit
  compinit
  PROMPT='%n@%m %~ %# '
fi

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='nvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch $(uname -m)"

# Set personal aliases, overriding those provided by Oh My Zsh libs,
# plugins, and themes. Aliases can be placed here, though Oh My Zsh
# users are encouraged to define aliases within a top-level file in
# the $ZSH_CUSTOM folder, with .zsh extension. Examples:
# - $ZSH_CUSTOM/aliases.zsh
# - $ZSH_CUSTOM/macos.zsh
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh || "$ZSH_THEME" != powerlevel10k/powerlevel10k || ! -f "$ZSH/oh-my-zsh.sh" ]] || source ~/.p10k.zsh

# ============================================
# ПЕРЕМЕННЫЕ И АЛИАСЫ
# ============================================

export PATH="${PATH}:${HOME}/.local/bin/"
typeset -g POWERLEVEL9K_INSTANT_PROMPT=quiet

# Install Obsidian / Yandex Music separately; do not disable their sandbox.
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias ~='cd ~'
alias lang='setxkbmap us,ru -option grp:alt_shift_toggle'
alias cl='clear'
alias sp='loginctl poweroff'
command -v tetro-tui >/dev/null && alias tetris='tetro-tui'
alias ls='lsd'
alias l='lsd -l'
alias la='lsd -a'
alias lla='lsd -la'
alias lt='lsd --tree'
alias n='nvim'

# ============================================
# УПРАВЛЕНИЕ ОБОЯМИ И ЦВЕТАМИ (Pywal)
# ============================================

change_wall() {
    "$HOME/.local/bin/change-wall" "$@"
}
random_wall() {
    "$HOME/.local/bin/random-wallpaper"
}

alias wallriwer='change_wall $HOME/Pictures/wallpapers/mounts_and_riwer.png'
alias wallferari='change_wall $HOME/Pictures/wallpapers/Ferrari.jpg'
alias wallgtr='change_wall $HOME/Pictures/wallpapers/GTR.jpg'
alias wallkatana='change_wall $HOME/Pictures/wallpapers/Katana.jpg'
alias wallsupra='change_wall $HOME/Pictures/wallpapers/Supra.jpg'
alias wallmah='change_wall $HOME/Pictures/wallpapers/Mahoraga.png'
alias wallbeach='change_wall $HOME/Pictures/wallpapers/Beach.png'
alias wallmount='change_wall $HOME/Pictures/wallpapers/Mountain-2.jpg'
alias walleve='change_wall $HOME/Pictures/wallpapers/evernight.png'
alias wallt='change_wall $HOME/Pictures/wallpapers/ryo_2.png'
alias wallkrd='change_wall $HOME/Pictures/wallpapers/krd.png'
alias wallhor='change_wall $HOME/Pictures/wallpapers/horizon-2.png'
alias wallfog='change_wall $HOME/Pictures/wallpapers/foggy-city.png'
alias walljap='change_wall $HOME/Pictures/wallpapers/japan-alley.png'
alias randw='random_wall'

command -v pokemon-colorscripts >/dev/null && pokemon-colorscripts -r
