# 📸 Image-to-Image s LoRy - Kompletní návod

## 🎯 Co je Image-to-Image?

**Nahrajete fotku** → **SDXL + LoRy ji upraví** → **Výstup: Enhanced fotka**

### Použití:
- ✅ Vylepšení starých fotek
- ✅ Změna stylu (fotka → malba)
- ✅ Přidání detailů/textur
- ✅ Retušování
- ✅ Artistický převod

---

## 🔧 Jak to funguje

### Základní flow:
```
Vstupní fotka → VAEEncode → Latent
                              ↓
            SDXL + 3x LoRA + KSampler (denoise 0.4-0.8)
                              ↓
                          VAEDecode → Enhanced fotka
```

### Klíčový parametr: **denoise**
- **0.1-0.3**: Jemné úpravy (barvy, light)
- **0.4-0.6**: Střední změny (styl, textury) ⭐ DOPORUČENO
- **0.7-0.9**: Velké změny (převod na malbu)

---

## 📝 Workflow: `workflow-img2img-multi-lora.json`

### Stackované LoRy (3 za sebou):

```
Node 3: LoRA 1 (Main)     - realistic_vision (0.8)
   ↓
Node 4: LoRA 2 (Texture)  - skin_textures (0.7)
   ↓
Node 5: LoRA 3 (Enhancer) - add_detail (0.6)
```

### API použití:

```python
import json
import base64

# Načíst fotku
with open('old_photo.jpg', 'rb') as f:
    image_data = base64.b64encode(f.read()).decode('utf-8')

# Načíst workflow
with open('workflow-img2img-multi-lora.json', 'r') as f:
    workflow = json.load(f)

# Nastavit fotku
workflow["1"]["inputs"]["image"] = image_data

# Upravit LoRy (volitelné)
workflow["3"]["inputs"]["lora_name"] = "realistic_vision_v5.safetensors"
workflow["3"]["inputs"]["strength_model"] = 0.8

workflow["4"]["inputs"]["lora_name"] = "skin_textures_pro.safetensors"
workflow["4"]["inputs"]["strength_model"] = 0.7

workflow["5"]["inputs"]["lora_name"] = "add_detail.safetensors"
workflow["5"]["inputs"]["strength_model"] = 0.6

# Denoise - jak moc změnit
workflow["9"]["inputs"]["denoise"] = 0.5  # 0.4-0.6 doporučeno

# Prompt (popisuje co chcete)
workflow["6"]["inputs"]["text"] = "photorealistic portrait, enhanced details, professional"

payload = {"input": {"workflow": workflow}}
```

---

## 🎨 Příklady použití

### 1. **Vylepšení staré fotky**

**Vstup**: Stará, rozmazaná fotka portrétu
**LoRy**:
```python
lora1 = "realistic_vision_v5" (0.9)     # Photorealism
lora2 = "skin_textures_pro" (0.7)       # Detaily kůže
lora3 = "add_detail" (0.8)              # Celková kvalita
```
**Denoise**: 0.5-0.6
**Prompt**: "professional portrait, highly detailed, restored old photograph"

### 2. **Převod fotky na olejomalbu**

**Vstup**: Běžná fotka
**LoRy**:
```python
lora1 = "oil_painting_master" (0.9)     # Malířský styl
lora2 = "cinematic_lut" (0.5)           # Barvy
```
**Denoise**: 0.7-0.8
**Prompt**: "oil painting, classical art style, painterly"

### 3. **Fashion - přidání textur**

**Vstup**: Fotka oblečení
**LoRy**:
```python
lora1 = "fashion_editorial" (0.8)       # Fashion styl
lora2 = "fabric_textures" (0.8)         # Látky
lora3 = "add_detail" (0.7)              # Detaily
```
**Denoise**: 0.4-0.5
**Prompt**: "fashion editorial, silk dress with visible fabric texture"

### 4. **Produktová fotka - wood texture**

**Vstup**: Fotka dřevěného produktu
**LoRy**:
```python
lora1 = "product_photography" (0.9)     # Produktový styl
lora2 = "wood_textures" (0.8)           # Dřevo
lora3 = "add_detail" (0.7)              # Kvalita
```
**Denoise**: 0.4-0.5
**Prompt**: "wooden table, oak wood grain texture, professional product photography"

### 5. **Retušování portrétu**

**Vstup**: Portrét s nedokonalostmi
**LoRy**:
```python
lora1 = "beauty_retouch" (0.7)          # Beauty retušování
lora2 = "skin_detail" (0.6)             # Kůže
lora3 = "perfect_lighting" (0.5)        # Světlo
```
**Denoise**: 0.3-0.4 (jemné!)
**Prompt**: "professional beauty portrait, flawless skin, studio lighting"

### 6. **Cinematic look**

**Vstup**: Běžná fotka
**LoRy**:
```python
lora1 = "cinematic_lut" (0.8)           # Filmové barvy
lora2 = "film_grain" (0.5)              # Zrno
lora3 = "bokeh_master" (0.6)            # Bokeh
```
**Denoise**: 0.5-0.6
**Prompt**: "cinematic scene, film grain, teal and orange color grading"

---

## 🔧 Stackování LoRy - Pravidla

### ✅ DOBRÉ kombinace:

