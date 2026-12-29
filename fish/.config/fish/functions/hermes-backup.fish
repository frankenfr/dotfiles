# docker-update: haalt de nieuwste afbeelding op en maakt de container opnieuw aan
# met dezelfde volumes, poorten, omgevingsvariabelen en instellingen.
#
# Installatie: kopieer dit bestand naar ~/.config/fish/functions/docker-update.fish
# Gebruik:     docker-update open-webui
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
    docker image prune -f >/dev/null
    return $failed
end

function __docker_update_one -a name
    if not docker container inspect $name >/dev/null 2>&1
        echo "[$name] container not found" >&2
        return 1
    end

    # Compose-containers horen via compose bijgewerkt te worden
    set -l project (docker inspect -f '{{index .Config.Labels "com.docker.compose.project"}}' $name)
    if test -n "$project"; and test "$project" != '<no value>'
        echo "[$name] is managed by Docker Compose (project '$project')." >&2
        echo "        Run in its folder: docker compose pull; and docker compose up -d" >&2
        return 1
    end

    set -l image (docker inspect -f '{{.Config.Image}}' $name)
    set -l old_id (docker inspect -f '{{.Image}}' $name)
    if string match -q 'sha256:*' -- $image
        echo "[$name] was started from an image ID, not a name; nothing to pull." >&2
        return 1
    end

    # Eerst ophalen: als dit mislukt, blijft alles zoals het is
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
    set -l run_args

    # Volumes (naam:pad) en mappen (bron:pad), met :ro als alleen-lezen
    set -l mounts (docker inspect -f '{{range .Mounts}}{{if eq .Type "volume"}}{{.Name}}{{else}}{{.Source}}{{end}}:{{.Destination}}{{if not .RW}}:ro{{end}}{{println}}{{end}}' $name | string match -v '')
    for m in $mounts
        set -a run_args -v $m
    end

    # Poorten, inclusief een specifiek IP-adres zoals 127.0.0.1
    set -l ports (docker inspect -f '{{range $p, $b := .HostConfig.PortBindings}}{{range $b}}{{if and .HostIp (ne .HostIp "0.0.0.0") (ne .HostIp "::")}}{{.HostIp}}:{{end}}{{.HostPort}}:{{$p}}{{println}}{{end}}{{end}}' $name | string match -v '')
    for p in $ports
        set -a run_args -p $p
    end

    # Restart-beleid
    set -l policy (docker inspect -f '{{.HostConfig.RestartPolicy.Name}}' $name)
    if test -n "$policy"; and test "$policy" != no
        set -a run_args --restart $policy
    end

    # Alleen zelf ingestelde omgevingsvariabelen (niet de standaardwaarden van de oude afbeelding)
    set -l c_env (docker inspect -f '{{range .Config.Env}}{{println .}}{{end}}' $name | string match -v '')
    set -l i_env (docker image inspect -f '{{range .Config.Env}}{{println .}}{{end}}' $old_id | string match -v '')
    for e in $c_env
        if not contains -- $e $i_env
            set -a run_args -e $e
        end
    end

    # Extra hosts, zoals host.docker.internal:host-gateway
    for h in (docker inspect -f '{{range .HostConfig.ExtraHosts}}{{println .}}{{end}}' $name | string match -v '')
        set -a run_args --add-host $h
    end

    # Netwerk (als het niet het standaardnetwerk is)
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
    set -l backup "$name-old"
    if docker container inspect $backup >/dev/null 2>&1
        echo "[$name] a container named '$backup' already exists; remove it first." >&2
        return 1
    end

    docker stop $name >/dev/null
    docker rename $name $backup

    if docker run -d --name $name $run_args $image $cmd_args >/dev/null
        docker rm $backup >/dev/null   # zonder -v: volumes blijven bestaan
        echo "[$name] updated."
    else
        echo "[$name] new container failed to start, restoring the old one." >&2
        docker rm -f $name >/dev/null 2>&1
        docker rename $backup $name
        docker start $name >/dev/null
        return 1
    end
end
