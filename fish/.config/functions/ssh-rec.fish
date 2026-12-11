function ssh-rec --description 'SSH to a host and record the session with asciinema'
    if test (count $argv) -eq 0
        echo "Usage: ssh-rec [ssh options] user@host" >&2
        return 1
    end

    set -l outdir ~/Pictures/Asciinema
    if not mkdir -p $outdir
        echo "Cannot use $outdir (is the drive mounted?)" >&2
        return 1
    end

    # Name the file after the host (last argument) and the date/time
    set -l host (string replace -r '^.*@' '' -- $argv[-1])
    set -l file $outdir/ssh-$host-(date +%F_%H-%M-%S).cast

    # Build the command string with each argument safely quoted
    set -l cmd ssh
    for a in $argv
        set cmd "$cmd '"(string replace -a "'" "'\\''" -- $a)"'"
    end
    asciinema rec --command $cmd $file
  # asciinema rec --idle-time-limit 2 --command $cmd $file
end
