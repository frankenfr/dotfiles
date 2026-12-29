# docker-update-all: werkt alle draaiende containers bij, behalve databases.
# Gebruikt de bestaande functie docker-update voor het echte werk.
#
# Installatie: ~/.config/fish/functions/docker-update-all.fish
# Gebruik:     docker-update-all --list   (alleen tonen, niets wijzigen)
#              docker-update-all
# --- Translation ---
# docker-update-all: updates all running containers, except databases.
# Uses the existing docker-update function for the actual work.
# 
# Installation: ~/.config/fish/functions/docker-update-all.fish
# Usage:     docker-update-all --list   (only show, do not modify anything)
#              docker-update-all
# Images with one of these words in the name will be skipped; add your own
# Only show the version variable, never the rest (passwords are stored there)

function docker-update-all --description 'Update all running containers except databases'
    argparse l/list -- $argv
    or return 1

    if test (count $argv) -gt 0
        echo "Usage: docker-update-all [--list]" >&2
        echo "For a single container: docker-update CONTAINER" >&2
        return 1
    end

    # Afbeeldingen met een van deze woorden in de naam worden overgeslagen; vul zelf aan
    # Images with one of these words in the name will be skipped; please add to the list.
    set -l db_pattern 'postgres|postgis|pgvector|timescale|mariadb|mysql|percona|mongo|redis|valkey|influxdb|clickhouse|elasticsearch|opensearch|cassandra|couchdb|neo4j|qdrant|weaviate|milvus|mssql'

    set -l names (docker ps --format '{{.Names}}')
    if test (count $names) -eq 0
        echo "No running containers found." >&2
        return 1
    end

    set -l apps
    set -l databases
    for name in $names
        set -l image (docker inspect -f '{{.Config.Image}}' $name)
        if string match -qir -- $db_pattern $image
            # Alleen de versievariabele tonen, nooit de rest (daar staan wachtwoorden in)
            # Only display the version variable, never the rest (as passwords are stored there).
            set -l ver (docker inspect -f '{{range .Config.Env}}{{println .}}{{end}}' $name | string match -r '^(?:PG|POSTGRES|MARIADB|MYSQL|MONGO|REDIS|VALKEY|INFLUXDB|CLICKHOUSE)_VERSION=.+')
            test -n "$ver[1]"; or set ver 'version unknown'
            set -a databases "$name  $image  ($ver[1])"
        else
            set -a apps $name
        end
    end

    if test (count $databases) -gt 0
        echo "Databases, skipped:"
        printf '  %s\n' $databases
    end

    if test (count $apps) -eq 0
        echo "Nothing to update."
        return 0
    end

    echo "To update:"
    printf '  %s\n' $apps

    if set -q _flag_list
        return 0
    end

    docker-update $apps
end
