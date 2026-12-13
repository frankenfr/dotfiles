function resolvstatus --wraps="resolvectl status | sed -n '/Link /,/^\$/p'" --description "alias resolvstatus=resolvectl status | sed -n '/Link /,/^\$/p'"
    resolvectl status | sed -n '/Link /,/^$/p' $argv
end
