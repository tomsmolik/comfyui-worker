# Production Video - Profesionální Text-to-Video & Image-to-Video

**Produkční workflow** s nejlepšími open-source modely pro AI video generování.

## 🎯 Vlastnosti

✅ **Text-to-Video**: CogVideoX-5B (state-of-the-art)
✅ **Image-to-Video**: Stable Video Diffusion XT 1.1
✅ **Photorealistic**: Realistické osoby, krajiny, portréty
✅ **Profesionální kvalita**: Pro produkční použití
✅ **Až 12s video**: Extended generation možné
✅ **RunPod ready**: Optimalizované pro GPU

## 📦 Zahrnuté modely

| Model | Použití | Velikost | Kvalita | Délka |
|-------|---------|----------|---------|-------|
| **CogVideoX-5B** | Text-to-video | ~10GB | ⭐⭐⭐⭐⭐ | 6s (49 framů) |
| **SVD XT 1.1** | Image-to-video | ~5GB | ⭐⭐⭐⭐⭐ | 4s (25 framů) |
| **SDXL Base 1.0** | Text-to-image | ~6GB | ⭐⭐⭐⭐⭐ | - |

**Celková velikost**: ~21GB modelů

## 🚀 Instalace

### Automatický download (doporučeno)

```bash
cd workflows/production-video

# Build s automatickým stažením všech modelů
docker build -f Dockerfile.download -t comfyui-production-video .

# Spustit
docker-compose up -d
```

**⏱️ Čas buildu**: ~30-60 minut (stahování modelů)

### Manuální download

Pokud chcete modely stáhnout manuálně:

```bash
# CogVideoX-5B
mkdir -p models/CogVideo/CogVideoX-5b
wget -O models/CogVideo/CogVideoX-5b/transformer.safetensors \
  "https://huggingface.co/THUDM/CogVideoX-5b/resolve/main/transformer/diffusion_pytorch_model.safetensors"

# SVD XT 1.1
mkdir -p models/checkpoints
wget -O models/checkpoints/svd_xt_1_1.safetensors \
  "https://huggingface.co/stabilityai/stable-video-diffusion-img2vid-xt-1-1/resolve/main/svd_xt_1_1.safetensors"

# SDXL (volitelné, pro text→image→video)
wget -O models/checkpoints/sd_xl_base_1.0.safetensors \
  "https://huggingface.co/stabilityai/stable-diffusion-xl-base-1.0/resolve/main/sd_xl_base_1.0.safetensors"
```

## 🎨 LoRA Modely - KOMPLETNÍ SADA!

**28 profesionálních LoRy automaticky zahrnutých (~3-4GB):**

### 📸 Fotografie (6):
| LoRA | Účel |
|------|------|
| realistic_vision_v5 | Photorealism ⭐⭐⭐⭐⭐ |
| studio_portrait_pro | Studiové portréty |
| fashion_editorial | Módní fotografie |
| product_photography | Produkty, e-commerce |
| architectural_pro | Nemovitosti, interiéry |
| detail_tweaker | Detail enhancement |

### 🎨 Umělecké styly (3):
| LoRA | Styl |
|------|------|
| oil_painting_master | Klasické malířství |
| watercolor_artist | Akvarel |
| pencil_sketch | Kresba tužkou |

### 🎬 Cinematic & Color (6):
| LoRA | Efekt |
|------|-------|
| film_grain | Filmové zrno ⭐ |
| cinematic_lut | Filmové barvy |
| pro_color_grading | Color grading |
| bw_film_classic | Černobílá |
| vintage_film | Retro 70s/80s/90s |
| retro_polaroid | Polaroid aesthetic |

### 💼 Business (4):
| LoRA | Pro koho |
|------|----------|
| corporate_headshots | Firmy, LinkedIn |
| beauty_retouch | Beauty, kosmetika |
| skin_detail | Portréty |
| add_detail | Univerzální |

### ✨ Efekty (3):
| LoRA | Účel |
|------|------|
| bokeh_master | Krásné bokeh |
| dof_pro | Depth of field |
| perfect_lighting | Lepší světlo |

### 🧱 TEXTURY (6) ✨ NOVÉ!
| LoRA | Materiál |
|------|----------|
| fabric_textures | Látky (hedvábí, bavlna) ⭐ |
| wood_textures | Dřevo (dub, borovice) ⭐ |
| metal_textures | Kovy (zlato, ocel, měď) |
| stone_marble_textures | Kámen, mramor |
| leather_textures | Kůže |
| skin_textures_pro | Lidská kůže, póry ⭐ |

