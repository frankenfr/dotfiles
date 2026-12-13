# Vertaal tekst tussen Nederlands en Engels via TranslateGemma in Ollama.
# Gebruik: vertaal "tekst"   of   vertaal   (vraagt om invoer)   of   echo "tekst" | vertaal
function vertaler --description 'Vertaal tussen Nederlands en Engels'
    docker exec -it ollama-rocm ollama run vertaler
end
