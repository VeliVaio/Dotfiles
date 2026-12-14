# ~/.bashrc: executed by bash(1) for non-login shells.
# see /usr/share/doc/bash/examples/startup-files (in the package bash-doc)
# for examples

# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

# don't put duplicate lines or lines starting with space in the history.
# See bash(1) for more options
HISTCONTROL=ignoreboth

# append to the history file, don't overwrite it
shopt -s histappend

# for setting history length see HISTSIZE and HISTFILESIZE in bash(1)
HISTSIZE=1000
HISTFILESIZE=2000

# check the window size after each command and, if necessary,
# update the values of LINES and COLUMNS.
shopt -s checkwinsize

# If set, the pattern "**" used in a pathname expansion context will
# match all files and zero or more directories and subdirectories.
#shopt -s globstar

# make less more friendly for non-text input files, see lesspipe(1)
[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# set variable identifying the chroot you work in (used in the prompt below)
if [ -z "${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
    debian_chroot=$(cat /etc/debian_chroot)
fi

# set a fancy prompt (non-color, unless we know we "want" color)
case "$TERM" in
    xterm-color|*-256color) color_prompt=yes;;
esac

# uncomment for a colored prompt, if the terminal has the capability; turned
# off by default to not distract the user: the focus in a terminal window
# should be on the output of commands, not on the prompt
#force_color_prompt=yes

if [ -n "$force_color_prompt" ]; then
    if [ -x /usr/bin/tput ] && tput setaf 1 >&/dev/null; then
	# We have color support; assume it's compliant with Ecma-48
	# (ISO/IEC-6429). (Lack of such support is extremely rare, and such
	# a case would tend to support setf rather than setaf.)
	color_prompt=yes
    else
	color_prompt=
    fi
fi

if [ "$color_prompt" = yes ]; then
    PS1='${debian_chroot:+($debian_chroot)}\[\033[01;32m\]veli@vaio\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ '
else
    PS1='${debian_chroot:+($debian_chroot)}veli@vaio:\w\$ '
fi
unset color_prompt force_color_prompt

# If this is an xterm set the title to user@host:dir
case "$TERM" in
xterm*|rxvt*)
    PS1="\[\e]0;${debian_chroot:+($debian_chroot)}veli@vaio: \w\a\]$PS1"
    ;;
*)
    ;;
esac

# enable color support of ls and also add handy aliases
if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias ls='ls --color=auto'
    #alias dir='dir --color=auto'
    #alias vdir='vdir --color=auto'

    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
fi

# colored GCC warnings and errors
#export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'

# some more ls aliases
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'

# Add an "alert" alias for long running commands.  Use like so:
#   sleep 10; alert
alias alert='notify-send --urgency=low -i "$([ $? = 0 ] && echo terminal || echo error)" "$(history|tail -n1|sed -e '\''s/^\s*[0-9]\+\s*//;s/[;&|]\s*alert$//'\'')"'

# Alias definitions.
# You may want to put all your additions into a separate file like
# ~/.bash_aliases, instead of adding them here directly.
# See /usr/share/doc/bash-doc/examples in the bash-doc package.

if [ -f ~/.bash_aliases ]; then
    . ~/.bash_aliases
fi

# enable programmable completion features (you don't need to enable
# this, if it's already enabled in /etc/bash.bashrc and /etc/profile
# sources /etc/bash.bashrc).
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi

ytm() { nohup flatpak run com.google.Chrome --app=https://music.youtube.com >/dev/null 2>&1 & }
export PATH="$HOME/.local/bin:$PATH"

### Tokyo Night Git PS1
__git_ps1_tn() {
  local branch
  branch=$(git symbolic-ref --short HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null)
  [ -z "$branch" ] && return
  if [ -n "$(git status --porcelain 2>/dev/null)" ]; then
    printf "\033[48;2;224;175;104;38;2;65;72;104m\033[48;2;224;175;104;38;2;26;27;38m  %s ✗ \033[0;38;2;224;175;104m\033[0m" "$branch"
  else
    printf "\033[48;2;158;206;106;38;2;65;72;104m\033[48;2;158;206;106;38;2;26;27;38m  %s ✓ \033[0;38;2;158;206;106m\033[0m" "$branch"
  fi
}

__ps1_end_cap() {
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || printf "\033[38;2;65;72;104m\033[0m"
}

PS1='\[\e]0;veli@vaio: \w\a\]\n\[\033[38;2;122;162;247m\]╭─\[\033[38;2;122;162;247m\]\[\033[48;2;122;162;247;38;2;26;27;38m\] veli@vaio \[\033[48;2;65;72;104;38;2;122;162;247m\]\[\033[48;2;65;72;104;38;2;192;202;245m\] \w \[\033[0m\]$(__ps1_end_cap)$(__git_ps1_tn)\n\[\033[38;2;122;162;247m\]╰─❯\[\033[0m\] '

# Snelle map-navigatie zonder 'cd' te typen
shopt -s autocd

alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias ~='cd ~'
alias -- -='cd -'

# eza aliassen (ls, ll, lt)
alias ls='eza --icons --group-directories-first'
alias ll='eza -la --icons --group-directories-first --git'
alias lt='eza --tree --level=2 --icons'

# Systeemupdate shortcut (apt + flatpak indien aanwezig)
sysup() {
    sudo apt update && sudo apt upgrade -y && sudo apt autoremove -y
    command -v flatpak >/dev/null && flatpak update -y
}

# Systeemupdate shortcut (apt + flatpak indien aanwezig)
sysup() {
    sudo apt update && sudo apt upgrade -y && sudo apt autoremove -y
    command -v flatpak >/dev/null && flatpak update -y
}

vfetch() {
    python3 "$HOME/Projects/vfetch/vfetch.py" "$@"
}
