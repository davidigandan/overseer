# CUDA runtime base (no compilers/toolchain)
FROM nvidia/cuda:12.1.1-runtime-ubuntu22.04

ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1

# Minimal OS dependencies for Kokoro + audio IO
RUN apt-get update && apt-get install -y --no-install-recommends \
      python3 python3-pip python3-venv \
      espeak-ng \
      libsndfile1 \
      ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Non-root user
RUN useradd -m -u 10001 app
USER app
WORKDIR /home/app

# Put venv in user space
RUN python3 -m venv /home/app/venv
ENV PATH="/home/app/venv/bin:${PATH}"

# Python dependencies
# Install CUDA-enabled torch wheels from PyTorch index (cu121 here).
# Then install kokoro + deps.
RUN python -m pip install --no-cache-dir -U pip \
 && python -m pip install "numpy<2" \
 && python -m pip install --no-cache-dir \
      "torch==2.2.2" --extra-index-url https://download.pytorch.org/whl/cu121 \
 && python -m pip install --no-cache-dir \
      "kokoro==0.9.2" transformers scipy munch soundfile 

RUN python -m pip install --no-cache-dir "spacy==3.8.11" \
 && python -m pip install --no-cache-dir https://github.com/explosion/spacy-models/releases/download/en_core_web_sm-3.8.0/en_core_web_sm-3.8.0-py3-none-any.whl 

# Small CLI entrypoint
COPY --chown=app:app kokoro_tts.py /home/app/kokoro_tts.py
COPY --chown=app:app input.txt /home/app/input.txt
COPY --chown=app:app setup.py /home/app/setup.py
# Default cache locations (mount these as volumes)
# Kokoro weights and voices
ENV HF_HOME=/home/app/.cache/huggingface
# Pytorch extensions & hub cache
ENV TORCH_HOME=/home/app/.cache/torch
# spaCy, pip and misc caches
ENV XDG_CACHE_HOME=/home/app/.cache

# Pre-download Kokoro model for offline use
RUN python -c "from kokoro import KPipeline; pipeline = KPipeline(lang_code='a')"

ENTRYPOINT ["python", "/home/app/kokoro_tts.py"]