**Použití:**
```python
# Základní LoRA
workflow["2"]["inputs"]["lora_name"] = "realistic_vision_v5.safetensors"
workflow["2"]["inputs"]["strength_model"] = 0.8

# S texturami (produkty)
workflow["2"]["inputs"]["lora_name"] = "product_photography.safetensors"
workflow["2b"]["inputs"]["lora_name"] = "wood_textures.safetensors"  # Stack

# Vypnout
workflow["2"]["inputs"]["strength_model"] = 0.0
```

📖 **Kompletní katalog**: `LORA_CATALOG.md` (28 LoRy s příklady!)
📖 **Návod**: `LORA_USAGE.md`

## 📝 Workflow soubory

### 1. `workflow-text-to-video.json` - Text-to-Video (CogVideoX-5B)

Přímé generování videa z textu.

**Použití:**
- Krajiny, město, příroda
- Realistické scény s osobami
- Akční scény

**Parametry:**
- Rozlišení: 720x480 (nebo 480x720 portrait)
- Framů: 49 (6s @ 8 FPS)
- Kvalita: ⭐⭐⭐⭐⭐

### 2. `workflow-image-to-video.json` - Image-to-Video (SVD XT 1.1)

Animace existujících fotek.

**Použití:**
- Animace portrétů (např. stará fotka)
- Rozpohybování krajin
- Vytvoření "živých fotek"

**Parametry:**
- Rozlišení: 1024x576
- Framů: 25 (4s @ 6 FPS)
- Motion control: motion_bucket_id (1-255)

### 3. `workflow-text-image-video.json` - Hybrid (SDXL + SVD)

Text → High-quality image → Video

**Použití:**
- Když potřebujete perfektní kontrolu nad obrázkem
- Pro portréty z textu
- Nejvyšší kvalita výstupu

**Tok:**
1. SDXL vygeneruje photo-realistic obrázek
2. SVD XT 1.1 ho animuje

### 4. `workflow-hybrid-with-lora.json` - Hybrid + LoRA ⭐ DOPORUČENO

Jako Hybrid, ale s LoRA enhancementem!

**Použití:**
- Produkční kvalita s LoRA
- Realistické portréty s detaily
- Cinematic look

**Tok:**
1. SDXL + LoRA → enhanced obrázek
2. SVD XT 1.1 → animace

## 🎬 RunPod API Použití

### Text-to-Video (CogVideoX-5B)

```python
import json
import requests

ENDPOINT = "https://api.runpod.ai/v2/YOUR_ENDPOINT_ID/run"
API_KEY = "YOUR_API_KEY"

# Načíst workflow
with open('workflow-text-to-video.json', 'r') as f:
    workflow = json.load(f)

# Váš prompt
workflow["2"]["inputs"]["prompt"] = "An elderly man walking through a sunlit forest, gentle breeze, autumn leaves falling, cinematic, photorealistic, highly detailed"

workflow["2"]["inputs"]["negative_prompt"] = "low quality, blurry, cartoon, anime, distorted"

# Nastavení
workflow["3"]["inputs"]["num_frames"] = 49  # 6s @ 8 FPS
workflow["3"]["inputs"]["width"] = 720
workflow["3"]["inputs"]["height"] = 480

payload = {"input": {"workflow": workflow}}

headers = {
    "Content-Type": "application/json",
    "Authorization": f"Bearer {API_KEY}"
}

response = requests.post(ENDPOINT, json=payload, headers=headers)
result = response.json()

print(f"Job ID: {result.get('id')}")
```

### Image-to-Video (SVD XT 1.1)

```python
import json
import requests
import base64

# Načíst obrázek
with open('portrait.jpg', 'rb') as f:
    image_data = base64.b64encode(f.read()).decode('utf-8')

# Načíst workflow
with open('workflow-image-to-video.json', 'r') as f:
    workflow = json.load(f)

# Přidat obrázek
workflow["1"]["inputs"]["image"] = image_data

# Motion settings
workflow["3"]["inputs"]["motion_bucket_id"] = 127  # 1-255 (vyšší = více pohybu)
workflow["3"]["inputs"]["video_frames"] = 25       # 4s @ 6 FPS

payload = {"input": {"workflow": workflow}}

response = requests.post(ENDPOINT, json=payload, headers=headers)
result = response.json()

print(f"Job ID: {result.get('id')}")
```

### Hybrid Text→Image→Video

```python
# Nejlepší pro portréty a kontrolovanou kvalitu
with open('workflow-text-image-video.json', 'r') as f:
    workflow = json.load(f)

# Text-to-image (SDXL)
workflow["2"]["inputs"]["text"] = "portrait of elderly woman, wise eyes, gentle smile, soft lighting, wrinkles, photorealistic"

# Image-to-video (SVD)
workflow["8"]["inputs"]["motion_bucket_id"] = 100  # Jemný pohyb pro portréty

payload = {"input": {"workflow": workflow}}
```

