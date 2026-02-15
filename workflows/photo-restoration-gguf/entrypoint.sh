#!/bin/bash
set -e

echo "=== ComfyUI Startup ==="

# ============================================================
# MODEL CONFIGURATION - Add your models here
# ============================================================
# Format: "TYPE|FILENAME|URL"
# Types: checkpoints, vae, loras, embeddings, controlnet, upscale_models ...

MODELS=(
  "unet|flux1-kontext-dev-Q8_0.gguf|https://huggingface.co/bullerwins/FLUX.1-Kontext-dev-GGUF/resolve/main/flux1-kontext-dev-Q8_0.gguf?download=true"
  "vae|ae.safetensors|https://huggingface.co/Comfy-Org/z_image_turbo/resolve/main/split_files/vae/ae.safetensors"
  "clip|clip_l.safetensors|https://huggingface.co/camenduru/FLUX.1-dev/resolve/main/clip_l.safetensors?download=true"
  "clip|t5-v1_1-xxl-encoder-Q8_0.gguf|https://huggingface.co/Aitrepreneur/FLX/resolve/2b03fd4a8280bda491f5e54e96ad38fd8ab7336b/t5-v1_1-xxl-encoder-Q8_0.gguf?download=true"
)

# ============================================================
# HF TOKEN DETECTION
# ============================================================

HF_AUTH_HEADER=""
HF_TOKEN="${HF_TOKEN:-$HUGGINGFACE_HUB_TOKEN}"

if [ -n "$HF_TOKEN" ]; then
  echo "✓ HuggingFace token detected"
  HF_AUTH_HEADER="Authorization: Bearer $HF_TOKEN"
else
  echo "• No HuggingFace token (anonymous download)"
fi

# ============================================================
# SETUP PERSISTENT STORAGE
# ============================================================

# Create /data structure
mkdir -p /data/models/{checkpoints,vae,loras,embeddings,controlnet,upscale_models,clip,unet}
mkdir -p /data/output /data/input /data/custom_nodes

# Create symlinks
if [ ! -L "/workspace/ComfyUI/models" ]; then
  rm -rf /workspace/ComfyUI/models
  ln -sf /data/models /workspace/ComfyUI/models
  echo "✓ Linked models -> /data/models"
fi

if [ ! -L "/workspace/ComfyUI/output" ]; then
  rm -rf /workspace/ComfyUI/output
  ln -sf /data/output /workspace/ComfyUI/output
  echo "✓ Linked output -> /data/output"
fi

if [ ! -L "/workspace/ComfyUI/input" ]; then
  rm -rf /workspace/ComfyUI/input
  ln -sf /data/input /workspace/ComfyUI/input
  echo "✓ Linked input -> /data/input"
fi

if [ ! -L "/workspace/ComfyUI/custom_nodes" ]; then
  rm -rf /workspace/ComfyUI/custom_nodes
  ln -sf /data/custom_nodes /workspace/ComfyUI/custom_nodes
  echo "✓ Linked custom_nodes -> /data/custom_nodes"
fi

# ============================================================
# DOWNLOAD MODELS
# ============================================================

echo ""
echo "Checking models..."

for model_entry in "${MODELS[@]}"; do
  IFS='|' read -r TYPE FILENAME URL <<< "$model_entry"

  MODEL_DIR="/data/models/$TYPE"
  MODEL_PATH="$MODEL_DIR/$FILENAME"
  TMP_PATH="${MODEL_PATH}.part"

  mkdir -p "$MODEL_DIR"
  rm -f "$TMP_PATH"

  if [ -f "$MODEL_PATH" ]; then
    echo "✓ $TYPE/$FILENAME (already exists)"
    continue
  fi

  echo "⬇ Downloading $TYPE/$FILENAME..."

  if [[ "$URL" == *"huggingface.co"* ]] && [ -n "$HF_AUTH_HEADER" ]; then
    wget --header="$HF_AUTH_HEADER" -q --show-progress -O "$TMP_PATH" "$URL"
  else
    wget -q --show-progress -O "$TMP_PATH" "$URL"
  fi

  if [ -f "$TMP_PATH" ]; then
    mv "$TMP_PATH" "$MODEL_PATH"
    echo "✓ Downloaded $TYPE/$FILENAME"
  else
    echo "✗ Failed $TYPE/$FILENAME"
    rm -f "$TMP_PATH"
  fi
done

echo ""
echo "=== Starting ComfyUI ==="
exec "$@"
