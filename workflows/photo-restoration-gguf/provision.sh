#!/bin/bash
set -eo pipefail

MODELS_DIR="/opt/ComfyUI/models"

download_if_missing() {
    local path="$1"
    local url="$2"
    if [ ! -f "$path" ]; then
        echo "[provision] Downloading $(basename $path)..."
        mkdir -p "$(dirname $path)"
        wget --progress=bar:force -O "$path.tmp" "$url"
        mv "$path.tmp" "$path"
    else
        echo "[provision] Exists: $(basename $path)"
    fi
}

download_if_missing "$MODELS_DIR/unet/flux1-kontext-dev-Q8_0.gguf" \
    "https://huggingface.co/bullerwins/FLUX.1-Kontext-dev-GGUF/resolve/main/flux1-kontext-dev-Q8_0.gguf?download=true"

download_if_missing "$MODELS_DIR/clip/t5xxl_fp16.safetensors" \
    "https://huggingface.co/comfyanonymous/flux_text_encoders/resolve/main/t5xxl_fp16.safetensors?download=true"

download_if_missing "$MODELS_DIR/clip/clip_l.safetensors" \
    "https://huggingface.co/camenduru/FLUX.1-dev/resolve/main/clip_l.safetensors?download=true"

download_if_missing "$MODELS_DIR/vae/ae.safetensors" \
    "https://huggingface.co/Comfy-Org/z_image_turbo/resolve/main/split_files/vae/ae.safetensors"

echo "[provision] All models ready."
