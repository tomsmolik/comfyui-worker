# Production Image - Profesionální foto atelier

**Kompletní AI řešení pro foto atelier** - text-to-image, image-to-image, inpainting, restaurace, upscaling

## 🎯 Vlastnosti

✅ **Text-to-Image** - Generování fotek z promptů
✅ **Image-to-Image** - Úprava existujících fotek
✅ **Inpainting** - Vymazání pozadí, objektů
✅ **Photo Restoration** - Restaurace starých fotek
✅ **Face Restoration** - Oprava obličejů (GFPGAN, CodeFormer)
✅ **Upscaling** - 4x zvětšení (RealESRGAN)
✅ **28 LoRA modelů** - Styly, textury, efekty
✅ **RunPod ready** - Připraveno pro produkci

## 📦 Zahrnuté modely

| Model | Velikost | Použití |
|-------|----------|---------|
| **SDXL Base 1.0** | ~7GB | Text-to-image, img2img ⭐ |
| **SDXL Inpaint** | ~7GB | Inpainting, background removal |
| **RealVisXL v4** | ~6GB | Enhanced photorealism |
| **FLUX.1-dev** | ~23GB | State-of-the-art generation ⭐ |
| **FLUX.1-Fill-dev** | ~23GB | Professional inpainting ⭐⭐⭐ |
| **RealESRGAN x4** | ~65MB | Upscaling ⭐ |
| **GFPGAN v1.4** | ~350MB | Face restoration ⭐ |
| **CodeFormer** | ~360MB | Face restoration (alt) |
| **SAM ViT-H** | ~2.5GB | Segment Anything |
| **28 LoRAs** | ~3GB | Styly, textury |

**Celkem**: ~75-80GB

## 🚀 Instalace

```bash
cd workflows/production-image

# Build s automatickým stažením modelů
docker build -f Dockerfile.download -t comfyui-image-prod .

# Spustit
docker-compose up -d
```

ComfyUI: http://localhost:8188

## 📝 Workflow soubory

**Dostupné workflows:**
1. `workflow-text-to-image.json` - SDXL text-to-image
2. `workflow-flux-text-to-image.json` - FLUX text-to-image ⭐
3. `workflow-img2img-multi-lora.json` - Image enhancement + LoRAs
4. `workflow-photo-restoration.json` - SDXL restoration
5. `workflow-flux-restoration.json` - FLUX restoration ⭐
6. `workflow-inpainting.json` - SDXL inpainting
7. `workflow-flux-inpainting.json` - FLUX inpainting ⭐⭐⭐
8. `workflow-upscale.json` - Simple upscaling

---

### 1. `workflow-text-to-image.json` - Text-to-Image

Generování fotek z promptů.

**Použití:**
- Vytvoření fotek z popisu
- Professional headshots
- Product photography
- Artistic renders

**Parametry:**
- Rozlišení: 512-1536px
- Steps: 25-40
- LoRA: Volitelné

### 2. `workflow-img2img-multi-lora.json` - Image-to-Image

Úprava a enhancement existujících fotek.

**Použití:**
- Změna stylu (fotka → malba)
- Přidání detailů/textur
- Retušování
- Fashion enhancement

**Stackované LoRy**: Až 3-4 najednou

### 3. `workflow-photo-restoration.json` ⭐ PRO ATELIER

**Kompletní restaurace starých fotek:**

**Flow:**
1. **Upscale 4x** (RealESRGAN)
2. **Face Restoration** (GFPGAN/CodeFormer)
3. **AI Enhancement** (SDXL + denoise 0.3)
4. **Detail boost** (LoRAs)

**Použití:**
```python
# Nahrajete starou rozmazanou fotku
workflow["1"]["inputs"]["image"] = "old_photo.jpg"

# Oprava obličejů
workflow["3"]["inputs"]["model_name"] = "GFPGANv1.4.pth"

# Jemný enhancement
workflow["10"]["inputs"]["denoise"] = 0.3  # Nízké pro zachování originality
```

### 4. `workflow-inpainting.json` - Inpainting (SDXL)

**Vymazání pozadí, objektů, výplň (SDXL):**

**Použití:**
- Odstranění pozadí
- Vymazání objektů
- Změna části obrázku

**Potřebujete:**
- Vstupní obrázek
- Mask (černobílá maska - bílá = vymazat)

```python
workflow["1"]["inputs"]["image"] = "photo.jpg"
workflow["2"]["inputs"]["mask"] = "mask.png"  # Bílá = vymazat
workflow["4"]["inputs"]["text"] = "natural background, seamless"
```

