function bwrestoreattachments --description "Re-upload attachments from a bwbackup folder after a bw import"
    if test (count $argv) -lt 1
        echo "Usage: bwrestoreattachments <path-to-backup-attachments-folder>"
        return 1
    end
    if test -z "$BW_SESSION"
        echo "No active session. Run bwunlock first (on the TARGET account, after bw import)."
        return 1
    end

    set -l attach_dir $argv[1]
    if not test -d $attach_dir
        echo "Folder not found: $attach_dir"
        return 1
    end

    bw sync --session $BW_SESSION --nointeraction >/dev/null 2>&1

    set -l restored_count 0
    set -l failed_count 0

    for item_folder in $attach_dir/*/
        set -l item_folder (string trim -r -c / -- $item_folder)
        set -l name_file "$item_folder/_item_name.txt"

        if not test -f $name_file
            echo "Skipping $item_folder (no _item_name.txt found -- backup predates this feature?)"
            continue
        end

        set -l item_name (cat $name_file)

        # Find the item by name in the (already-imported) target vault.
        set -l matches (bw list items --search $item_name --session $BW_SESSION --nointeraction | jq -r --arg n "$item_name" '.[] | select(.name == $n) | .id')

        set -l match_count (count $matches)

        if test $match_count -eq 0
            echo "No item named '$item_name' found in target vault -- skipping (restore it manually)."
            set failed_count (math $failed_count + 1)
            continue
        else if test $match_count -gt 1
            echo "Multiple items named '$item_name' found -- ambiguous, skipping (attach manually)."
            set failed_count (math $failed_count + 1)
            continue
        end

        set -l new_item_id $matches[1]

        for file in $item_folder/*
            set -l base (basename $file)
            if test "$base" = "_item_name.txt"
                continue
            end
            bw create attachment --file $file --itemid $new_item_id --session $BW_SESSION --nointeraction >/dev/null 2>&1
            if test $status -eq 0
                echo "Reattached '$base' to '$item_name'"
                set restored_count (math $restored_count + 1)
            else
                echo "Failed to reattach '$base' to '$item_name'"
                set failed_count (math $failed_count + 1)
            end
        end
    end

    echo "Done. $restored_count file(s) reattached, $failed_count issue(s)."
end
