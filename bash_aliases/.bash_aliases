# User specific aliases and functions

# Tijdelijk Work
# jc="/home/$USER/Documents/Work/Confluence/json/WI-policies_child_pages.json"
# jw="/home/$USER/Documents/Work/Confluence/json/WI-policies_without.json"

# flatpak application shortcuts
# alias hx="flatpak run com.helix_editor.Helix"
# alias librewolf="mullvad-exclude flatpak run io.gitlab.librewolf-community &"
# alias mullv="mullvad-exclude"
alias python="python3"

alias pip="pip3"
alias vi="nvim"
alias codium="flatpak run com.vscodium.codium"

# man page altenative
# #=>>>  tldr   <<<=#

# tijdelijk lab aliases
##############
#if [ ! -S ~/.ssh/ssh_auth_sock ]; then
#    echo "'ssh-agent' has not been started since the last reboot." \
#         "Starting 'ssh-agent' now."
#    eval "$(ssh-agent -s)"
#    ln -sf "$SSH_AUTH_SOCK" ~/.ssh/ssh_auth_sock
#fi
#export SSH_AUTH_SOCK=~/.ssh/ssh_auth_sock
# see if any key files are already added to the ssh-agent, and if not, add them
#ssh-add -l > /dev/null
#if [ "$?" -ne "0" ]; then
#    echo "No ssh keys have been added to your 'ssh-agent' since the last" \
#         "reboot. Adding default keys now."
#    ssh-add
#fi

alias ld='eza -l'
alias lf='eza -lF --color=always | grep -v /'
alias lh='eza -dl * --group-directories-first'
# alias ll='eza -al --group-directories-first'
# alias ls='eza -alF --color=always --sort=size | grep -v /'
# alias lt='eza -al --sort=modified'
alias tree='eza -T -d'

# eza (better `ls`)
alias l="eza --icons"
alias ls="eza --icons"
alias ll="eza -lg --icons"
alias la="eza -lag --icons"
alias lt="eza -lTg --icons"
alias lt1="eza -lTg --level=1 --icons"
alias lt2="eza -lTg --level=2 --icons"
alias lt3="eza -lTg --level=3 --icons"
alias lta="eza -lTag --icons"
alias lta1="eza -lTag --level=1 --icons"
alias lta2="eza -lTag --level=2 --icons"
alias lta3="eza -lTag --level=3 --icons"




alias cato='/usr/bin/cat'
alias cat='/usr/bin/batcat'
alias catp='/usr/bin/batcat -p'
alias fd='fdfind'
alias asci='asciinema'



#############
alias ffaa="firefox about:about"
alias ffac="firefox about:config"
alias ffnt="firefox --new-tab"
alias ffp="firefox --profile"
alias ffsm="firefox --safe-mode"
# nohup firefox &>/tmp/firefox.log &

alias chown='chown --preserve-root'
alias chmod='chmod --preserve-root'
alias chgrp='chgrp --preserve-root'

alias nowdate='date +"%d-%m-%Y"'
###########
# alias vpn70='sudo openvpn --auth-nocache --config ~/.remote/blackwall-UDP4-10446-config.ovpn --auth-user-pass ~/.remote/secretvpn70 --log-append ~/.remote/openvpn.log --verb 4' # only SSH prt 22
# alias vpn80='sudo openvpn --auth-nocache --config ~/.remote/blackwall-UDP4-11948-config.ovpn --auth-user-pass ~/.remote/secretvpn80 --log-append ~/.remote/openvpn.log --verb 4'
alias TT=$(date +%y-%m-%d_%H)

alias scr='cmatrix -nsu 30'
#alias virtualenv='virtualenv venv --pip=embed --setuptools=embed --wheel=embed --no-periodic-update'
alias tmx2='/home/frankefr/Documents/_Projects/scripts/starttmux02.sh'
alias tmx1='/home/frankefr/Documents/_Projects/scripts/starttmux01.sh'

alias resolutions="xrandr | awk -F'[ +]' '/primary/{print $4}'"
alias b='cd -'
alias c='clear'
alias hc='history -c'
alias histg="history | grep"
alias less='less -S'
alias ipa='ip a | grep inet'

## file type count
alias ftc='ls | rev | cut -d'.' -f1 | rev | sort | uniq -c'

## personal ##

alias lo='ls'
alias lao='ls -a'
alias lslo='ls -lhFA | less'

## alias cd..="cd .."
## alias ..="cd .."

alias cp='cp -i'

alias egrep='egrep --color'
alias fgrep='fgrep --color'
alias grep='grep --color'
alias cgrep='egrep -v "^#|^$"'
# github
alias graph='git log --all --decorate --oneline --graph'

# ssh daemon
alias sshe='eval "$(ssh-agent -s)"'

# System specials

alias geluid='pactl info'

alias free="free -mt"

alias ps="ps auxf"

alias df="df -Tha -x squashfs -x tmpfs -x devtmpfs --total"

alias du="du -ach | sort -h"

alias cleanl='sudo find /var/log -type f -name "*.log.*" -exec rm -f {} \;'

alias mkdir="mkdir -pv"
alias mv='mv -i'
alias rd='rmdir'
alias rm='rm -i'

# some more aliases
alias mount="mount | column -t"
alias extip="curl ifconfig.me"
alias mull="curl https://am.i.mullvad.net/json | jq "
alias co1="curl ifconfig.co"
alias co2="curl ifconfig.co/country"
alias co3="curl ifconfig.co/city"
alias co4="curl ipinfo.io" # vpn == "AS39351 31173 Services AB"
alias co5="curl ipinfo.io/org"
alias co6="curl ipinfo.io/country"
alias wget="wget -c"
alias ports='netstat -tulanp'

alias speedtest="curl -s https://raw.githubusercontent.com/sivel/speedtest-cli/master/speedtest.py | python3 -"
alias mem5="ps auxf | sort -nr -k 4 | head -5"
alias jprox="ssh -X -J 4gb8 prox"
alias jce="ssh -J 4gb8 blackwall-ce"
alias jchrom="ssh -X 4gb8 chromium &"
alias tobash="sudo chsh $USER -s /bin/bash && echo 'Log out and log back in for change to take effect.'"
alias tozsh="sudo chsh $USER -s /bin/zsh && echo 'Log out and log back in for change to take effect.'"
alias tofish="sudo chsh $USER -s /bin/fish && echo 'Log out and log back in for change to take effect.'"