### 4b. `workflow-flux-inpainting.json` - Inpainting (FLUX) ⭐⭐⭐

**Profesionální inpainting s FLUX.1-Fill-dev:**

**Výhody vs SDXL:**
- ✅ Vyšší kvalita výplně
- ✅ Lepší zachování kontextu
- ✅ Plynulejší přechody
- ✅ Realistické textury

**Použití:**
```python
workflow["1"]["inputs"]["image"] = "photo.jpg"
workflow["2"]["inputs"]["mask"] = "mask.png"  # Bílá = vymazat
workflow["6"]["inputs"]["text"] = "professional photography, natural background"
workflow["9"]["inputs"]["steps"] = 25
workflow["9"]["inputs"]["cfg"] = 3.5
```

### 5. `workflow-upscale.json` - Upscaling

Jednoduchý 4x upscale.

**Použití:**
- Zvětšení malých fotek
- Příprava pro tisk
- Enhancement nízké kvality

## 🎬 RunPod API použití

### Text-to-Image

```python
import json

workflow = load('workflow-text-to-image.json')

# Prompt
workflow["3"]["inputs"]["text"] = "professional headshot, business woman, studio lighting"

# LoRA
workflow["2"]["inputs"]["lora_name"] = "corporate_headshots.safetensors"
workflow["2"]["inputs"]["strength_model"] = 0.9

# Rozlišení
workflow["5"]["inputs"]["width"] = 1024
workflow["5"]["inputs"]["height"] = 1024

payload = {"input": {"workflow": workflow}}
```

### Restaurace staré fotky ⭐

```python
import base64

# Načíst starou fotku
with open('old_photo.jpg', 'rb') as f:
    image_data = base64.b64encode(f.read()).decode('utf-8')

workflow = load('workflow-photo-restoration.json')
workflow["1"]["inputs"]["image"] = image_data

# Upscale model
workflow["2"]["inputs"]["upscale_model_name"] = "RealESRGAN_x4plus.pth"

# Face restoration
workflow["3"]["inputs"]["model_name"] = "GFPGANv1.4.pth"

# AI enhancement (jemné!)
workflow["10"]["inputs"]["denoise"] = 0.3  # 0.2-0.4 pro zachování originality
workflow["10"]["inputs"]["cfg"] = 6

payload = {"input": {"workflow": workflow}}
```

### Vymazání pozadí (Inpainting)

**FLUX.1-Fill-dev (doporučeno):**
```python
# Vstupní foto
with open('portrait.jpg', 'rb') as f:
    image_data = base64.b64encode(f.read()).decode('utf-8')

# Maska (bílá = vymazat)
with open('background_mask.png', 'rb') as f:
    mask_data = base64.b64encode(f.read()).decode('utf-8')

workflow = load('workflow-flux-inpainting.json')
workflow["1"]["inputs"]["image"] = image_data
workflow["2"]["inputs"]["mask"] = mask_data

# Co chcete místo pozadí
workflow["6"]["inputs"]["text"] = "professional studio background, gradient gray, photorealistic"
workflow["9"]["inputs"]["steps"] = 25
workflow["9"]["inputs"]["cfg"] = 3.5

payload = {"input": {"workflow": workflow}}
```

**SDXL Inpaint (alternativa):**
```python
workflow = load('workflow-inpainting.json')
workflow["1"]["inputs"]["image"] = image_data
workflow["2"]["inputs"]["mask"] = mask_data
workflow["4"]["inputs"]["text"] = "professional studio background, gradient gray"

payload = {"input": {"workflow": workflow}}
```

### Upscaling 4x

```python
workflow = load('workflow-upscale.json')
workflow["1"]["inputs"]["image"] = image_data
workflow["2"]["inputs"]["upscale_model_name"] = "RealESRGAN_x4plus.pth"

payload = {"input": {"workflow": workflow}}
```

## 🎨 LoRA modely

**Stejné jako production-video** - 28 LoRy:

| Kategorie | Počet | Top LoRy |
|-----------|-------|----------|
| Fotografie | 6 | realistic_vision, studio_portrait, product |
| Umění | 3 | oil_painting, watercolor, pencil |
| Cinematic | 6 | film_grain, cinematic_lut |
| Business | 4 | corporate, beauty_retouch |
| Efekty | 3 | bokeh, dof, lighting |
| **Textury** | 6 | fabric, wood, metal, stone, leather, skin |

### Použití s restaurací:

