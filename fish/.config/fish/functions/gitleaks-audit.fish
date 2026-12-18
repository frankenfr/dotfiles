function gitleaks-audit --description "Scan the current git repo (history and working tree) for secrets"
    set -l root (git rev-parse --show-toplevel 2>/dev/null)
    if test -z "$root"
        echo "Not inside a git repository, nothing scanned." >&2
        return 2
    end

    echo "Scanning git history of $root ..."
    gitleaks detect --source $root -v --log-opts="--all"
    set -l history_status $status

    echo "Scanning working tree files of $root ..."
    gitleaks dir $root -v
    set -l files_status $status

    if test $history_status -ne 0 -o $files_status -ne 0
        echo "Gitleaks reported leaks or errors." >&2
        return 1
    end
    echo "Audit finished: no leaks found."
end
