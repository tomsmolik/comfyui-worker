  docker buildx build \
    --platform linux/amd64 \
    -f Dockerfile \
    -t tomassmolikdev/comfyui-worker:latest \
    --push \
    .
