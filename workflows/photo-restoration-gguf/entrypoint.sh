#!/bin/bash

echo "=== ComfyUI Startup ==="

# ============================================================
# FEATURE FLAGS
# ============================================================
DOWNLOAD_MODELS=false  # Set to false to skip model downloads

# ============================================================
# MODEL CONFIGURATION - Add your models here
# ============================================================
# Format: "TYPE|FILENAME|URL"
# Types: checkpoints, vae, loras, embeddings, controlnet, upscale_models ...

MODELS=(
  "unet|flux1-kontext-dev-Q8_0.gguf|https://huggingface.co/bullerwins/FLUX.1-Kontext-dev-GGUF/resolve/main/flux1-kontext-dev-Q8_0.gguf?download=true"
  "vae|ae.safetensors|https://huggingface.co/Comfy-Org/z_image_turbo/resolve/main/split_files/vae/ae.safetensors"
  "clip|clip_l.safetensors|https://huggingface.co/camenduru/FLUX.1-dev/resolve/main/clip_l.safetensors?download=true"
  "clip|t5xxl_fp16.safetensors|https://huggingface.co/comfyanonymous/flux_text_encoders/resolve/main/t5xxl_fp16.safetensors?download=true"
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
PERSIST="/data"

mkdir -p "$PERSIST/models"/{checkpoints,vae,loras,embeddings,controlnet,upscale_models,clip,unet}
mkdir -p "$PERSIST/output" "$PERSIST/input"

# Create symlinks (do NOT link custom_nodes; keep them from the image)
rm -rf /workspace/ComfyUI/models
ln -sf "$PERSIST/models" /workspace/ComfyUI/models
echo "✓ Linked models -> $PERSIST/models"

rm -rf /workspace/ComfyUI/output
ln -sf "$PERSIST/output" /workspace/ComfyUI/output
echo "✓ Linked output -> $PERSIST/output"

rm -rf /workspace/ComfyUI/input
ln -sf "$PERSIST/input" /workspace/ComfyUI/input
echo "✓ Linked input -> $PERSIST/input"

# ============================================================
# DOWNLOAD MODELS
# ============================================================

if [ "$DOWNLOAD_MODELS" = true ]; then
  echo ""
  echo "Checking models..."
  echo "PERSIST=$PERSIST"
  echo "Disk space on $PERSIST:"
  df -h "$PERSIST"
  echo ""

  for model_entry in "${MODELS[@]}"; do
    IFS='|' read -r TYPE FILENAME URL <<< "$model_entry"

    MODEL_DIR="$PERSIST/models/$TYPE"
    MODEL_PATH="$MODEL_DIR/$FILENAME"
    TMP_PATH="${MODEL_PATH}.part"

    echo "---"
    echo "Processing: $TYPE/$FILENAME"
    echo "  DIR: $MODEL_DIR"
    echo "  PATH: $MODEL_PATH"
    echo "  URL: $URL"

    mkdir -p "$MODEL_DIR" && echo "  mkdir OK" || echo "  mkdir FAILED: $?"

    rm -f "$TMP_PATH"

    if [ -f "$MODEL_PATH" ]; then
      echo "  ✓ Already exists ($(du -h "$MODEL_PATH" | cut -f1))"
      continue
    fi

    echo "  ⬇ Downloading..."
    WGET_START=$(date +%s)

    if [[ "$URL" == *"huggingface.co"* ]] && [ -n "$HF_AUTH_HEADER" ]; then
      wget --header="$HF_AUTH_HEADER" --show-progress --progress=dot:giga -O "$TMP_PATH" "$URL" 2>&1
      WGET_EXIT=$?
    else
      wget --show-progress --progress=dot:giga -O "$TMP_PATH" "$URL" 2>&1
      WGET_EXIT=$?
    fi

    WGET_END=$(date +%s)
    echo "  wget exit code: $WGET_EXIT (took $((WGET_END - WGET_START))s)"

    if [ -f "$TMP_PATH" ]; then
      TMP_SIZE=$(du -h "$TMP_PATH" | cut -f1)
      echo "  .part file exists: $TMP_SIZE"
      mv "$TMP_PATH" "$MODEL_PATH" && echo "  ✓ Moved to final path" || echo "  mv FAILED: $?"
    else
      echo "  ✗ .part file does NOT exist after wget"
      echo "  Disk space remaining:"
      df -h "$MODEL_DIR"
    fi

    echo ""
  done

  echo "=== Download phase complete ==="
  echo "Final disk space:"
  df -h "$PERSIST"
  echo ""
else
  echo "⏭ Model download skipped (DOWNLOAD_MODELS=false)"
fi

echo ""
echo "=== Starting ComfyUI ==="
exec "$@"
