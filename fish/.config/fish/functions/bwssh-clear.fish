function bwssh-clear --description "Remove all SSH keys from ssh-agent"
    ssh-add -D
    echo "All SSH keys removed from agent."
end

