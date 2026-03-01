# Text to Video - AnimateDiff

Jednoduchý **text-to-video** workflow používající AnimateDiff pro generování krátkých videí z textových promptů.

## Vlastnosti

- **Model**: AnimateDiff v2 + DreamShaper 8
- **Velikost**: ~4-5 GB celkem
- **Typ**: Text-to-Video
- **Výstup**: Krátká videa (8-24 framů)
- **Kvalita**: Dobrá kvalita pro lehký model

## Instalace

### Automatický download modelů (doporučeno)

```bash
docker build -f Dockerfile.download -t comfyui-text-to-video .
docker-compose up -d
```

### Manuální instalace modelů

```bash
# Base model (DreamShaper 8)
mkdir -p models/checkpoints
wget -O models/checkpoints/dreamshaper_8.safetensors \
  "https://huggingface.co/Lykon/DreamShaper/resolve/main/DreamShaper_8_pruned.safetensors"

# AnimateDiff motion module
mkdir -p models/animatediff_models
wget -O models/animatediff_models/mm_sd_v15_v2.ckpt \
  "https://huggingface.co/guoyww/animatediff/resolve/main/mm_sd_v15_v2.ckpt"

# VAE
mkdir -p models/vae
wget -O models/vae/vae-ft-mse-840000-ema-pruned.safetensors \
  "https://huggingface.co/stabilityai/sd-vae-ft-mse-original/resolve/main/vae-ft-mse-840000-ema-pruned.safetensors"
```

## Spuštění

```bash
docker-compose up -d
```

ComfyUI: http://localhost:8188

## Použití

### Rychlý start

