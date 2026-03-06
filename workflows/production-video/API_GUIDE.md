# ComfyUI Worker API Guide

Complete guide for using the ComfyUI serverless handler with S3 integration.

---

## 📥 Input Format

### Required Fields

```json
{
  "workflow": { /* ComfyUI workflow JSON */ }
}
```

### Optional Fields

| Field | Type | Default | Description |
|-------|------|---------|-------------|
| `images` | Array | `null` | Input images (base64 or URL) |
| `videos` | Array | `null` | Input videos (base64 or URL) |
| `output_format` | String | `"auto"` | Output format: `"s3_url"`, `"base64"`, or `"auto"` |
| `comfy_org_api_key` | String | `null` | Comfy.org API key for API nodes |

---

## 🎨 Input Images/Videos

### Option 1: Base64 Encoded

```json
{
  "workflow": {...},
  "images": [
    {
      "name": "input.png",
      "image": "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgA..."
    }
  ]
}
```

**Supported formats:**
- With data URI prefix: `data:image/png;base64,{base64_string}`
- Raw base64: `{base64_string}`

### Option 2: URL Download

```json
{
  "workflow": {...},
  "videos": [
    {
      "name": "input.mp4",
      "url": "https://example.com/video.mp4"
    }
  ]
}
```

**Supported sources:**
- Public HTTP/HTTPS URLs
- S3 URLs (including RunPod S3)
- Any publicly accessible file URL

### Mixed Input

You can combine base64 and URL inputs:

```json
{
  "workflow": {...},
  "images": [
    {
      "name": "background.png",
      "url": "https://example.com/bg.png"
    },
    {
      "name": "overlay.png",
      "image": "base64_encoded_string"
    }
  ],
  "videos": [
    {
      "name": "input_video.mp4",
      "url": "https://s3.amazonaws.com/bucket/video.mp4"
    }
  ]
}
```

---

## 📤 Output Format

### `output_format` Options

| Value | Behavior |
|-------|----------|
| `"auto"` | Use S3 if `BUCKET_ENDPOINT_URL` is configured, otherwise base64 |
| `"s3_url"` | Force S3 upload (requires S3 configured) |
| `"base64"` | Force base64 encoding in response |

### Example: S3 Output

```json
{
  "workflow": {...},
  "output_format": "s3_url"
}
```

### Example: Base64 Output

```json
{
  "workflow": {...},
  "output_format": "base64"
}
```

---

## ⏰ TTL (Time To Live)

Control how long S3 objects stay before auto-deletion via **S3 Lifecycle Policy** on bucket prefix.

### Important Note

**RunPod S3 doesn't support per-object tagging**, so TTL is controlled by:
1. **S3 Lifecycle Policy** on the bucket (configured once)
2. **S3_PREFIX** environment variable (organizes files by folder)

The `ttl_days` parameter in requests is **informational only** - actual deletion happens via bucket lifecycle policy.

### Setup Lifecycle Policy (One-Time)

```bash
# Create lifecycle config for 7-day expiration
cat > lifecycle.json <<'EOF'
{
  "Rules": [
    {
      "Id": "Delete old files after 7 days",
      "Status": "Enabled",
      "Prefix": "03-26/",
      "Expiration": {
        "Days": 7
      }
    }
  ]
}
EOF

# Apply to bucket
aws s3api put-bucket-lifecycle-configuration \
  --bucket unjv1ninlo \
  --lifecycle-configuration file://lifecycle.json \
  --endpoint-url https://s3api-eu-ro-1.runpod.io \
  --region eu-ro-1
```

### Different TTL for Different Folders

Use multiple prefixes for different TTLs:

```json
{
  "Rules": [
    {
      "Id": "Delete test files after 1 day",
      "Status": "Enabled",
      "Prefix": "test/",
      "Expiration": {"Days": 1}
    },
    {
      "Id": "Delete production files after 30 days",
      "Status": "Enabled",
      "Prefix": "production/",
      "Expiration": {"Days": 30}
    }
  ]
}
```

Then set `S3_PREFIX=test/` or `S3_PREFIX=production/` in environment.

---

## 📦 Response Format

### Success Response

