FROM runpod/worker-comfyui:5.7.1-base

# Custom nodes
COPY custom_nodes/ /comfyui/custom_nodes/

# Custom requirements
COPY requirements-custom.txt /tmp/requirements-custom.txt
RUN pip install -r /tmp/requirements-custom.txt

# Install custom nodes deps
RUN for dir in /comfyui/custom_nodes/*/; do \
      if [ -f "$dir/requirements.txt" ]; then \
        pip install -r "$dir/requirements.txt" || true; \
      fi; \
    done

# Models
COPY models /comfyui/models

# Custom handler with video support
COPY handler.py /handler.py

# Start the handler
CMD ["python", "/handler.py"]
