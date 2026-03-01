FROM runpod/worker-comfyui:5.7.1-base

# Install Python requirements
RUN pip install imageio imageio-ffmpeg av einops diffusers transformers sentencepiece

# Copy custom nodes from local directory
COPY custom_nodes/ /comfyui/custom_nodes/

# Install custom nodes dependencies
RUN for dir in /comfyui/custom_nodes/*/; do \
      if [ -f "$dir/requirements.txt" ]; then \
        pip install -r "$dir/requirements.txt" || true; \
      fi; \
    done

# Copy models (must be downloaded manually or via Dockerfile.download)
COPY models /comfyui/models

# Copy LoRAs (must be downloaded manually or via Dockerfile.download)
RUN mkdir -p /comfyui/models/loras
COPY loras /comfyui/models/loras || true

# Custom handler with video support
COPY handler.py /handler.py

# Start the handler
CMD ["python", "/handler.py"]
