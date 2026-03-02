#!/bin/bash
set -e

echo "🚀 Starting ComfyUI + RunPod Worker..."

# Start ComfyUI server in background
echo "📦 Starting ComfyUI server on port 8188..."
cd /comfyui
python main.py --listen 0.0.0.0 --port 8188 > /var/log/comfyui.log 2>&1 &
COMFYUI_PID=$!

echo "⏳ Waiting for ComfyUI to be ready..."
# Wait for ComfyUI to start (max 60 seconds)
for i in {1..60}; do
  if curl -s http://127.0.0.1:8188/ > /dev/null 2>&1; then
    echo "✅ ComfyUI is ready!"
    break
  fi

  if [ $i -eq 60 ]; then
    echo "❌ ERROR: ComfyUI failed to start within 60 seconds"
    echo "ComfyUI logs:"
    tail -50 /var/log/comfyui.log
    exit 1
  fi

  echo "  Waiting... ($i/60)"
  sleep 1
done

# Check if ComfyUI process is still running
if ! kill -0 $COMFYUI_PID 2>/dev/null; then
  echo "❌ ERROR: ComfyUI process died"
  echo "ComfyUI logs:"
  cat /var/log/comfyui.log
  exit 1
fi

echo "🎬 Starting RunPod worker handler with video support..."
python /handler.py

# If handler exits, kill ComfyUI
kill $COMFYUI_PID 2>/dev/null || true