```python
# Pro portréty
workflow["6"]["inputs"]["lora_name"] = "skin_textures_pro.safetensors"
workflow["6"]["inputs"]["strength_model"] = 0.6  # Nízká síla

# Pro produkty
workflow["6"]["inputs"]["lora_name"] = "wood_textures.safetensors"
```

## 💡 Případy použití pro atelier

### 1. **Restaurace starého portrétu**

```python
workflow = "photo-restoration"
upscale = "RealESRGAN_x4plus"
face_restore = "GFPGANv1.4"
lora = "skin_detail" (0.5)
denoise = 0.3
```

### 2. **Business headshot z běžné fotky**

```python
workflow = "img2img-multi-lora"
loras = [
    ("corporate_headshots", 0.9),
    ("perfect_lighting", 0.6),
    ("add_detail", 0.6)
]
denoise = 0.5
```

### 3. **Produktová fotka - úprava pozadí**

```python
workflow = "inpainting"
mask = "background_mask.png"
prompt = "white studio background, professional product photography"
```

### 4. **Fashion - enhancement látky**

```python
workflow = "img2img-multi-lora"
loras = [
    ("fashion_editorial", 0.8),
    ("fabric_textures", 0.7)
]
denoise = 0.4
```

### 5. **Vymazání nežádoucích objektů**

```python
workflow = "inpainting"
mask = "object_mask.png"  # Vyznačený objekt
prompt = "seamless background matching surroundings"
```

## 📊 Porovnání modelů

### Face Restoration:

| Model | Kvalita | Rychlost | Kdy použít |
|-------|---------|----------|------------|
| **GFPGAN v1.4** | ⭐⭐⭐⭐ | Rychlá | Standardní portréty ⭐ |
| **CodeFormer** | ⭐⭐⭐⭐⭐ | Pomalejší | Velmi poškozené fotky |

### Upscale modely:

| Model | Účel | Kvalita |
|-------|------|---------|
| **RealESRGAN x4** | Univerzální | ⭐⭐⭐⭐⭐ |
| **RealESRGAN anime** | Anime/kreslené | ⭐⭐⭐⭐⭐ |
| **ESRGAN 4x** | Alterantiva | ⭐⭐⭐⭐ |

### Inpainting modely:

| Model | Kvalita | Rychlost | Kdy použít |
|-------|---------|----------|------------|
| **FLUX.1-Fill-dev** | ⭐⭐⭐⭐⭐ | Pomalejší | Profesionální výsledky ⭐⭐⭐ |
| **SDXL Inpaint** | ⭐⭐⭐⭐ | Rychlejší | Běžné úpravy, testování |

## ⚙️ GPU požadavky

| Workflow | VRAM min | VRAM doporučeno |
|----------|----------|-----------------|
| **SDXL workflows** |
| Text-to-image | 8GB | 12GB |
| Img2img | 8GB | 12GB |
| Photo restoration | 12GB | 16GB |
| Inpainting | 10GB | 12GB |
| **FLUX workflows** |
| FLUX text-to-image | 16GB | 24GB |
| FLUX restoration | 18GB | 24GB |
| FLUX inpainting | 18GB | 24GB |
| **Utility** |
| Upscale only | 6GB | 8GB |

## 🎯 Pro produkční atelier

### Typický workflow pro klienta:

1. **Příjem**: Klient nahraje starou fotku
2. **Upscale**: 4x zvětšení (RealESRGAN)
3. **Face restore**: Oprava obličejů (GFPGAN)
4. **Enhancement**: SDXL + LoRy (denoise 0.3)
5. **Výstup**: Restaurovaná fotka v high-res

### Pricing tier (příklad):

- **Basic**: Upscale only (~5s)
- **Standard**: Upscale + Face restore (~30s)
- **Premium**: Full restoration + LoRA enhancement (~2 min)

## 🔧 Troubleshooting

### Restaurace moc mění originál
- Snižte `denoise` na 0.2-0.3
- Snižte LoRA sílu na 0.4-0.5
- Použijte CodeFormer místo GFPGAN

### Face restoration nefunguje
- Zkontrolujte že fotka obsahuje obličej
- Zvyšte `codeformer_fidelity` (0.5 → 0.8)
- Zkuste jiný model (GFPGAN ↔ CodeFormer)

### Inpainting má artefakty
- Zvyšte `grow_mask_by` (6 → 10)
- Zvyšte steps (30 → 40)
- Upravte prompt pro lepší match

---

**Kompletní foto atelier v jednom Docker image!** 🎨📸
