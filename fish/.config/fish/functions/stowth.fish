# Stow a set of dot‑files directories into your home.
#   stowth dir1 dir2 ...
# The command runs `stow -vSt $HOME dir…`, creating symlinks in $HOME.
function stowth
    stow -vSt $HOME $argv
end

# Remove the symlinks created by stowth.
#   unstowth dir1 dir2 ...
# The command runs `stow -vDt $HOME dir…`, deleting the links.
function unstowth
    stow -vDt $HOME $argv
end
