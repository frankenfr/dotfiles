# Defined via `source`
function du --description 'alias du=du -ach | sort -h'
    command du -ach | sort -h $argv
end
