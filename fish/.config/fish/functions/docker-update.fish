
# docker-update: haalt de nieuwste afbeelding op en maakt de container opnieuw aan
# met dezelfde volumes, poorten, omgevingsvariabelen en instellingen.
#
# Installatie: kopieer dit bestand naar ~/.config/fish/functions/docker-update.fish
# Gebruik:     docker-update open-webui
#              docker-update open-webui ollama
# --- Translation ---
# docker-update: retrieves the latest image and recreates the container
# with the same volumes, ports, environment variables, and settings.
#
# Installation: copy this file to ~/.config/fish/functions/docker-update.fish
# Usage:     docker-update open-webui
#              docker-update open-webui ollama

function docker-update --description 'Pull latest image and recreate container(s) with the same settings'
    if test (count $argv) -eq 0
        echo "Usage: docker-update CONTAINER [CONTAINER...]" >&2
        return 1
    end

    set -l failed 0
    for name in $argv
        __docker_update_one $name
        or set failed 1
    end

    # Oude, niet meer gebruikte afbeeldingen opruimen
    # Cleans up old, unused images
    docker image prune -f >/dev/null
    return $failed
end

function __docker_update_one -a name
    if not docker container inspect $name >/dev/null 2>&1
        echo "[$name] container not found" >&2
        return 1
    end

    # Compose-containers via compose bijwerken, volgens hun eigen compose-bestand
    # Updates Compose containers via Compose, according to their own Compose file
    set -l project (docker inspect -f '{{index .Config.Labels "com.docker.compose.project"}}' $name)
    if test -n "$project"; and test "$project" != '<no value>'
        __docker_update_compose $name $project
        return $status
    end

    set -l image (docker inspect -f '{{.Config.Image}}' $name)
    set -l old_id (docker inspect -f '{{.Image}}' $name)
    if string match -q 'sha256:*' -- $image
        echo "[$name] was started from an image ID, not a name; nothing to pull." >&2
        return 1
    end

    # Eerst ophalen: als dit mislukt, blijft alles zoals het is
    # First, pull: if this fails, everything remains as it is
    echo "[$name] pulling $image ..."
    if not docker pull -q $image >/dev/null
        echo "[$name] pull failed, container left unchanged." >&2
        return 1
    end

    set -l new_id (docker image inspect -f '{{.Id}}' $image)
    if test "$old_id" = "$new_id"
        echo "[$name] already up to date."
        return 0
    end

    # --- Instellingen van de huidige container verzamelen ---
    # --- Collects settings from the current container ---
    set -l run_args

    # Volumes (naam:pad) en mappen (bron:pad), met :ro als alleen-lezen
    # Volumes (name:path) and mounts (source:path), with :ro for read-only
    set -l mounts (docker inspect -f '{{range .Mounts}}{{if eq .Type "volume"}}{{.Name}}{{else}}{{.Source}}{{end}}:{{.Destination}}{{if not .RW}}:ro{{end}}{{println}}{{end}}' $name | string match -v '')
    for m in $mounts
        set -a run_args -v $m
    end

    # Poorten, inclusief een specifiek IP-adres zoals 127.0.0.1
    # Ports, including a specific IP address such as 127.0.0.1
    set -l ports (docker inspect -f '{{range $p, $b := .HostConfig.PortBindings}}{{range $b}}{{if and .HostIp (ne .HostIp "0.0.0.0") (ne .HostIp "::")}}{{.HostIp}}:{{end}}{{.HostPort}}:{{$p}}{{println}}{{end}}{{end}}' $name | string match -v '')
    for p in $ports
        set -a run_args -p $p
    end

    # Restart-beleid
    # Restart policy
    set -l policy (docker inspect -f '{{.HostConfig.RestartPolicy.Name}}' $name)
    if test -n "$policy"; and test "$policy" != no
        set -a run_args --restart $policy
    end

    # Alleen zelf ingestelde omgevingsvariabelen (niet de standaardwaarden van de oude afbeelding)
    # Only custom environment variables (not the default values of the old image)
    set -l c_env (docker inspect -f '{{range .Config.Env}}{{println .}}{{end}}' $name | string match -v '')
    set -l i_env (docker image inspect -f '{{range .Config.Env}}{{println .}}{{end}}' $old_id | string match -v '')
    for e in $c_env
        if not contains -- $e $i_env
            set -a run_args -e $e
        end
    end

    # Extra hosts, zoals host.docker.internal:host-gateway
    # Extra hosts, such as host.docker.internal:host-gateway
    for h in (docker inspect -f '{{range .HostConfig.ExtraHosts}}{{println .}}{{end}}' $name | string match -v '')
        set -a run_args --add-host $h
    end

    # Netwerk (als het niet het standaardnetwerk is)
    # Network (if it's not the default network)
    set -l net (docker inspect -f '{{.HostConfig.NetworkMode}}' $name)
    if not contains -- $net default bridge
        set -a run_args --network $net
    end

    # GPU's
    set -l gpus (docker inspect -f '{{len .HostConfig.DeviceRequests}}' $name 2>/dev/null)
    if test -n "$gpus"; and test "$gpus" -gt 0 2>/dev/null
        set -a run_args --gpus all
    end

    # Eigen opstartcommando, alleen als het afwijkt van dat van de afbeelding
    # Custom startup command, only if it differs from the image's default
    set -l cmd_args
    set -l c_cmd (docker inspect -f '{{range .Config.Cmd}}{{println .}}{{end}}' $name | string match -v '')
    set -l i_cmd (docker image inspect -f '{{range .Config.Cmd}}{{println .}}{{end}}' $old_id | string match -v '')
    if test "$c_cmd" != "$i_cmd"
        set cmd_args $c_cmd
    end

    set -l c_ep (docker inspect -f '{{json .Config.Entrypoint}}' $name)
    set -l i_ep (docker image inspect -f '{{json .Config.Entrypoint}}' $old_id)
    if test "$c_ep" != "$i_ep"
        echo "[$name] warning: custom entrypoint is not copied ($c_ep)." >&2
    end

    echo "[$name] settings:"
    printf '         %s\n' $run_args $cmd_args

    if test (count $mounts) -eq 0
        read -l -P "[$name] has no volumes or folders: data inside it will be lost. Continue? [y/N] " answer
        if not string match -qi 'y*' -- $answer
            echo "[$name] skipped."
            return 1
        end
    end

    # --- Wisselen: oude container als reserve bewaren tot de nieuwe draait ---
    # --- Switching: keeps the old container as a backup until the new one is running ---
    set -l backup "$name-old"
    if docker container inspect $backup >/dev/null 2>&1
        echo "[$name] a container named '$backup' already exists; remove it first." >&2
        return 1
    end

    docker stop $name >/dev/null
    docker rename $name $backup

    if docker run -d --name $name $run_args $image $cmd_args >/dev/null
        docker rm $backup >/dev/null   # zonder -v: volumes blijven bestaan # without -v: volumes remain
        echo "[$name] updated."
    else
        echo "[$name] new container failed to start, restoring the old one." >&2
        docker rm -f $name >/dev/null 2>&1
        docker rename $backup $name
        docker start $name >/dev/null
        return 1
    end
