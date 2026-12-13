function bwbackup --description "Backup Bitwarden vault (password-protected JSON + attachments), pruning backups older than 30 days"
    set -l backup_dir "$HOME/Backups/bitwarden"
    set -l retention_days 30

    if test -z "$BW_SESSION"
        echo "No active session. Run bwunlock first."
        return 1
    end

    if not type -q secret-tool
        echo "secret-tool not found. Install libsecret."
        return 1
    end

    # Refresh the local vault cache first. bw list items reads from a
    # local cache that only updates on sync -- without this, recently
    # added items/attachments can be invisible to this script even
    # though they exist on the server.
    echo "Syncing vault..."
    bw sync --session $BW_SESSION --nointeraction >/dev/null 2>&1

    set -l mp (secret-tool lookup service bitwarden object master-password)
    if test -z "$mp"
        echo "Could not retrieve master password from keyring."
        return 1
    end

    mkdir -p $backup_dir

    set -l timestamp (date +%Y-%m-%d_%H%M%S)
    set -l json_file "$backup_dir/bw_backup_$timestamp.json"
    set -l attach_dir "$backup_dir/bw_backup_$timestamp-attachments"

    echo "Exporting password-protected vault backup to $json_file ..."
    bw export --format encrypted_json --password $mp --session $BW_SESSION --nointeraction --output $json_file
    set -l export_status $status
    set -e mp

    if test $export_status -ne 0
        echo "Vault export failed."
        return 1
    end

    echo "Downloading attachments..."
    mkdir -p $attach_dir

    set -l items_json (bw list items --session $BW_SESSION --nointeraction)
    set -l records (echo $items_json | jq -r '
        .[] | select(.attachments != null) | . as $parent |
        .attachments[] | "\($parent.id)\t\($parent.name)\t\(.id)\t\(.fileName)"
    ')

    set -l attachment_count 0
    for line in $records
        if test -z "$line"
            continue
        end
        set -l parts (string split \t -- $line)
        set -l item_id $parts[1]
        set -l item_name $parts[2]
        set -l att_id $parts[3]
        set -l filename $parts[4]

        mkdir -p "$attach_dir/$item_id"
        # Record the item's name alongside its (old, account-specific)
        # id -- after a restore into a different account, item ids are
        # regenerated, so a restore script needs the name to find the
        # right item again.
        echo $item_name > "$attach_dir/$item_id/_item_name.txt"

        bw get attachment $att_id --itemid $item_id --session $BW_SESSION --nointeraction --output "$attach_dir/$item_id/$filename" >/dev/null 2>&1
        if test $status -eq 0
            set attachment_count (math $attachment_count + 1)
        else
            echo "Warning: failed to download attachment '$filename' (item $item_id)"
        end
    end
    echo "Downloaded $attachment_count attachment(s)."

    if test (count (find $attach_dir -mindepth 1)) -eq 0
        rmdir $attach_dir 2>/dev/null
    end

    echo "Pruning backups older than $retention_days days..."
    find $backup_dir -maxdepth 1 -type f -name "bw_backup_*.json" -mtime +$retention_days -print -delete
    find $backup_dir -maxdepth 1 -type d -name "bw_backup_*-attachments" -mtime +$retention_days -print0 | xargs -0 -r rm -rf

    echo "Backup complete: $json_file"
    echo "Restore: bw import bitwardenjson $json_file (prompted for password), then bwrestoreattachments $attach_dir"
end