#### Pro portréty:
```python
realistic_vision (0.8-0.9) → skin_textures (0.6-0.7) → add_detail (0.6)
```

#### Pro produkty:
```python
product_photography (0.9) → [texture LoRA] (0.7-0.8) → add_detail (0.6)
```

#### Pro umění:
```python
[artistic style] (0.8-0.9) → cinematic_lut (0.5) → film_grain (0.4)
```

#### Pro fashion:
```python
fashion_editorial (0.8) → fabric_textures (0.7) → add_detail (0.6)
```

### ❌ ŠPATNÉ kombinace:

- ❌ `oil_painting + realistic_vision` (konflikt stylů)
- ❌ `bw_film + cinematic_lut` (barvy vs. B&W)
- ❌ `4+ LoRy najednou` (příliš, konflikt)

### 💡 Best Practices:

1. **Maximálně 3-4 LoRy**
2. **Hlavní LoRA nejsilnější** (0.7-0.9)
3. **Podporující LoRy slabší** (0.5-0.7)
4. **Testujte postupně** - začněte s 1 LoRou, pak přidávejte

---

## 📊 Porovnání denoise hodnot

| Denoise | Efekt | Kdy použít |
|---------|-------|------------|
| 0.1-0.2 | Minimální změny | Jen barvy, světlo |
| 0.3-0.4 | Jemné úpravy | Retušování, enhancing |
| 0.5-0.6 | Střední změny ⭐ | Standard, textury |
| 0.7-0.8 | Velké změny | Převod stylu |
| 0.9-1.0 | Téměř nová fotka | Extrémní převody |

---

## 🚀 Dynamické přepínání (Python helper)

```python
def img2img_with_loras(image_path, use_case="portrait", denoise=0.5):
    """
    Image-to-image s automatickým výběrem LoRy podle use case
    """

    # LoRA presety
    lora_presets = {
        "portrait": [
            ("realistic_vision_v5", 0.9),
            ("skin_textures_pro", 0.7),
            ("add_detail", 0.6)
        ],
        "product_wood": [
            ("product_photography", 0.9),
            ("wood_textures", 0.8),
            ("add_detail", 0.7)
        ],
        "product_metal": [
            ("product_photography", 0.9),
            ("metal_textures", 0.8),
            ("add_detail", 0.7)
        ],
        "fashion": [
            ("fashion_editorial", 0.8),
            ("fabric_textures", 0.7),
            ("add_detail", 0.6)
        ],
        "oil_painting": [
            ("oil_painting_master", 0.9),
            ("cinematic_lut", 0.5)
        ],
        "cinematic": [
            ("cinematic_lut", 0.8),
            ("film_grain", 0.5),
            ("bokeh_master", 0.6)
        ],
        "beauty": [
            ("beauty_retouch", 0.7),
            ("skin_detail", 0.6),
            ("perfect_lighting", 0.5)
        ]
    }

    # Načíst workflow
    with open('workflow-img2img-multi-lora.json', 'r') as f:
        workflow = json.load(f)

    # Načíst obrázek
    with open(image_path, 'rb') as f:
        image_data = base64.b64encode(f.read()).decode('utf-8')

    workflow["1"]["inputs"]["image"] = image_data

    # Aplikovat LoRy
    loras = lora_presets.get(use_case, lora_presets["portrait"])

    # LoRA 1
    if len(loras) > 0:
        workflow["3"]["inputs"]["lora_name"] = f"{loras[0][0]}.safetensors"
        workflow["3"]["inputs"]["strength_model"] = loras[0][1]

    # LoRA 2
    if len(loras) > 1:
        workflow["4"]["inputs"]["lora_name"] = f"{loras[1][0]}.safetensors"
        workflow["4"]["inputs"]["strength_model"] = loras[1][1]
    else:
        workflow["4"]["inputs"]["strength_model"] = 0.0  # Vypnout

    # LoRA 3
    if len(loras) > 2:
        workflow["5"]["inputs"]["lora_name"] = f"{loras[2][0]}.safetensors"
        workflow["5"]["inputs"]["strength_model"] = loras[2][1]
    else:
        workflow["5"]["inputs"]["strength_model"] = 0.0  # Vypnout

    # Denoise
    workflow["9"]["inputs"]["denoise"] = denoise

    return workflow

# Použití:
workflow = img2img_with_loras("old_portrait.jpg", "portrait", denoise=0.5)
workflow = img2img_with_loras("wooden_table.jpg", "product_wood", denoise=0.4)
workflow = img2img_with_loras("fashion_photo.jpg", "fashion", denoise=0.5)
```

---

## 📈 Postupný workflow pro klienty

### Krok 1: Základní enhancement
```python
denoise = 0.3
loras = [("add_detail", 0.7)]
```

### Krok 2: + Styl
```python
denoise = 0.5
loras = [
    ("realistic_vision", 0.8),
    ("add_detail", 0.6)
]
```

### Krok 3: + Textury
```python
denoise = 0.5
loras = [
    ("realistic_vision", 0.8),
    ("skin_textures", 0.7),
    ("add_detail", 0.6)
]
```

---

**LoRy fungují perfektně pro img2img! Můžete stackovat až 3-4 najednou!** 🎨
