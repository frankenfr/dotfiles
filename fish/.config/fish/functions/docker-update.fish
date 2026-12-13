#!/usr/bin/env fish
# docker-update.fish
# Function to pull the latest image for a given Docker container and restart it.

function docker_update --argument image_name
    # Pull the latest image
    echo "Pulling latest image for $image_name..."
    docker pull $image_name
    if test $status -ne 0
        echo "❌ Failed to pull image $image_name"
        return 1
    end

    # Find running containers using this image
    set containers (docker ps --filter "ancestor=$image_name" --format "{{.ID}}")
    if test -z "$containers"
        echo "No running containers use $image_name"
        return 0
    end

    for cid in $containers
        echo "Restarting container $cid..."
        docker restart $cid
        if test $status -ne 0
            echo "❌ Failed to restart container $cid"
        else
            echo "✅ Container $cid restarted"
        end
    end
end