## ⚙️ Pokročilé nastavení

### CogVideoX-5B parametry

```python
# V workflow-text-to-video.json

# Délka videa
workflow["3"]["inputs"]["num_frames"] = 49  # 6s @ 8 FPS

# Rozlišení (maintain aspect ratio)
workflow["3"]["inputs"]["width"] = 720
workflow["3"]["inputs"]["height"] = 480

# Kvalita
workflow["3"]["inputs_extra"]["steps"] = 50    # Více = lepší kvalita
workflow["3"]["inputs_extra"]["cfg"] = 6.0     # 4-8 doporučeno

# FPS
workflow["5"]["inputs"]["frame_rate"] = 8  # Output FPS
```

### SVD XT 1.1 parametry

```python
# V workflow-image-to-video.json

# Motion control
workflow["3"]["inputs"]["motion_bucket_id"] = 127
# 1-50: Velmi jemný pohyb (portréty)
# 50-127: Střední pohyb (krajiny)
# 127-200: Silný pohyb (akce)
# 200-255: Velmi dynamický

# Délka
workflow["3"]["inputs"]["video_frames"] = 25  # 14-25 framů

# FPS
workflow["3"]["inputs"]["fps"] = 6  # 6-12 doporučeno
```

## 💡 Produkční tipy

### Pro portréty starých osob:

```python
# Text-to-image prompt (SDXL)
"professional portrait photography of elderly [man/woman], aged [70-90],
deep wrinkles, wise expression, soft natural window lighting,
Canon 85mm f/1.4, shallow depth of field, photorealistic, 8k"

# SVD motion
motion_bucket_id = 50  # Velmi jemný - jen mrkání, dýchání
video_frames = 25      # 4s
```

### Pro krajiny:

```python
# CogVideoX prompt
"aerial drone shot flying over mountain valley at sunrise,
mist in valleys, golden light, cinematic, smooth camera movement,
4k nature documentary style"

# Settings
num_frames = 49  # 6s
cfg = 6.0
```

### Pro akční scény:

```python
# CogVideoX prompt
"person running through busy city street at night,
neon signs, rain reflections, dynamic camera tracking shot,
cinematic action scene, highly detailed"

# Settings
num_frames = 49
cfg = 7.0  # Vyšší pro více detailů v pohybu
```

## 📊 Požadavky GPU

| Workflow | VRAM min | VRAM doporučeno | GPU |
|----------|----------|-----------------|-----|
| Text-to-Video (CogVideoX) | 20GB | 24GB | RTX 3090, A5000, RTX 4090 |
| Image-to-Video (SVD) | 16GB | 20GB | RTX 3090, A5000 |
| Hybrid (SDXL+SVD) | 20GB | 24GB | RTX 3090, A5000, RTX 4090 |

## ⏱️ Časy generování

| Workflow | GPU | Čas |
|----------|-----|-----|
| Text-to-Video 6s | RTX 4090 | ~5-8 min |
| Image-to-Video 4s | RTX 4090 | ~2-4 min |
| Hybrid | RTX 4090 | ~6-10 min |

## 🎯 Příklady promptů

### Realistické portréty:
```
"close-up portrait of elderly fisherman, weathered skin,
deep wrinkles, ocean in background, golden hour,
professional photography, Canon 5D, photorealistic"
```

### Krajiny:
```
"mountain landscape at sunrise, mist rolling through valley,
pine trees, golden light rays, cinematic nature shot,
drone footage, 4k"
```

### Městské scény:
```
"rainy night in Tokyo, neon signs reflecting on wet streets,
people with umbrellas, cars passing by, cinematic shot,
blade runner aesthetic"
```

## 🔧 Troubleshooting

### Out of memory
- Snižte `num_frames` nebo `video_frames`
- Snižte rozlišení
- Použijte menší `batch_size`

### Špatná kvalita CogVideoX
- Zvyšte `steps` (50→60)
- Upravte `cfg` (zkuste 5-7)
- Přidejte více detailů do promptu

### SVD příliš statické
- Zvyšte `motion_bucket_id`
- Zkuste jiný seed
- Zajistěte že vstupní obrázek má "prostor pro pohyb"

## 📈 Rozšíření na 10-12s video

Pro delší video můžete:

1. **Extended generation** - postupné prodlužování
2. **Multi-segment** - spojení více videí s crossfade
3. **Frame interpolation** - zvýšení FPS pomocí AI

Kontaktujte mě pro pokročilé workflow!

---

**Vytvořeno pro produkční použití na RunPod** 🚀
