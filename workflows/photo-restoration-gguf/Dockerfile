# ComfyUI for Runpod - PyTorch 2.4 + CUDA 12.4
FROM runpod/pytorch:2.4.0-py3.11-cuda12.4.1-devel-ubuntu22.04

ENV PIP_NO_CACHE_DIR=1 \
  PIP_ROOT_USER_ACTION=ignore \
  PYTHONDONTWRITEBYTECODE=1

# System dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    git curl wget tini ffmpeg \
    libgl1 libglib2.0-0 libsm6 libxext6 libxrender1 \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /workspace/ComfyUI

# Clone ComfyUI
RUN git clone https://github.com/comfyanonymous/ComfyUI .

# Upgrade pip
RUN python -m pip install --upgrade pip

# Create constraints to lock current PyTorch version
RUN pip freeze | grep -E "^torch" > /tmp/torch-constraints.txt

# Install ComfyUI requirements without upgrading PyTorch
RUN python -m pip install -r requirements.txt -c /tmp/torch-constraints.txt

# Install custom requirements (matplotlib, opencv, gguf, etc.)
COPY requirements-custom.txt /tmp/requirements-custom.txt
RUN python -m pip install -r /tmp/requirements-custom.txt -c /tmp/torch-constraints.txt

# Pre-create directories
RUN mkdir -p input output models user custom_nodes

# Copy custom nodes into image
COPY ../../custom_nodes /data/custom_nodes

# Copy models into image
COPY models /data/models

# Copy entrypoint script
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Health check
HEALTHCHECK --interval=30s --timeout=5s --start-period=20s CMD \
curl -fsS http://127.0.0.1:8188/queue >/dev/null || exit 1

EXPOSE 8188

ENTRYPOINT ["/entrypoint.sh"]
CMD ["tini", "--", "python", "main.py", "--listen", "0.0.0.0", "--port", "8188"]
