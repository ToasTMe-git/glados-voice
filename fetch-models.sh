#!/usr/bin/env bash
# Download the GLaDOS voice models from Hugging Face.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="$SCRIPT_DIR/voices"
mkdir -p "$DEST"

fetch() {
    local url="$1" out="$2"
    if [[ -f "$DEST/$out" && -s "$DEST/$out" ]]; then
        echo "already have $out"
        return 0
    fi
    echo "downloading $out ..."
    curl -fL --progress-bar -o "$DEST/$out" "$url"
}

# Default voice: DavesArmoury/GLaDOS_TTS (CC-BY-4.0), FastPitch converted to Piper
fetch "https://huggingface.co/DavesArmoury/GLaDOS_TTS/resolve/main/glados_piper_medium.onnx" "glados.onnx"
fetch "https://huggingface.co/DavesArmoury/GLaDOS_TTS/resolve/main/glados_piper_medium.onnx.json" "glados.onnx.json"

# Alternate voice: csukuangfj/en_US-glados-high, Piper VITS fine-tune
fetch "https://huggingface.co/csukuangfj/en_US-glados-high/resolve/main/en_US-glados-high.onnx" "glados-high.onnx"
fetch "https://huggingface.co/csukuangfj/en_US-glados-high/resolve/main/en_US-glados-high.onnx.json" "glados-high.onnx.json"

echo "models ready in $DEST"