end

function __docker_update_compose -a name project
    set -l service (docker inspect -f '{{index .Config.Labels "com.docker.compose.service"}}' $name)
    set -l dir (docker inspect -f '{{index .Config.Labels "com.docker.compose.project.working_dir"}}' $name)
    set -l files (docker inspect -f '{{index .Config.Labels "com.docker.compose.project.config_files"}}' $name | string split ',')
    set -l env_files (docker inspect -f '{{index .Config.Labels "com.docker.compose.project.environment_file"}}' $name | string split ',' | string match -v '' | string match -v '<no value>')

    set -l compose_args -p $project --project-directory $dir
    for f in $files
        if not test -f "$f"
            echo "[$name] compose file not found: $f" >&2
            echo "        Was the folder moved? Run 'docker compose up -d' once in its new folder." >&2
            return 1
        end
        set -a compose_args -f $f
    end
    for e in $env_files
        set -a compose_args --env-file $e
    end

    echo "[$name] Compose project '$project', service '$service' ($files)"

    # Eerst ophalen: als dit mislukt, blijft alles zoals het is
    # First, pull: if this fails, everything remains as it is
    if not docker compose $compose_args pull $service
        echo "[$name] pull failed, container left unchanged." >&2
        return 1
    end

    # Maakt de container alleen opnieuw aan als de afbeelding of configuratie is gewijzigd
    # Only recreates the container if the image or configuration has changed.
    if not docker compose $compose_args up -d $service
        echo "[$name] docker compose up failed, see the message above." >&2
        return 1
    end
    echo "[$name] done."
end
