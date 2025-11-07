#!/usr/bin/env bash
set -euo pipefail
# Create and activate environment (conda optional; comment out if not used)
if command -v conda >/dev/null 2>&1; then
  conda create -n cloth-lora python=3.10 -y || true
  source "$(conda info --base)/etc/profile.d/conda.sh"
  conda activate cloth-lora
fi

pip install --upgrade pip
pip install "torch>=2.3" torchvision --index-url https://download.pytorch.org/whl/cu121
pip install diffusers>=0.31 transformers accelerate peft safetensors xformers \
            pillow pyyaml numpy pandas opencv-python imagehash tqdm
echo "Environment ready."
