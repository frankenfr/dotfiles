function gitleaks-audit --description "Scan the current git repo (history and files git could commit) for secrets, and check its remotes"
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

    # Only scan files git could commit: tracked, or untracked and not ignored.
    # Ignored data (models, databases, .env) can be many GB and never gets pushed.
    # Gitleaks can't read .gitignore, so scan a private temporary copy of those files.
    echo "Scanning files git could commit in $root ..."
    set -l copy (mktemp -d)
    or return 2
    set -l start $PWD
    builtin cd $root
    for file in (git ls-files -z --cached --others --exclude-standard | find -files0-from - -type f -size +10239k -not -path '*/.git/*' 2>/dev/null)
        echo "  skipped, 10 MB or larger: $file" >&2
    end
    git ls-files -z --cached --others --exclude-standard \
        | find -files0-from - -type f -size -10240k -not -path '*/.git/*' -print0 2>/dev/null \
        | tar --create --null --files-from - | tar --extract --directory $copy
    set -l copy_status $pipestatus
    builtin cd $copy
    gitleaks dir . -v --redact
    set -l files_status $status
    builtin cd $start
    rm -rf $copy
    # find (2nd) also fails on tracked files that were deleted, which is harmless
    if test $copy_status[1] -ne 0 -o $copy_status[3] -ne 0 -o $copy_status[4] -ne 0
        echo "  Some files could not be read, so this scan is incomplete." >&2
        set files_status 1
    end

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
    echo "Audit finished: no leaks in the history, in files git could commit, or in the remotes."
end
