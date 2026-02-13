# Lightweight ComfyUI for Runpod
FROM runpod/pytorch:2.1.0-py3.10-cuda11.8.0-devel-ubuntu22.04

# Install system dependencies
RUN apt-get update && \
  apt-get install -y --no-install-recommends \
  git \
  wget \
  && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /workspace

# Clone ComfyUI
RUN git clone https://github.com/comfyanonymous/ComfyUI.git

# Install Python dependencies
WORKDIR /workspace/ComfyUI
RUN pip install --no-cache-dir -r requirements.txt

# Create directories for models (optional - for volume mount)
RUN mkdir -p models/checkpoints models/vae models/loras

# Expose ComfyUI port
EXPOSE 8188

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
CMD wget --no-verbose --tries=1 --spider http://localhost:8188/ || exit 1

# Auto-start ComfyUI
CMD ["python", "main.py", "--listen", "0.0.0.0", "--port", "8188"]