1. Otevřete ComfyUI (http://localhost:8188)
2. Klikněte **Load** → vyberte `workflow-simple-text-to-video.json`
3. Upravte text prompt (node "CLIPTextEncode - Positive")
4. Klikněte **Queue Prompt**
5. Video se uloží do `outputs/`

### Workflow komponenty

Workflow obsahuje:
- **CheckpointLoader**: Načte DreamShaper model
- **AnimateDiffLoader**: Načte motion module
- **CLIPTextEncode**: Pozitivní a negativní prompty
- **EmptyLatentImage**: Nastavení rozlišení a počtu framů
- **KSampler**: Generování
- **VAEDecode**: Dekódování
- **VideoCombine**: Uložení jako video

### Doporučené parametry

- **Rozlišení**: 512x512 nebo 512x768
- **Frames**: 16 (lehké) až 24 (delší)
- **Steps**: 20-25
- **CFG Scale**: 7-9
- **FPS**: 8
- **Sampler**: euler nebo euler_a
- **Scheduler**: normal

### Příklady promptů

**Pozitivní:**
```
a beautiful sunset over ocean waves, cinematic, smooth motion, high quality
```

**Negativní:**
```
low quality, blurry, distorted, static, no motion
```

## Custom Nodes

- **ComfyUI-AnimateDiff-Evolved**: Pro AnimateDiff support
- **VideoHelperSuite**: Pro práci s video soubory

## Tips

- Pro delší videa zvyšte počet framů (batch size) v EmptyLatentImage
- Pro lepší kvalitu použijte více steps (25-30)
- Pro rychlejší generování snižte rozlišení na 512x512
- AnimateDiff funguje nejlépe s "motion" prompty (waves, walking, flying, etc.)

## Alternativní modely

Místo DreamShaper můžete použít:
- **RealisticVision** - realističtější výsledky
- **Anything V5** - anime styl
- **Deliberate** - umělecký styl

Stačí umístit model do `models/checkpoints/` a změnit v CheckpointLoader node.

## RunPod API

### Nastavení RunPod Endpoint

1. Nahrát Docker image na RunPod:
```bash
docker build -f Dockerfile.download -t your-username/comfyui-text-to-video:latest .
docker push your-username/comfyui-text-to-video:latest
```

2. Vytvořit Serverless Endpoint v RunPod dashboard
3. Použít nahrané image

### API Request Format

#### Základní struktur

```json
{
  "input": {
    "workflow": {
      "2": {
        "inputs": {
          "text": "YOUR POSITIVE PROMPT HERE"
        }
      },
      "3": {
        "inputs": {
          "text": "YOUR NEGATIVE PROMPT HERE"
        }
      },
      "5": {
        "inputs": {
          "width": 512,
          "height": 512,
          "batch_size": 16
        }
      },
      "6": {
        "inputs": {
          "seed": 123456,
          "steps": 20,
          "cfg": 8,
          "sampler_name": "euler",
          "scheduler": "normal"
        }
      }
    }
  }
}
```

#### Kompletní příklad s všemi parametry

```json
{
  "input": {
    "workflow": {
      "2": {
        "inputs": {
          "text": "a beautiful sunset over ocean waves, cinematic, smooth motion, high quality, 4k"
        },
        "class_type": "CLIPTextEncode"
      },
      "3": {
        "inputs": {
          "text": "low quality, blurry, distorted, static, no motion, ugly"
        },
        "class_type": "CLIPTextEncode"
      },
      "5": {
        "inputs": {
          "width": 512,
          "height": 512,
          "batch_size": 16
        },
        "class_type": "EmptyLatentImage"
      },
      "6": {
        "inputs": {
          "seed": -1,
          "steps": 25,
          "cfg": 8,
          "sampler_name": "euler_a",
          "scheduler": "normal",
          "denoise": 1
        },
        "class_type": "KSampler"
      },
      "8": {
        "inputs": {
          "frame_rate": 8,
          "loop_count": 0,
          "filename_prefix": "AnimateDiff",
          "format": "video/h264-mp4",
          "save_output": true
        },
        "class_type": "VHS_VideoCombine"
      }
    }
  }
}
```

### Parametry

| Node ID | Parametr | Popis | Výchozí | Rozsah |
|---------|----------|-------|---------|--------|
| **2** | `text` | Pozitivní prompt | - | text |
| **3** | `text` | Negativní prompt | - | text |
| **5** | `width` | Šířka videa | 512 | 256-1024 |
| **5** | `height` | Výška videa | 512 | 256-1024 |
| **5** | `batch_size` | Počet framů | 16 | 8-24 |
| **6** | `seed` | Random seed (-1 = random) | -1 | -1 nebo číslo |
| **6** | `steps` | Sampling steps | 20 | 15-30 |
| **6** | `cfg` | CFG scale | 8 | 1-20 |
| **6** | `sampler_name` | Sampler | euler | euler, euler_a, dpm_2, etc. |
| **8** | `frame_rate` | FPS výstupního videa | 8 | 6-30 |

### Příklady API Calls

#### cURL

```bash
curl -X POST https://api.runpod.ai/v2/YOUR_ENDPOINT_ID/runsync \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_API_KEY" \
  -d '{
    "input": {
      "workflow": {
        "2": {
          "inputs": {
            "text": "a cat walking on beach, sunset, cinematic"
          }
        },
        "3": {
          "inputs": {
            "text": "low quality, blurry"
          }
        },
        "5": {
          "inputs": {
            "width": 512,
            "height": 512,
            "batch_size": 16
          }
        },
        "6": {
          "inputs": {
            "seed": -1,
            "steps": 20,
            "cfg": 8
          }
        }
      }
    }
  }'
```

#### Python

```python
import requests
import json

RUNPOD_ENDPOINT = "https://api.runpod.ai/v2/YOUR_ENDPOINT_ID/runsync"
API_KEY = "YOUR_API_KEY"

payload = {
    "input": {
        "workflow": {
            "2": {
                "inputs": {
                    "text": "a beautiful landscape with mountains, cinematic, smooth camera movement"
                }
            },
            "3": {
                "inputs": {
                    "text": "low quality, blurry, static"
                }
            },
            "5": {
                "inputs": {
                    "width": 512,
                    "height": 512,
                    "batch_size": 16
                }
            },
            "6": {
                "inputs": {
                    "seed": -1,
                    "steps": 25,
                    "cfg": 8,
                    "sampler_name": "euler_a"
                }
            },
            "8": {
                "inputs": {
                    "frame_rate": 8
                }
            }
        }
    }
}

headers = {
    "Content-Type": "application/json",
    "Authorization": f"Bearer {API_KEY}"
}

response = requests.post(RUNPOD_ENDPOINT, json=payload, headers=headers)
result = response.json()

print("Job ID:", result.get("id"))
print("Status:", result.get("status"))

# Získání URL videa
if result.get("output"):
    video_url = result["output"].get("video_url")
    print("Video URL:", video_url)
```

#### JavaScript/TypeScript

```typescript
const RUNPOD_ENDPOINT = "https://api.runpod.ai/v2/YOUR_ENDPOINT_ID/runsync";
const API_KEY = "YOUR_API_KEY";

const payload = {
  input: {
    workflow: {
      "2": {
        inputs: {
          text: "flying through clouds, aerial view, cinematic"
        }
      },
      "3": {
        inputs: {
          text: "low quality, blurry, distorted"
        }
      },
      "5": {
        inputs: {
          width: 512,
          height: 512,
          batch_size: 16
        }
      },
      "6": {
        inputs: {
          seed: -1,
          steps: 20,
          cfg: 8
        }
      }
    }
  }
};

const response = await fetch(RUNPOD_ENDPOINT, {
  method: "POST",
  headers: {
    "Content-Type": "application/json",
    "Authorization": `Bearer ${API_KEY}`
  },
  body: JSON.stringify(payload)
});

const result = await response.json();
console.log("Video URL:", result.output?.video_url);
```

### Response Format

```json
{
  "id": "job-id-here",
  "status": "COMPLETED",
  "output": {
    "message": "Video generated successfully",
    "video_url": "https://runpod-output.s3.amazonaws.com/...",
    "metadata": {
      "frames": 16,
      "resolution": "512x512",
      "duration_seconds": 2.0
    }
  }
}
```

### Rychlé preset příklady

#### Krátké, rychlé (levné)
```json
{
  "5": {"inputs": {"width": 512, "height": 512, "batch_size": 12}},
  "6": {"inputs": {"steps": 15, "cfg": 7}}
}
```

#### Kvalitní, delší
```json
{
  "5": {"inputs": {"width": 512, "height": 768, "batch_size": 24}},
  "6": {"inputs": {"steps": 30, "cfg": 9}}
}
```

#### Širokoúhlé video
```json
{
  "5": {"inputs": {"width": 768, "height": 512, "batch_size": 16}},
  "8": {"inputs": {"frame_rate": 12}}
}
```

## Troubleshooting

- **Out of memory**: Snižte rozlišení nebo počet framů
- **Staticé video**: Zkuste jiný prompt s více "motion" slovy
- **Špatná kvalita**: Zvyšte steps nebo CFG scale
- **API timeout**: Použijte `/run` endpoint místo `/runsync` pro dlouhé joby
- 
