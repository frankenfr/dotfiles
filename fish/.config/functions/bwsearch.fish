function bwsearch --description "Search Bitwarden vault items by name/URI. Add -a to include attachment details."
    set -l show_attachments 0
    set -l argv_filtered

    for a in $argv
        if test "$a" = "-a"
            set show_attachments 1
        else
            set -a argv_filtered $a
        end
    end

    if test (count $argv_filtered) -lt 1
        echo "Usage: bwsearch [-a] <search term>"
        echo "  -a  also list each item's attachments (id, fileName, size)"
        return 1
    end
    if test -z "$BW_SESSION"
        echo "No active session. Run bwunlock first."
        return 1
    end

    set -l term (string join ' ' -- $argv_filtered)
    set -l items_json (bw list items --search $term --session $BW_SESSION --nointeraction)

    if test "$items_json" = "[]" -o -z "$items_json"
        echo "No items found matching '$term'."
        return 1
    end

    if test $show_attachments -eq 1
        echo $items_json | jq '.[] | {id, name, attachments: ((.attachments // []) | map({id, fileName, sizeName}))}'
    else
        echo $items_json | jq '.[] | {id, name}'
    end
end
