function labtransfer
    set -l src $argv[1]
    set -l dst $argv[2]
    set -l tmp (mktemp -d)
    rsync -avzP --progress $src $tmp/
    rsync -avzP --progress $tmp/(basename $src) $dst
    rm -rf $tmp
end
