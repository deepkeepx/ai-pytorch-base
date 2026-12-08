# 🧠 ai-pytorch-base

[![Docker Image Size (tag)](https://img.shields.io/docker/image-size/deepkeepx/ai-pytorch-base/gpu?label=GPU%20大小&color=blue)](https://hub.docker.com/r/deepkeepx/ai-pytorch-base)
[![Docker Image Size (tag)](https://img.shields.io/docker/image-size/deepkeepx/ai-pytorch-base/cpu?label=CPU%20大小&color=green)](https://hub.docker.com/r/deepkeepx/ai-pytorch-base)
[![License: Apache 2.0](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)

一个专为 AI 模型推理服务打造的生产级 Docker 基础镜像仓库。

告别反复配置 CUDA 驱动、解决 Python 依赖冲突、处理容器权限报错的日子。我们将最繁琐的底层环境封装成了坚实的“地基”，让你只需专注于业务代码和模型本身。

---

## ✨ 核心特性

- **多栖支持 (CPU/GPU)**：一套 `Dockerfile` 同时支持编译 CPU 版与 GPU 版（基于 CUDA 11.8）。
- **开箱即用**：预装 `PyTorch 2.6.0`、`numpy`、`soundfile` 等核心科学计算与音频处理库。
- **系统级依赖**：内置 `espeak-ng`（语音转音素）、`curl`（健康检查）、`libgomp1`（PyTorch 运行依赖）。
- **安全规范**：默认使用非 Root 用户（`appuser`，UID: 1000）运行，保障容器运行安全。
- **离线优先**：默认开启 HuggingFace / Transformers 离线模式，防止业务运行时意外联网卡顿。
- **极速构建**：充分利用 Docker 分层缓存与多阶段构建，云端发版只需更新几 MB 的业务代码。

---

## 📦 核心组件

| 组件 | 版本 | 说明 |
| :--- | :--- | :--- |
| **Base OS** | Debian 12 (Bookworm Slim) | 轻量级 Linux 底层 |
| **Python** | 3.11 | 主流 AI 框架支持版本 |
| **PyTorch** | 2.6.0 | GPU 版包含 CUDA 11.8 运行库 |
| **Numpy** | 内置 | 科学计算基础库 |
| **SoundFile** | 内置 | 音频读写处理库 |
| **系统库** | espeak-ng, curl, libgomp1 | 满足 TTS/ASR 等音频 AI 业务需求 |

---

## 🚀 快速开始

### 1. 拉取镜像

你可以直接从 Docker Hub 拉取对应的镜像：

```bash
# GPU 版本 (需宿主机装有 NVIDIA 驱动及 nvidia-container-toolkit)
docker pull deepkeepx/ai-pytorch-base:v1.0.0-gpu

# CPU 版本 (适用于任意标准 Linux 服务器)
docker pull deepkeepx/ai-pytorch-base:v1.0.0-cpu
```

### 2. 业务 Dockerfile 最佳实践

在你的业务项目中，直接 `FROM` 此基础镜像。**请务必参考以下模板**（注意用户的切换与离线变量的覆盖）：

```dockerfile
# 1. 引入基础底座 (按需选择 cpu 或 gpu)
FROM deepkeepx/ai-pytorch-base:v1.0.0-gpu

# 2. 切换回 root 用户以安装依赖
USER root
WORKDIR /app

# 3. 【按需】如果构建时需要下载模型，临时关闭离线模式
# ENV HF_HUB_OFFLINE=0
# ENV TRANSFORMERS_OFFLINE=0
# RUN python -c "from huggingface_hub import snapshot_download; ..."

# 4. 安装业务专属依赖 (注意：千万不要在 requirements.txt 中写 torch, numpy, soundfile)
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# 5. 拷贝代码，并赋予 appuser 权限
COPY --chown=appuser:appuser . .

# 6. 切回非 Root 用户运行
USER appuser

# 7. 暴露端口并启动
EXPOSE 8080
HEALTHCHECK --interval=10s --timeout=5s --retries=3 --start-period=30s \
    CMD curl -f http://127.0.0.1:8080/health || exit 1

CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8080"]
```

---

## 🛠️ 适用场景

得益于完整的 PyTorch 环境与底层系统依赖，该镜像可作为以下业务的完美底座：

- 🗣️ **语音合成 (TTS)**：Kokoro, Coqui, VITS, Bark 等。
- 🎙️ **语音识别 (ASR)**：OpenAI Whisper, FunASR, WhisperX 等。
- 🎨 **图像生成**：Stable Diffusion（配合 `diffusers` 库）。
- 📝 **自然语言处理 (NLP)**：各类基于 PyTorch 的轻量级文本模型推理。

---

## ⚠️ 避坑指南与最佳实践

1. **不要在 `requirements.txt` 中重复声明包**：
   基础镜像已内置 `torch`、`numpy`、`soundfile`。如果在业务 `requirements.txt` 中再写一遍，不仅浪费时间，还可能因为版本冲突导致 `import torch` 失败。
2. **权限问题**：
   基础镜像默认用户是 `appuser`（无系统级写权限）。在业务 Dockerfile 中，如果是 `pip install` 或 `apt-get`，请先执行 `USER root`。
3. **多阶段构建（可选）**：
   如果在意最终业务镜像的体积，可将业务 Dockerfile 改为多阶段构建（Multi-stage Build），只将 `site-packages` 和代码复制到最终镜像中，体积可进一步缩小。

---

## 🏗️ 源码构建

如果你需要修改底层依赖或升级版本，可以克隆本仓库并执行：

```bash
# 构建 GPU 版
docker build -f Dockerfile --build-arg TARGET_DEVICE=gpu -t deepkeepx/ai-pytorch-base:v1.0.0-gpu .

# 构建 CPU 版
docker build -f Dockerfile --build-arg TARGET_DEVICE=cpu -t deepkeepx/ai-pytorch-base:v1.0.0-cpu .
```

---

## 📄 License

This project is licensed under the Apache License 2.0 - see the [LICENSE](LICENSE) file for details.
Copyright 2026 DeepkeepX.