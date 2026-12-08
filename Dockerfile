# ==========================================
# Universal Base Image (Supports dynamic CPU / GPU switching)
# ==========================================
FROM python:3.11-slim-bookworm

# 1. Install system dependencies (espeak-ng for TTS, curl for healthcheck, libgomp1 for PyTorch)
RUN apt-get update && \
    apt-get install -y --no-install-recommends espeak-ng curl libgomp1 && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app

# 2. Dynamically install PyTorch (Defaults to CPU)
ARG TARGET_DEVICE=cpu
RUN if [ "$TARGET_DEVICE" = "gpu" ]; then \
        echo ">>> Installing GPU PyTorch 2.6.0 (CUDA 11.8)" && \
        pip install --no-cache-dir torch==2.6.0 --index-url https://download.pytorch.org/whl/cu118 ; \
    else \
        echo ">>> Installing CPU PyTorch 2.6.0" && \
        pip install --no-cache-dir torch==2.6.0 --index-url https://download.pytorch.org/whl/cpu ; \
    fi

# Pre-install foundational scientific computing and audio libraries
RUN pip install --no-cache-dir numpy soundfile

# 3. Create a non-root user, working directory, and set permissions
RUN useradd -m -u 1000 appuser && \
    mkdir -p /app/data && \
    chown -R appuser:appuser /app

# 4. Set global offline environment variables (prevents unexpected network calls during runtime)
ENV HOME=/home/appuser
ENV HF_HUB_OFFLINE=1
ENV TRANSFORMERS_OFFLINE=1

# Switch to non-root user by default. No CMD is provided so business images can override it.
USER appuser