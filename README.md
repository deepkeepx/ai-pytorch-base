# 🧠 ai-pytorch-base

[![Docker Image Size (tag)](https://img.shields.io/docker/image-size/deepkeepx/ai-pytorch-base/gpu?label=GPU%20Size&color=blue)](https://hub.docker.com/r/deepkeepx/ai-pytorch-base)
[![Docker Image Size (tag)](https://img.shields.io/docker/image-size/deepkeepx/ai-pytorch-base/cpu?label=CPU%20Size&color=green)](https://hub.docker.com/r/deepkeepx/ai-pytorch-base)
[![License: Apache 2.0](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)

a production-ready Docker base image repository designed specifically for AI model inference services.

Say goodbye to the repetitive hassle of configuring CUDA drivers, resolving Python dependency conflicts, and handling container permission errors. We have encapsulated the most tedious foundational environment into a solid bedrock, allowing you to focus solely on your business logic and models.

---

## ✨ Core Features

- **Dual-Architecture Support (CPU/GPU)**: A single `Dockerfile` dynamically builds both CPU and GPU (CUDA 11.8) variants.
- **Batteries-Included**: Pre-installed with `PyTorch 2.6.0`, `numpy`, and `soundfile` for core scientific computing and audio processing.
- **System-Level Dependencies**: Pre-configured with `espeak-ng` (for TTS phonemization), `curl` (for healthchecks), and `libgomp1` (PyTorch runtime dependency).
- **Security-First**: Runs as a non-root user (`appuser`, UID: 1000) by default to ensure container security.
- **Offline-First by Default**: Enforces HuggingFace and Transformers offline modes to prevent unexpected network latency or failures during runtime.
- **Blazing Fast Builds**: Leverages Docker layer caching and multi-stage builds, reducing your business image deployment payload to just a few megabytes.

---

## 📦 Core Components

| Component | Version | Description |
| :--- | :--- | :--- |
| **Base OS** | Debian 12 (Bookworm Slim) | Lightweight Linux foundation |
| **Python** | 3.11 | Mainstream support for AI frameworks |
| **PyTorch** | 2.6.0 | GPU version includes CUDA 11.8 runtime |
| **Numpy** | Built-in | Foundational library for scientific computing |
| **SoundFile** | Built-in | Audio I/O and processing library |
| **System Libs** | espeak-ng, curl, libgomp1 | Satisfies TTS/ASR and general audio AI needs |

---

## 🚀 Quick Start

### 1. Pull the Image

You can pull the pre-built images directly from Docker Hub:

```bash
# GPU Version (Requires NVIDIA drivers and nvidia-container-toolkit on the host)
docker pull deepkeepx/ai-pytorch-base:v1.0.0-gpu

# CPU Version (Suitable for any standard Linux server)
docker pull deepkeepx/ai-pytorch-base:v1.0.0-cpu
```

### 2. Business Dockerfile Best Practices

In your specific business project, simply use `FROM` this base image. **Please adhere to the following template** (Pay special attention to user switching and offline variable overriding):

```dockerfile
# 1. Import the base image (choose cpu or gpu as needed)
FROM deepkeepx/ai-pytorch-base:v1.0.0-gpu

# 2. Switch back to root to install dependencies
USER root
WORKDIR /app

# 3. [Optional] Temporarily disable offline mode if you need to download models during build
# ENV HF_HUB_OFFLINE=0
# ENV TRANSFORMERS_OFFLINE=0
# RUN python -c "from huggingface_hub import snapshot_download; ..."

# 4. Install business-specific dependencies 
# (NOTE: Do NOT include torch, numpy, or soundfile in your requirements.txt)
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# 5. Copy code and assign permissions to appuser
COPY --chown=appuser:appuser . .

# 6. Switch back to the non-root user
USER appuser

# 7. Expose ports and start
EXPOSE 8080
HEALTHCHECK --interval=10s --timeout=5s --retries=3 --start-period=30s \
    CMD curl -f http://127.0.0.1:8080/health || exit 1

CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8080"]
```

---

## 🛠️ Use Cases

Thanks to the complete PyTorch environment and underlying system dependencies, this image serves as a perfect foundation for:

- 🗣️ **Text-to-Speech (TTS)**: Kokoro, Coqui, VITS, Bark, etc.
- 🎙️ **Automatic Speech Recognition (ASR)**: OpenAI Whisper, FunASR, WhisperX, etc.
- 🎨 **Image Generation**: Stable Diffusion (with `diffusers` library).
- 📝 **Natural Language Processing (NLP)**: Inference for various PyTorch-based lightweight text models.

---

## ⚠️ Troubleshooting & Best Practices

1. **Do NOT Duplicate Dependencies**:
   The base image already includes `torch`, `numpy`, and `soundfile`. Listing them again in your business `requirements.txt` not only wastes build time but may also trigger version conflicts that break `import torch`.
2. **Permission Handling**:
   The base image defaults to the `appuser` (no system-level write access). In your business Dockerfile, if you need to run `pip install` or `apt-get`, you MUST execute `USER root` first.
3. **Multi-stage Builds (Optional)**:
   If final image size is critical, you can convert your business Dockerfile to a multi-stage build. Copy only the `site-packages` and your code into the final stage to further reduce the footprint.

---

## 🏗️ Building from Source

If you need to modify underlying dependencies or upgrade versions, clone this repository and run:

```bash
# Build GPU version
docker build -f Dockerfile --build-arg TARGET_DEVICE=gpu -t deepkeepx/ai-pytorch-base:v1.0.0-gpu .

# Build CPU version
docker build -f Dockerfile --build-arg TARGET_DEVICE=cpu -t deepkeepx/ai-pytorch-base:v1.0.0-cpu .
```

---

## 📄 License

This project is licensed under the Apache License 2.0 - see the [LICENSE](LICENSE) file for details.
Copyright 2026 DeepkeepX.