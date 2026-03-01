# LoRA Modely - Návod k použití

## 📦 Zahrnuté LoRy (automaticky stažené)

| LoRA | Účel | Použití | Doporučená síla |
|------|------|---------|-----------------|
| **realistic_vision_v5** | Photorealism | Realistické osoby, portréty | 0.7-0.9 |
| **detail_tweaker** | Detail enhancement | Přidání jemných detailů | 0.5-0.8 |
| **add_detail** | Quality boost | Celková kvalita | 0.6-0.9 |
| **film_grain** | Cinematic look | Filmový vzhled | 0.3-0.6 |
| **skin_detail** | Portrait enhancement | Detaily kůže, vrásek | 0.5-0.8 |
| **perfect_lighting** | Lighting control | Lepší světlo | 0.4-0.7 |

## 🎯 Jak použít LoRy v API

### Základní použití

```python
import json

# Načíst workflow s LoRA
with open('workflow-hybrid-with-lora.json', 'r') as f:
    workflow = json.load(f)

# Změnit LoRU a její sílu
workflow["2"]["inputs"]["lora_name"] = "realistic_vision_v5.safetensors"
workflow["2"]["inputs"]["strength_model"] = 0.8  # 0-1
workflow["2"]["inputs"]["strength_clip"] = 0.8   # 0-1

# Váš prompt
workflow["3"]["inputs"]["text"] = "elderly man portrait, wise expression"

payload = {"input": {"workflow": workflow}}
```

### Vypnutí LoRy

```python
# Metoda 1: Nastavit sílu na 0
workflow["2"]["inputs"]["strength_model"] = 0.0
workflow["2"]["inputs"]["strength_clip"] = 0.0

# Metoda 2: Použít workflow bez LoRy
with open('workflow-text-image-video.json', 'r') as f:
    workflow = json.load(f)  # Tento nemá LoRA node
```

### Kombinace více LoRy

Pro stackování LoRy přidejte další LoraLoader nodes:

```json
{
  "2": {
    "inputs": {
      "lora_name": "realistic_vision_v5.safetensors",
      "strength_model": 0.8,
      "strength_clip": 0.8,
      "model": ["1", 0],
      "clip": ["1", 1]
    },
    "class_type": "LoraLoader"
  },
  "2b": {
    "inputs": {
      "lora_name": "film_grain.safetensors",
      "strength_model": 0.5,
      "strength_clip": 0.5,
      "model": ["2", 0],
      "clip": ["2", 1]
    },
    "class_type": "LoraLoader"
  }
}
```

## 🎬 Příklady pro různé scény

### 1. Realistický portrét staré osoby

```python
workflow["2"]["inputs"]["lora_name"] = "realistic_vision_v5.safetensors"
workflow["2"]["inputs"]["strength_model"] = 0.9
workflow["2"]["inputs"]["strength_clip"] = 0.9

workflow["3"]["inputs"]["text"] = """
elderly woman, aged 75, deep wrinkles, wise eyes,
gentle expression, soft window light,
professional portrait photography, Canon 85mm f/1.4
"""
```

**+ Přidat skin detail:**
```python
# Druhá LoRA pro kůži
workflow["2b"] = {
    "inputs": {
        "lora_name": "skin_detail.safetensors",
        "strength_model": 0.7,
        "model": ["2", 0],
        "clip": ["2", 1]
    }
}
```

### 2. Cinematic krajina

```python
workflow["2"]["inputs"]["lora_name"] = "film_grain.safetensors"
workflow["2"]["inputs"]["strength_model"] = 0.6

workflow["3"]["inputs"]["text"] = """
mountain valley at golden hour, mist rolling through trees,
cinematic wide shot, 35mm film aesthetic,
professional nature photography
"""
```

### 3. Detailní cityscape

```python
workflow["2"]["inputs"]["lora_name"] = "add_detail.safetensors"
workflow["2"]["inputs"]["strength_model"] = 0.8

workflow["3"]["inputs"]["text"] = """
rainy night in Tokyo, neon signs, wet streets,
people with umbrellas, highly detailed,
professional street photography
"""
```

### 4. Perfektní osvětlení

```python
workflow["2"]["inputs"]["lora_name"] = "perfect_lighting.safetensors"
workflow["2"]["inputs"]["strength_model"] = 0.6

workflow["3"]["inputs"]["text"] = """
product photography, studio lighting,
soft shadows, professional setup
"""
```

## 🔧 Dynamické přepínání LoRy

Pro různé use-case můžete vytvořit helper funkci:

```python
def apply_lora(workflow, lora_type="realistic", strength=0.8):
    loras = {
        "realistic": "realistic_vision_v5.safetensors",
        "detail": "add_detail.safetensors",
        "cinematic": "film_grain.safetensors",
        "portrait": "skin_detail.safetensors",
        "lighting": "perfect_lighting.safetensors",
        "none": None
    }

    lora_file = loras.get(lora_type)

    if lora_file:
        workflow["2"]["inputs"]["lora_name"] = lora_file
        workflow["2"]["inputs"]["strength_model"] = strength
        workflow["2"]["inputs"]["strength_clip"] = strength
    else:
        workflow["2"]["inputs"]["strength_model"] = 0.0
        workflow["2"]["inputs"]["strength_clip"] = 0.0

    return workflow

# Použití
workflow = load('workflow-hybrid-with-lora.json')
workflow = apply_lora(workflow, "realistic", 0.8)
workflow["3"]["inputs"]["text"] = "your prompt"
```

## 📊 Doporučené kombinace

### Pro portréty:
```python
realistic_vision (0.8) + skin_detail (0.7) + perfect_lighting (0.5)
```

### Pro krajiny:
```python
add_detail (0.8) + film_grain (0.4)
```

### Pro městské scény:
```python
realistic_vision (0.7) + add_detail (0.8)
```

### Pro cinematic look:
```python
film_grain (0.6) + perfect_lighting (0.5)
```

## ⚠️ Poznámky

1. **Síla LoRy**: Začněte s 0.6-0.8, experimentujte
2. **Stackování**: Max 2-3 LoRy najednou
3. **Konfliktní LoRy**: Některé LoRy se nemusí dobře kombinovat
4. **VRAM**: Více LoRy = více VRAM

## 📥 Přidání vlastních LoRy

1. Stáhněte LoRU z CivitAI nebo HuggingFace
2. Nahrajte do `/comfyui/models/loras/` v image
3. Použijte v workflow:
   ```python
   workflow["2"]["inputs"]["lora_name"] = "your_custom_lora.safetensors"
   ```

## 🔗 Zdroje LoRy

- **CivitAI**: https://civitai.com (největší komunita)
- **HuggingFace**: https://huggingface.co/models?other=lora
- **Vlastní**: Natrénujte pomocí Kohya_ss

---

**Pro produkční použití doporučuji začít s `realistic_vision_v5` pro realistické scény!** 🎬
