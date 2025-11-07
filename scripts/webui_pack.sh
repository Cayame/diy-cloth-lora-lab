#!/usr/bin/env bash
set -euo pipefail
CHKPT=${1:?".safetensors checkpoint required"}
WEBUI_DIR=~/stable-diffusion-webui/models/Stable-diffusion
mkdir -p "$WEBUI_DIR"
cp -v "$CHKPT" "$WEBUI_DIR/"
echo "Copied to $WEBUI_DIR"
