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
TOTAL_MODELS=6
CURRENT=0

download_with_progress() {
  CURRENT=$((CURRENT + 1))
  echo ""
  echo "[$CURRENT/$TOTAL_MODELS] $1"
  shift
  "$@"
}

echo "⏱️  Estimated time: 20-30 minutes (depending on network speed)"
echo "📦 Total size: ~38 GB"
echo ""

# Create directories matching ComfyUI expected structure
mkdir -p $MODELS_DIR/clip
mkdir -p $MODELS_DIR/vae
mkdir -p $MODELS_DIR/unet
mkdir -p $MODELS_DIR/loras

# ==============================================================================
# Wan2.2 T2V CLIP Model (UMT5)
# ==============================================================================
cd $MODELS_DIR/clip

download_with_progress "UMT5 CLIP Model (6.7 GB)" \
  wget -q --show-progress -O umt5_xxl_fp8_e4m3fn_scaled.safetensors \
  "https://huggingface.co/Comfy-Org/Wan_2.2_ComfyUI_Repackaged/resolve/main/split_files/text_encoders/umt5_xxl_fp8_e4m3fn_scaled.safetensors?download=true"

# ==============================================================================
# Wan2.2 VAE
# ==============================================================================
cd $MODELS_DIR/vae

download_with_progress "Wan 2.1 VAE (335 MB)" \
  wget -q --show-progress -O wan_2.1_vae.safetensors \
  "https://huggingface.co/Comfy-Org/Wan_2.2_ComfyUI_Repackaged/resolve/main/split_files/vae/wan_2.1_vae.safetensors?download=true"

# ==============================================================================
# Wan2.2 T2V UNET Models (High and Low Noise)
# ==============================================================================
cd $MODELS_DIR/unet

download_with_progress "Wan2.2 T2V High Noise 14B (14.3 GB)" \
  wget -q --show-progress -O wan2.2_t2v_high_noise_14B_fp8_scaled.safetensors \
  "https://huggingface.co/Comfy-Org/Wan_2.2_ComfyUI_Repackaged/resolve/main/split_files/diffusion_models/wan2.2_t2v_high_noise_14B_fp8_scaled.safetensors?download=true"

download_with_progress "Wan2.2 T2V Low Noise 14B (14.3 GB)" \
  wget -q --show-progress -O wan2.2_t2v_low_noise_14B_fp8_scaled.safetensors \
  "https://huggingface.co/Comfy-Org/Wan_2.2_ComfyUI_Repackaged/resolve/main/split_files/diffusion_models/wan2.2_t2v_low_noise_14B_fp8_scaled.safetensors?download=true"

# ==============================================================================
# Wan2.2 T2V LoRA Models (LightX2V 4-step v1.1)
# ==============================================================================
cd $MODELS_DIR/loras

download_with_progress "Wan2.2 LightX2V High Noise LoRA (1.23 GB)" \
  wget -q --show-progress -O wan2.2_t2v_lightx2v_4steps_lora_v1.1_high_noise.safetensors \
  "https://huggingface.co/Comfy-Org/Wan_2.2_ComfyUI_Repackaged/resolve/main/split_files/loras/wan2.2_t2v_lightx2v_4steps_lora_v1.1_high_noise.safetensors?download=true"

download_with_progress "Wan2.2 LightX2V Low Noise LoRA (1.23 GB)" \
  wget -q --show-progress -O wan2.2_t2v_lightx2v_4steps_lora_v1.1_low_noise.safetensors \
  "https://huggingface.co/Comfy-Org/Wan_2.2_ComfyUI_Repackaged/resolve/main/split_files/loras/wan2.2_t2v_lightx2v_4steps_lora_v1.1_low_noise.safetensors?download=true"

# ==============================================================================
# Done!
# ==============================================================================
echo ""
echo "=========================================="
echo "✅ Wan2.2 T2V Models Download Complete!"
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

check_file "$MODELS_DIR/clip/umt5_xxl_fp8_e4m3fn_scaled.safetensors" "UMT5 CLIP Model"
check_file "$MODELS_DIR/vae/wan_2.1_vae.safetensors" "Wan 2.1 VAE"
check_file "$MODELS_DIR/unet/wan2.2_t2v_high_noise_14B_fp8_scaled.safetensors" "Wan2.2 High Noise UNET"
check_file "$MODELS_DIR/unet/wan2.2_t2v_low_noise_14B_fp8_scaled.safetensors" "Wan2.2 Low Noise UNET"
check_file "$MODELS_DIR/loras/wan2.2_t2v_lightx2v_4steps_lora_v1.1_high_noise.safetensors" "Wan2.2 High Noise LoRA"
check_file "$MODELS_DIR/loras/wan2.2_t2v_lightx2v_4steps_lora_v1.1_low_noise.safetensors" "Wan2.2 Low Noise LoRA"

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
  echo "  4. Use workflow: workflows/production-video/video_wan2_2_14B_t2v.json"
  echo ""
  echo "💡 Optional: Run download-upscale-models.sh for video upscaling support"
  echo ""
  echo "✨ Ready for Wan2.2 T2V production!"
else
  echo "⚠️  Warning: $ERRORS file(s) missing!"
  echo "Check the errors above and re-run failed downloads."
  exit 1
fi