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

source $ZSH/oh-my-zsh.sh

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
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# ============================================
# ПЕРЕМЕННЫЕ И АЛИАСЫ
# ============================================

export PATH="${PATH}:${HOME}/.local/bin/"
typeset -g POWERLEVEL9K_INSTANT_PROMPT=quiet

alias obsidian='~/Downloads/Obsidian-1.12.7.AppImage --no-sandbox --ozone-platform=x11'
alias ym='/opt/Яндекс\ Музыка/yandexmusic --no-sandbox --disable-gpu --ozone-platform=x11'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias ~='cd ~'
alias lang='setxkbmap us,ru -option grp:alt_shift_toggle'
alias cl='clear'
alias sp='sudo poweroff'
alias tetris='tetro-tui'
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
    if [ -z "$1" ]; then
        echo "Использование: change_wall /путь/к/картинке"
        return 1
    fi
    [ ! -f "$1" ] && echo "❌ Файл не найден: $1" && return 1

    # Останавливаем Picom (чтобы не мешал)
    killall picom 2>/dev/null

    # Ставим обои
    xwallpaper --stretch "$1" 2>/dev/null

    # Генерируем цвета через pywal
    wal -ni "$1" 2>/dev/null

    # Обновляем Alacritty
    ~/bin/update-alacritty-pywal

    # Применяем цвета к текущему терминалу
    if [ -f ~/.cache/wal/colors.sh ]; then
        source ~/.cache/wal/colors.sh
        echo -ne "\e]P0${color0}\e]P1${color1}\e]P2${color2}\e]P3${color3}\e]P4${color4}\e]P5${color5}\e]P6${color6}\e]P7${color7}"
        echo -ne "\e]P8${color8}\e]P9${color9}\e]PA${color10}\e]PB${color11}\e]PC${color12}\e]PD${color13}\e]PE${color14}\e]PF${color15}"
        echo "✅ Обои и цвета обновлены!"
    fi

    # Запускаем Picom обратно
    picom --config ~/.config/picom/picom.conf &
}

random_wall() {
    WALL=$(find /home/vlad/wallpapers -type f \( -iname "*.jpg" -o -iname "*.png" -o -iname "*.jpeg" \) 2>/dev/null | shuf -n 1)
    [ -n "$WALL" ] && change_wall "$WALL" || echo "❌ Нет картинок в /home/vlad/wallpapers/"
}

alias wallriwer='change_wall /home/vlad/wallpapers/mounts_and_riwer.png'
alias wallferari='change_wall /home/vlad/wallpapers/Ferrari.jpg'
alias wallgtr='change_wall /home/vlad/wallpapers/GTR.jpg'
alias wallkatana='change_wall /home/vlad/wallpapers/Katana.jpg'
alias wallsupra='change_wall /home/vlad/wallpapers/Supra.jpg'
alias wallmah='change_wall /home/vlad/wallpapers/Mahoraga.png'
alias wallbeach='change_wall /home/vlad/wallpapers/Beach.png'
alias wallmount='change_wall /home/vlad/wallpapers/Mountain-2.jpg'
alias walleve='change_wall /home/vlad/wallpapers/evernight.png'
alias wallt='change_wall /home/vlad/wallpapers/ryo_2.png'
alias wallkrd='change_wall /home/vlad/wallpapers/krd.png'
alias wallwind='change_wall /home/vlad/wallpapers/Windows.jpeg'
alias wallhor='change_wall /home/vlad/wallpapers/horizon-2.png'
alias wallfog='change_wall /home/vlad/wallpapers/foggy-city.png'
alias walljap='change_wall /home/vlad/wallpapers/japan-alley.png'
alias randw='random_wall'

# Автоматическая загрузка цветов при запуске терминала
if [ -f ~/.cache/wal/colors.sh ]; then
    source ~/.cache/wal/colors.sh
    echo -ne "\e]P0${color0}\e]P1${color1}\e]P2${color2}\e]P3${color3}\e]P4${color4}\e]P5${color5}\e]P6${color6}\e]P7${color7}"
    echo -ne "\e]P8${color8}\e]P9${color9}\e]PA${color10}\e]PB${color11}\e]PC${color12}\e]PD${color13}\e]PE${color14}\e]PF${color15}"
fi

pokemon-colorscripts -r