```json
{
  "images": [
    {
      "filename": "output_00001.png",
      "type": "s3_url",
      "data": "https://bucket.s3.region.runpod.io/prefix/job-id/output_00001.png"
    },
    {
      "filename": "output_00002.png",
      "type": "s3_url",
      "data": "https://bucket.s3.region.runpod.io/prefix/job-id/output_00002.png"
    }
  ],
  "videos": [
    {
      "filename": "output_video.mp4",
      "type": "s3_url",
      "data": "https://bucket.s3.region.runpod.io/prefix/job-id/output_video.mp4"
    }
  ]
}
```

### Response Fields

| Field | Type | Description |
|-------|------|-------------|
| `images` | Array | Static images (.png, .jpg, etc.) |
| `videos` | Array | Animated content (.mp4, .gif, .webp) |
| `errors` | Array | Warning/error messages (optional) |
| `status` | String | Job status (optional) |

### Output Types

| Type | Description | Example |
|------|-------------|---------|
| `s3_url` | S3 URL link | `https://bucket.s3.../file.mp4` |
| `base64` | Base64 encoded string | `iVBORw0KGgoAAAANSUhEU...` |

---

## ❌ Error Response

```json
{
  "error": "Error message description",
  "details": [
    "Detailed error 1",
    "Detailed error 2"
  ]
}
```

### Common Errors

| Error | Cause | Solution |
|-------|-------|----------|
| `Missing 'workflow' parameter` | No workflow in request | Add `workflow` field |
| `output_format='s3_url' requested but BUCKET_ENDPOINT_URL not configured` | S3 not configured | Set S3 env vars or use `output_format: "base64"` |
| `Failed to download from URL` | Invalid or inaccessible URL | Check URL is publicly accessible |
| `'ttl_days' must be a positive integer` | Invalid TTL value | Use integer 1-365 |
| `ComfyUI server not reachable` | ComfyUI crashed (OOM) | Use smaller models or more VRAM |

---

## 🎯 Complete Examples

### Example 1: Text-to-Video with S3 Output

```json
{
  "workflow": {
    "1": {
      "class_type": "DualUMT5TextEncode",
      "inputs": {
        "text": "A cat playing piano",
        "clip": ["2", 0]
      }
    }
    // ... rest of Wan2.2 workflow
  },
  "output_format": "s3_url"
}
```

**Response:**
```json
{
  "videos": [
    {
      "filename": "ComfyUI_00001_.mp4",
      "type": "s3_url",
      "data": "https://unjv1ninlo.s3api-eu-ro-1.runpod.io/03-26/abc123/ComfyUI_00001_.mp4"
    }
  ]
}
```

---

### Example 2: Video Upscale with URL Input

```json
{
  "workflow": {
    // video_upscale_universal.json workflow
  },
  "videos": [
    {
      "name": "input_video.mp4",
      "url": "https://example.com/low-res-video.mp4"
    }
  ],
  "output_format": "s3_url"
}
```

**Response:**
```json
{
  "videos": [
    {
      "filename": "upscaled_video.mp4",
      "type": "s3_url",
      "data": "https://unjv1ninlo.s3api-eu-ro-1.runpod.io/03-26/def456/upscaled_video.mp4"
    }
  ]
}
```

---

### Example 3: Image Generation with Base64 Output

```json
{
  "workflow": {
    // image generation workflow
  },
  "output_format": "base64"
}
```

**Response:**
```json
{
  "images": [
    {
      "filename": "output_00001.png",
      "type": "base64",
      "data": "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg=="
    }
  ]
}
```

---

### Example 4: Multi-Image Input + S3 Output

```json
{
  "workflow": {
    // img2img or compositing workflow
  },
  "images": [
    {
      "name": "input1.png",
      "url": "https://example.com/image1.png"
    },
    {
      "name": "input2.png",
      "url": "https://example.com/image2.png"
    }
  ],
  "output_format": "s3_url"
}
```

**Response:**
```json
{
  "images": [
    {
      "filename": "result_00001.png",
      "type": "s3_url",
      "data": "https://unjv1ninlo.s3api-eu-ro-1.runpod.io/03-26/ghi789/result_00001.png"
    }
  ]
}
```

---

## 🔧 Environment Variables

Required for S3 functionality:

