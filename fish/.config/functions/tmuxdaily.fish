function tmuxdaily --description 'Start (or attach to) a tmux session per project in ~/Projects'
    # Usage:
    #   tmuxdaily            -> session "Work"    in ~/Projects
    #   tmuxdaily homelab    -> session "homelab" in ~/Projects/homelab
    #   tmuxdaily .          -> session named after the current directory
    #   tmuxdaily ~/some/dir -> session named after that directory
    set -l projects_root ~/Projects
    set -l nowdate (date +'%d-%m-%Y')
    set -l work_dir $projects_root
    set -l session Work

    if set -q argv[1]
        # Starts with . / ~ or contains a / -> treat it as a path,
        # otherwise as a project name inside ~/Projects
        if string match -qr '^[./~]|/' -- $argv[1]; and test -d "$argv[1]"
            set work_dir (path resolve "$argv[1]")
        else if not string match -qr '^[./~]|/' -- $argv[1]; and test -d "$projects_root/$argv[1]"
            set work_dir (path resolve "$projects_root/$argv[1]")
        else
            echo "tmuxdaily: no project '$argv[1]' in $projects_root" >&2
            echo "Projects: "(string join ', ' (path basename $projects_root/*/)) >&2
            return 1
        end
        # tmux doesn't allow '.' or ':' in session names
        set session (string replace -ra '[.:]' '_' (path basename $work_dir))
    end

    # '=' = exact name match (otherwise "home" would match "homelab")
    if not tmux has-session -t "=$session" 2>/dev/null
        # -P -F '#{window_id}' prints the unique id of each new window,
        # so nothing depends on base-index / pane-base-index numbering.

        # ── Window 1: two shells, top/bottom ──────────────────────────
        set -l win1 (tmux new-session -d -s $session -n shell -c $work_dir -P -F '#{window_id}')
        tmux split-window -v -t $win1 -c $work_dir
        echo "Created session: $session in $work_dir ($nowdate)"

        # ── Window 2: same layout, two shells top/bottom ──────────────
        #    Neovim + neo-tree: prefix + S (popup, see ~/.tmux.conf)
        set -l win2 (tmux new-window -t "=$session:" -n code -c $work_dir -P -F '#{window_id}')
        tmux split-window -v -t $win2 -c $work_dir
        tmux select-pane -t "$win2.{top}"

        # Start in window 1, top pane
        tmux select-window -t $win1
        tmux select-pane -t "$win1.{top}"
    end

    # Attach, or switch if we're already inside tmux
    if set -q TMUX
        tmux switch-client -t "=$session"
    else
        tmux attach-session -t "=$session"
    end
end
