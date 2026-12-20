function gitleaks-audit --description "Scan the current git repo (history and working tree) for secrets"
    set -l root (git rev-parse --show-toplevel 2>/dev/null)
    if test -z "$root"
        echo "Not inside a git repository, nothing scanned." >&2
        return 2
    end

    # Gitleaks can't read a custom format.pretty, so use the default for this function only
    set -lx GIT_CONFIG_COUNT 1
    set -lx GIT_CONFIG_KEY_0 format.pretty
    set -lx GIT_CONFIG_VALUE_0 medium

    echo "Scanning git history of $root ..."
    gitleaks git $root -v --redact
    set -l history_status $status

    echo "Scanning working tree files of $root ..."
    gitleaks dir $root -v --redact
    set -l files_status $status

    if test $history_status -ne 0 -o $files_status -ne 0
        echo "Gitleaks reported leaks or errors." >&2
        return 1
    end
    echo "Audit finished: no leaks found."
end
