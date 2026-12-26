function gitleaks-audit --description "Scan the current git repo (history and working tree) for secrets, and check its remotes"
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

    # Remotes: a token in the URL is stored in plain text in .git/config,
    # and an HTTPS remote means pushes don't use your SSH key.
    echo "Checking remotes of $root ..."
    set -l remote_status 0
    for remote in (git -C $root remote)
        set -l url (git -C $root remote get-url $remote)
        if string match -qr '^https?://[^/]*@' -- $url
            echo "  $remote: credentials in the URL (address hidden). Remove them with:" >&2
            echo "    git remote set-url $remote git@github.com:<user>/<repo>.git" >&2
            set remote_status 1
        else if string match -qr '^https?://' -- $url
            echo "  $remote: HTTPS ($url). Fine for pulling; switch to SSH to push with your key."
        else
            echo "  $remote: SSH ($url)"
        end
    end

    if test $history_status -ne 0 -o $files_status -ne 0 -o $remote_status -ne 0
        echo "Gitleaks reported leaks or errors, or a remote holds credentials." >&2
        return 1
    end
    echo "Audit finished: no leaks found."
end