```bash
BUCKET_ENDPOINT_URL=https://bucket-name.s3api-region.runpod.io
BUCKET_ACCESS_KEY_ID=your_access_key
BUCKET_SECRET_ACCESS_KEY=your_secret_key
AWS_DEFAULT_REGION=eu-ro-1
S3_PREFIX=folder-name/          # Optional: prefix for organized storage
S3_OBJECT_TTL_DAYS=7            # Optional: default TTL (overridden by request)
```

---

## 📊 Output Organization

S3 objects are organized as:

```
s3://bucket-name/
  └── {S3_PREFIX}/
      └── {job_id}/
          ├── output_00001.png
          ├── output_00002.png
          └── video.mp4
```

**Example:**
```
s3://unjv1ninlo/
  └── 03-26/
      └── abc123-def456-ghi789/
          ├── ComfyUI_00001_.mp4
          └── frame_00001.png
```

---

## 🎬 Supported Output Types

### Images (→ `images[]`)
- PNG (`.png`)
- JPEG (`.jpg`, `.jpeg`)
- WebP (`.webp`)
- TIFF (`.tiff`)

### Videos (→ `videos[]`)
- MP4 (`.mp4`)
- GIF (`.gif`)
- WebP animated (`.webp`)
- MKV (`.mkv`)
- AVI (`.avi`)

**Note:** Handler automatically detects ComfyUI's `gifs` output and places it in `videos[]` array.

---

## ⚡ Best Practices

### 1. **Use S3 for Large Files**
- Videos > 10 MB → use `output_format: "s3_url"`
- Base64 has overhead (+33% size) and slower transfer

### 2. **Set Appropriate TTL**
- Test runs: `ttl_days: 1`
- Production: `ttl_days: 7-30`
- Archive: `ttl_days: 90-365`

### 3. **URL Input for Chaining**
- Previous job output → Next job input
- No need to re-upload files

### 4. **Monitor Logs**
- Check for warnings about unhandled output types
- Watch for OOM errors (ComfyUI crashes)

### 5. **Error Handling**
- Always check for `error` field in response
- Handle `details` array for specific error info

---

## 🆘 Troubleshooting

### S3 Upload Fails

**Error:** `Could not connect to the endpoint URL`

**Solution:**
1. Check `BUCKET_ENDPOINT_URL` format: `https://bucket.s3api-region.runpod.io`
2. Verify credentials: `BUCKET_ACCESS_KEY_ID`, `BUCKET_SECRET_ACCESS_KEY`
3. Set correct region: `AWS_DEFAULT_REGION=eu-ro-1`
4. Terminate all workers to reload ENV variables

### URL Download Fails

**Error:** `Failed to download from URL`

**Solution:**
1. Ensure URL is publicly accessible (no auth required)
2. Check URL is correct and file exists
3. Verify network connectivity from worker

### ComfyUI Crashes

**Error:** `ComfyUI server not reachable after multiple retries`

**Solution:**
1. Check GPU VRAM (Wan2.2 14B needs 48GB+)
2. Reduce video length/resolution
3. Use smaller models
4. Check worker logs for OOM errors

### TTL Not Working

**Important:** RunPod S3 doesn't support per-object tagging, so TTL works via prefix-based lifecycle policy.

**Solution:**
1. Create and apply S3 Lifecycle Policy on bucket (see TTL section above)
2. Policy must match your `S3_PREFIX` (e.g., `"Prefix": "03-26/"`)
3. Files will be deleted after specified days automatically
4. `ttl_days` in request is informational only - actual TTL comes from bucket policy

---

## 📚 Related Documentation

- [Wan2.2 T2V Workflow](./video_wan2_2_14B_t2v.json)
- [Video Upscale Guide](./README_UPSCALE.md)
- [Model Download Script](./download-models-to-volume.sh)

---

## 🚀 Quick Start

**Minimal request:**
```json
{
  "workflow": { /* your workflow */ }
}
```

**Production request:**
```json
{
  "workflow": { /* your workflow */ },
  "output_format": "s3_url"
}
```

**With URL input:**
```json
{
  "workflow": { /* your workflow */ },
  "videos": [
    {"name": "input.mp4", "url": "https://..."}
  ],
  "output_format": "s3_url"
}
```

---

**Ready to deploy!** 🎯
