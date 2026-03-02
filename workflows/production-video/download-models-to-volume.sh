#!/bin/bash
# Script to download models to RunPod Network Volume
# Run this once on a RunPod GPU pod with network volume attached
#
# IMPORTANT: Volume mounts at /workspace on Pods
#            Volume mounts at /runpod-volume on Serverless
#            We create /workspace/models/ which becomes /runpod-volume/models/ in serverless
#            Then symlink /comfyui/models -> /runpod-volume/models

set -e

# When running on Pod with volume mounted at /workspace
MODELS_DIR="/workspace/models"

echo "🚀 Starting model download to network volume..."
echo "Target directory: $MODELS_DIR"
echo ""
echo "Volume structure:"
echo "  Pod mount:        /workspace/models/"
echo "  Serverless mount: /runpod-volume/models/"
echo "  ComfyUI sees:     /comfyui/models/ (via symlink)"
echo ""

# Check if volume is mounted
if [ ! -d "/workspace" ]; then
  echo "❌ ERROR: /workspace not found! Is the network volume mounted?"
  exit 1
fi

# Track progress
TOTAL_MODELS=9
CURRENT=0

download_with_progress() {
  CURRENT=$((CURRENT + 1))
  echo ""
  echo "[$CURRENT/$TOTAL_MODELS] $1"
  shift
  "$@"
}

echo "⏱️  Estimated time: 45-60 minutes (depending on network speed)"
echo ""

# Create directories matching ComfyUI expected structure
mkdir -p $MODELS_DIR/checkpoints
mkdir -p $MODELS_DIR/CogVideo/CogVideoX-5b/transformer
mkdir -p $MODELS_DIR/text_encoders/CogVideoX-5b
mkdir -p $MODELS_DIR/vae
mkdir -p $MODELS_DIR/clip
mkdir -p $MODELS_DIR/loras
mkdir -p $MODELS_DIR/unet

# ==============================================================================
# CogVideoX-5B Transformer (SHARDED - 11GB)
# ==============================================================================
cd $MODELS_DIR/CogVideo/CogVideoX-5b/transformer

download_with_progress "CogVideoX Transformer Shard 1/2 (9.93 GB)" \
  wget -q --show-progress -O diffusion_pytorch_model-00001-of-00002.safetensors \
  "https://huggingface.co/THUDM/CogVideoX-5b/resolve/main/transformer/diffusion_pytorch_model-00001-of-00002.safetensors?download=true"

download_with_progress "CogVideoX Transformer Shard 2/2 (1.22 GB)" \
  wget -q --show-progress -O diffusion_pytorch_model-00002-of-00002.safetensors \
  "https://huggingface.co/THUDM/CogVideoX-5b/resolve/main/transformer/diffusion_pytorch_model-00002-of-00002.safetensors?download=true"

echo "  Downloading metadata files..."
wget -q -O diffusion_pytorch_model.safetensors.index.json \
  "https://huggingface.co/THUDM/CogVideoX-5b/resolve/main/transformer/diffusion_pytorch_model.safetensors.index.json?download=true"

wget -q -O config.json \
  "https://huggingface.co/THUDM/CogVideoX-5b/resolve/main/transformer/config.json?download=true"

echo "  ✅ CogVideoX Transformer complete"

# ==============================================================================
# CogVideoX T5 Text Encoder (SHARDED - 9.5GB)
# ==============================================================================
echo "📥 Downloading CogVideoX-5b Text Encoder (9.5GB)..."
cd $MODELS_DIR/text_encoders/CogVideoX-5b

wget -q --show-progress -O model-00001-of-00002.safetensors \
  "https://huggingface.co/THUDM/CogVideoX-5b/resolve/main/text_encoder/model-00001-of-00002.safetensors?download=true"

wget -q --show-progress -O model-00002-of-00002.safetensors \
  "https://huggingface.co/THUDM/CogVideoX-5b/resolve/main/text_encoder/model-00002-of-00002.safetensors?download=true"

wget -q -O model.safetensors.index.json \
  "https://huggingface.co/THUDM/CogVideoX-5b/resolve/main/text_encoder/model.safetensors.index.json?download=true"

wget -q -O config.json \
  "https://huggingface.co/THUDM/CogVideoX-5b/resolve/main/text_encoder/config.json?download=true"

# ==============================================================================
# CogVideoX VAE (1.6GB)
# ==============================================================================
echo "📥 Downloading CogVideoX VAE (1.6GB)..."
cd $MODELS_DIR/vae

wget -q --show-progress -O cogvideox_vae.safetensors \
  "https://huggingface.co/THUDM/CogVideoX-5b/resolve/main/vae/diffusion_pytorch_model.safetensors?download=true"

