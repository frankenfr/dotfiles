function hermes-backup --description 'Manual backup of Hermes data + stack secrets (not covered by git)'
    argparse 'w/with-webui' 'k/keep=' 'h/help' -- $argv
    or return 1

    if set -q _flag_help
        echo "Usage: hermes-backup [-w|--with-webui] [-k|--keep N]"
        echo ""
        echo "  Backs up what is NOT in git: hermes-data (memory, sessions, skills, config, .env)"
        echo "  and the stack .env. Hermes is stopped briefly for a consistent copy."
        echo ""
        echo "  -w, --with-webui   also back up Open WebUI data (./data: chats, users, settings; caches skipped)"
        echo "  -k, --keep N       number of backups to keep (default: 10)"
        return 0
    end

    # --- Settings ------------------------------------------------------------
    set -l stack /mnt/Extradrive/Vscodium_projects/my-projects/docker/Ollama-open_webui
    set -l dest ~/Backups/ai-stack
    set -l keep 10
    set -q _flag_keep; and set keep $_flag_keep

    if not string match -qr '^[1-9][0-9]*$' -- $keep
        echo "✗ --keep must be a positive number" >&2
        return 1
    end

    # --- Pre-checks ----------------------------------------------------------
    if not test -d $stack/hermes-data
        echo "✗ Stack not found: $stack" >&2
        return 1
    end
    if not docker info >/dev/null 2>&1
        echo "✗ Docker is not reachable" >&2
        return 1
    end

    set -l items hermes-data .env
    set -l containers hermes
    if set -q _flag_with_webui
        set -a items data
        set -a containers open-webui
    end

    mkdir -p $dest
    chmod 700 $dest

    set -l stamp (date +%Y-%m-%d_%H%M%S)
    set -l archive $dest/ai-stack_$stamp.tar.gz

    # --- Stop running containers (only the ones that were running) ----------
    set -l stopped
    for c in $containers
        if test (docker inspect -f '{{.State.Running}}' $c 2>/dev/null) = true
            echo "⏸  Stopping $c ..."
            docker stop $c >/dev/null
            and set -a stopped $c
        end
    end

    # --- Create archive ------------------------------------------------------
    echo "📦 Creating $archive"
    # Caches are skipped: they are re-downloadable (models, uv, Chromium scratch)
    # and Open WebUI's cache is root-owned, which would make tar fail.
    tar -C $stack \
        --exclude='*.sock' \
        --exclude='SingletonSocket' \
        --exclude='*.lock' \
        --exclude='.locks' \
        --exclude='hermes-data/cache' \
        --exclude='data/cache' \
        -czf $archive $items
    set -l tar_status $status

    # --- Always restart what we stopped -------------------------------------
    for c in $stopped
        docker start $c >/dev/null
        and echo "▶  Started $c"
        or echo "✗ Could not start $c — check: docker compose ps" >&2
    end

    # --- Verify --------------------------------------------------------------
    # GNU tar: 0 = ok, 1 = some files changed while reading (warning), 2 = fatal
    if test $tar_status -ge 2
        echo "✗ tar failed (exit $tar_status). If it's a permission error on ./data, run with sudo or fix ownership." >&2
        rm -f $archive
        return 1
    end
    if not tar -tzf $archive >/dev/null 2>&1
        echo "✗ Archive is unreadable, removed: $archive" >&2
        rm -f $archive
        return 1
    end
    chmod 600 $archive

    set -l size (du -h $archive | string split -f1 \t)
    set -l files (tar -tzf $archive | count)
    echo "✅ Backup OK: $archive ($size, $files entries)"
    test $tar_status -eq 1; and echo "   (note: some files changed during backup — usually harmless)"

    # --- Retention: names sort chronologically, oldest first ----------------
    set -l all $dest/ai-stack_*.tar.gz
    set -l total (count $all)
    if test $total -gt $keep
        set -l remove_count (math $total - $keep)
        for f in $all[1..$remove_count]
            rm -f $f
            and echo "🗑  Removed old backup: "(basename $f)
        end
    end
    echo "   Kept: "(math "min($total, $keep)")" backup(s) in $dest"
end
