#!/bin/bash
set -e

echo "=== ComfyUI Startup ==="

# ============================================================
# MODEL CONFIGURATION - Add your models here
# ============================================================
# Format: "TYPE|FILENAME|URL"
# Types: checkpoints, vae, loras, embeddings, controlnet, upscale_models

MODELS=(
  "checkpoints|v1-5-pruned-emaonly-fp16.safetensors|https://huggingface.co/Comfy-Org/stable-diffusion-v1-5-archive/resolve/main/v1-5-pruned-emaonly-fp16.safetensors"
  # "vae|vae-ft-mse-840000-ema-pruned.safetensors|https://huggingface.co/stabilityai/sd-vae-ft-mse-original/resolve/main/vae-ft-mse-840000-ema-pruned.safetensors"
  # "loras|my-lora.safetensors|https://example.com/lora.safetensors"
)

# ============================================================
# SETUP PERSISTENT STORAGE
# ============================================================

# Create /data structure
mkdir -p /data/models/{checkpoints,vae,loras,embeddings,controlnet,upscale_models}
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

  MODEL_PATH="/data/models/$TYPE/$FILENAME"

  if [ -f "$MODEL_PATH" ]; then
    echo "✓ $TYPE/$FILENAME (already exists)"
  else
    echo "⬇ Downloading $TYPE/$FILENAME..."
    wget -q --show-progress -O "$MODEL_PATH" "$URL"
    echo "✓ Downloaded $TYPE/$FILENAME"
  fi
done

echo ""
echo "=== Starting ComfyUI ==="
exec "$@"
