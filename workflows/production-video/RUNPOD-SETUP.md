# RunPod Serverless Setup - Production Video

## Problém: Build Timeout (30 min limit)

Downloading ~39GB modelů během buildu = TIMEOUT ❌

## Řešení: Network Volume

Modely na persistent network volume, malý container image ✅

---

## Setup (jednorázově)

### 1. Vytvoř Network Volume na RunPod

1. Jdi na https://runpod.io/console/user/storage
2. Klikni **"+ Network Volume"**
3. Nastav:
   - **Name**: `production-video-models`
   - **Size**: `50 GB` (pro všechny modely)
   - **Region**: (vyber kde budeš používat)
4. **Create**

**Cena**: ~$5/měsíc za 50GB

---

### 2. Nahraj modely na Network Volume

**Option A: Přes RunPod GPU Pod (doporučuji)**

1. **Spusť GPU Pod s Network Volume:**
   ```
   - Template: RunPod Pytorch
   - GPU: Cokoliv levné (RTX 3070+)
   - Volume: Připoj "production-video-models" → /workspace
   ```

2. **V Pod terminalu:**
   ```bash
   # Upload download script
   cd /workspace
   # (Upload download-models-to-volume.sh přes web UI nebo wget)

   # Spusť download
   chmod +x download-models-to-volume.sh
   ./download-models-to-volume.sh

   # Počkej ~30-60 min (stahuje 39GB)
   # Pak zkontroluj
   du -sh /workspace/models
   # Mělo by být ~39GB
   ```

3. **Terminate Pod** (modely zůstanou na volume!)

**Option B: Lokální upload (pomalé)**

```bash
# Stáhni modely lokálně (Dockerfile.download)
docker build -f Dockerfile.download -t models-temp .
docker run -v $(pwd)/models:/output models-temp cp -r /comfyui/models/* /output/

# Upload do RunPod přes rsync/scp (hodiny!)
```

---

### 3. Build malého Docker image

```bash
cd workflows/production-video

# Build serverless verze (БEZ modelů)
docker build -f Dockerfile.serverless \
  -t tomassmolikdev/comfyui-worker:production-video-serverless .

# Push
docker push tomassmolikdev/comfyui-worker:production-video-serverless
```

**Build time**: ~5 min ✅ (místo 30+ min)
**Image size**: ~5GB (místo ~45GB)

---

### 4. Vytvoř Serverless Endpoint

1. Jdi na https://runpod.io/console/serverless
2. Klikni **"+ New Endpoint"**
3. Nastav:

**Container:**
```
Image: tomassmolikdev/comfyui-worker:production-video-serverless
```

**Environment Variables:**
```
COMFY_MODEL_PATH=/runpod-volume/models
```

**Volume Mount:**
```
Volume: production-video-models
Mount Path: /runpod-volume
```

**GPU:**
```
- CogVideoX: A100 40GB (nebo A40)
- SVD pouze: RTX 4090 24GB (levnější)
```

**Workers:**
```
Min: 0 (0 cost když nepoužíváš)
Max: 3
GPUs/Worker: 1
```

4. **Deploy**

---

## Struktura

### Network Volume (`/runpod-volume/models/`):
```
models/
├── CogVideo/CogVideoX-5b/transformer/   (11GB)
├── text_encoders/CogVideoX-5b/          (9.5GB)
├── vae/cogvideox_vae.safetensors        (1.6GB)
├── checkpoints/
│   ├── svd_xt.safetensors               (5GB)
│   └── sd_xl_base_1.0.safetensors       (7GB)
├── clip/                                 (2GB)
└── loras/                                (3GB)
```

### Container Image (5GB):
```
- runpod/worker-comfyui:5.7.1-base
- Custom nodes
- Python dependencies
- handler.py
```

---

## Použití

### API Request (stejné jako předtím):

```python
import requests

endpoint_url = "https://api.runpod.ai/v2/YOUR_ENDPOINT_ID/runsync"
api_key = "YOUR_API_KEY"

workflow = {
  "1": {
    "inputs": {"model": "CogVideoX-5b"},
    "class_type": "CogVideoXModelLoader"
  },
  # ... rest of workflow
}

response = requests.post(
    endpoint_url,
    headers={"Authorization": f"Bearer {api_key}"},
    json={"input": {"workflow": workflow}}
)

print(response.json())
```

---

## Náklady

### Setup (jednorázově):
- GPU Pod (1h stahování): ~$0.50
- Network Volume vytvoření: Free

### Provoz:
- **Network Volume**: $5/měsíc (50GB, platíš vždy)
- **Serverless GPU**: $0 když nepoužíváš
- **CogVideoX generation**: ~$0.02/video (A100, 60s)
- **SVD generation**: ~$0.01/video (RTX 4090, 30s)

**Výhody:**
- ✅ Rychlý build (<5 min)
- ✅ Rychlý cold start (~30s místo 10+ min)
- ✅ Sdílené modely mezi workers
- ✅ Škálovatelné

---

## Troubleshooting

### "Model not found"
```bash
# Zkontroluj že volume je mounted
# V RunPod logs by mělo být:
ls /runpod-volume/models
```

### "Out of memory"
```bash
# CogVideoX potřebuje 24GB+ VRAM
# Použij A100 nebo A40
```

### "Cold start timeout"
```bash
# Zvyš cold start timeout v endpoint settings
# Doporučuji: 180s
```

---

## Alternative: Hybrid Approach

Pokud chceš jen SVD (menší model):

```dockerfile
# Dockerfile.serverless-svd
FROM runpod/worker-comfyui:5.7.1-base

# ... dependencies ...

# Stáhni JEN SVD během buildu (5GB = rychlé)
RUN cd /comfyui/models/checkpoints && \
    wget -O svd_xt.safetensors \
    "https://huggingface.co/stabilityai/stable-video-diffusion-img2vid-xt/resolve/main/svd_xt.safetensors?download=true"

# Ostatní modely z network volume
```

Build time: ~10 min ✅
Žádný network volume potřeba pro SVD-only endpoint.

---

## Summary

**Pro production-video s CogVideoX:**
1. Network Volume s modely (50GB)
2. Malý container (5GB)
3. Serverless endpoint s volume mounted
4. Profit! 🚀

**Total setup time**: ~1-2 hodiny
**Měsíční cost**: $5 (volume) + GPU usage