# ==============================================================================
# Stable Video Diffusion XT (5GB)
# ==============================================================================
echo "📥 Downloading SVD XT (5GB)..."
cd $MODELS_DIR/checkpoints

wget -q --show-progress -O svd_xt.safetensors \
  "https://huggingface.co/stabilityai/stable-video-diffusion-img2vid-xt/resolve/main/svd_xt.safetensors?download=true"

# ==============================================================================
# SDXL Base (7GB)
# ==============================================================================
echo "📥 Downloading SDXL Base (7GB)..."
cd $MODELS_DIR/checkpoints

wget -q --show-progress -O sd_xl_base_1.0.safetensors \
  "https://huggingface.co/stabilityai/stable-diffusion-xl-base-1.0/resolve/main/sd_xl_base_1.0.safetensors?download=true"

# ==============================================================================
# SDXL VAE (optional but recommended for better quality)
# ==============================================================================
echo "📥 Downloading SDXL VAE..."
cd $MODELS_DIR/vae

wget -q --show-progress -O sdxl_vae.safetensors \
  "https://huggingface.co/stabilityai/sdxl-vae/resolve/main/sdxl_vae.safetensors?download=true"

# ==============================================================================
# CLIP models (2GB)
# ==============================================================================
echo "📥 Downloading CLIP models (2GB)..."
cd $MODELS_DIR/clip

wget -q --show-progress -O clip_l.safetensors \
  "https://huggingface.co/comfyanonymous/flux_text_encoders/resolve/main/clip_l.safetensors?download=true"

wget -q --show-progress -O clip_g.safetensors \
  "https://huggingface.co/stabilityai/stable-diffusion-xl-base-1.0/resolve/main/text_encoder_2/model.safetensors?download=true"

# ==============================================================================
# Top LoRAs (optional - ~500MB)
# ==============================================================================
echo "📥 Downloading essential LoRAs..."
cd $MODELS_DIR/loras

wget -q --show-progress -O realistic_vision_v5.safetensors \
  "https://huggingface.co/SG161222/RealVisXL_V4.0/resolve/main/RealVisXL_V4.0.safetensors?download=true" || echo "Skipped"

wget -q -O detail_tweaker.safetensors \
  "https://civitai.com/api/download/models/135867?type=Model&format=SafeTensor" || echo "Skipped"

# ==============================================================================
# Done!
# ==============================================================================
echo ""
echo "=========================================="
echo "✅ Download complete!"
echo "=========================================="
echo ""

# Show total size
echo "📊 Total size:"
du -sh $MODELS_DIR
echo ""

# Verify critical files exist
echo "🔍 Verifying files..."
ERRORS=0

check_file() {
  if [ -f "$1" ]; then
    SIZE=$(du -h "$1" | cut -f1)
    echo "  ✅ $2 ($SIZE)"
  else
    echo "  ❌ MISSING: $2"
    ERRORS=$((ERRORS + 1))
  fi
}

check_file "$MODELS_DIR/CogVideo/CogVideoX-5b/transformer/diffusion_pytorch_model-00001-of-00002.safetensors" "CogVideoX Transformer Shard 1"
check_file "$MODELS_DIR/CogVideo/CogVideoX-5b/transformer/diffusion_pytorch_model-00002-of-00002.safetensors" "CogVideoX Transformer Shard 2"
check_file "$MODELS_DIR/text_encoders/CogVideoX-5b/model-00001-of-00002.safetensors" "CogVideoX Text Encoder Shard 1"
check_file "$MODELS_DIR/text_encoders/CogVideoX-5b/model-00002-of-00002.safetensors" "CogVideoX Text Encoder Shard 2"
check_file "$MODELS_DIR/vae/cogvideox_vae.safetensors" "CogVideoX VAE"
check_file "$MODELS_DIR/checkpoints/svd_xt.safetensors" "SVD XT"
check_file "$MODELS_DIR/checkpoints/sd_xl_base_1.0.safetensors" "SDXL Base"
check_file "$MODELS_DIR/clip/clip_l.safetensors" "CLIP L"
check_file "$MODELS_DIR/clip/clip_g.safetensors" "CLIP G"

echo ""
if [ $ERRORS -eq 0 ]; then
  echo "✅ All critical files verified!"
  echo ""
  echo "📁 Model structure:"
  tree -L 3 $MODELS_DIR 2>/dev/null || ls -la $MODELS_DIR
  echo ""
  echo "🎯 Next steps:"
  echo "  1. Terminate this Pod (models are saved on volume)"
  echo "  2. Build Docker image: docker build -f Dockerfile.serverless ..."
  echo "  3. Deploy Serverless endpoint with volume mounted at /runpod-volume"
  echo ""
  echo "✨ Ready for production!"
else
  echo "⚠️  Warning: $ERRORS file(s) missing!"
  echo "Check the errors above and re-run failed downloads."
  exit 1
fi