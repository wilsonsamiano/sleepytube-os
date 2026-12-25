# SleepyTube OS bashrc
[[ -f /etc/profile.d/sleepytube-agents.sh ]] && source /etc/profile.d/sleepytube-agents.sh
[[ $- != *i* ]] && return
alias ll='ls -la --color=auto'
PS1='[\u@\h \W]\$ '
