function flc --wraps="systemd-resolve --flush-caches" --description "alias flc systemd-resolve --flush-caches"
    systemd-resolve --flush-caches $argv
end
