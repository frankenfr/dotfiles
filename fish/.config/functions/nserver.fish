function nserver --wraps="echo 'nameserver 172.16.81.1' | sudo tee  /etc/resolv.conf /dev/null" --wraps="echo 'nameserver 192.168.55.1'\\n'nameserver 172.16.81.1' | sudo tee  /etc/resolv.conf /dev/null" --description "alias nserver=echo 'nameserver 192.168.55.1'\\n'nameserver 172.16.81.1' | sudo tee  /etc/resolv.conf /dev/null"
    echo 'nameserver 192.168.55.1'\n'nameserver 172.16.81.1' | sudo tee  /etc/resolv.conf /dev/null $argv
end
