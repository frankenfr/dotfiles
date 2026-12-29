function hermes-check --description "Hermes model config check"
    echo "== Hermes model config =="
    docker exec hermes grep -A5 '^model' /opt/data/config.yaml
    echo "== Can Hermes reach Ollama? =="
    docker exec hermes curl -s http://ollama-rocm:11434/v1/models | string sub -l 300
    echo "== Loaded in Ollama =="
    docker exec ollama-rocm ollama ps
end
