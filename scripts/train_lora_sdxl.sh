#!/usr/bin/env bash
set -euo pipefail
if ! command -v yq >/dev/null 2>&1; then
  echo "yq not found; using defaults from configs/train_sdxl.yaml"
  MODEL="stabilityai/stable-diffusion-xl-base-1.0"
  RES=1024
  RANK=32
  ALPHA=16
  LR=8e-5
  TE_LR="null"
  STEPS=8000
  BATCH=1
  ACCUM=12
  SCHED=cosine
  WARM=400
  MP=fp16
  SEED=42
  DATA=data/images
  CAPC=text
  OUT=outputs/lora/sdxl_cloth
else
  MODEL=$(yq '.base_model' configs/train_sdxl.yaml)
  RES=$(yq '.resolution' configs/train_sdxl.yaml)
  RANK=$(yq '.rank' configs/train_sdxl.yaml)
  ALPHA=$(yq '.lora_alpha' configs/train_sdxl.yaml)
  LR=$(yq '.learning_rate' configs/train_sdxl.yaml)
  TE_LR=$(yq '.text_encoder_lr' configs/train_sdxl.yaml)
  STEPS=$(yq '.train_steps' configs/train_sdxl.yaml)
  BATCH=$(yq '.train_batch_size' configs/train_sdxl.yaml)
  ACCUM=$(yq '.grad_accum' configs/train_sdxl.yaml)
  SCHED=$(yq '.scheduler' configs/train_sdxl.yaml)
  WARM=$(yq '.warmup_steps' configs/train_sdxl.yaml)
  MP=$(yq '.mixed_precision' configs/train_sdxl.yaml)
  SEED=$(yq '.seed' configs/train_sdxl.yaml)
  DATA=$(yq '.train_data_dir' configs/train_sdxl.yaml)
  CAPC=$(yq '.caption_column' configs/train_sdxl.yaml)
  OUT=$(yq '.output_dir' configs/train_sdxl.yaml)
fi

accelerate config default || true
ARGS=(
  -m diffusers.examples.finetune.scripts.text_to_image_lora_sdxl
  --pretrained_model_name_or_path "$MODEL"
  --train_data_dir "$DATA"
  --caption_column "$CAPC"
  --resolution "$RES" --mixed_precision "$MP"
  --use_8bit_adam --learning_rate "$LR"
  --train_batch_size "$BATCH" --gradient_accumulation_steps "$ACCUM"
  --rank "$RANK" --lora_alpha "$ALPHA"
  --max_train_steps "$STEPS" --lr_scheduler "$SCHED" --lr_warmup_steps "$WARM"
  --seed "$SEED" --output_dir "$OUT"
)
if [[ "$TE_LR" != "null" ]]; then
  ARGS+=(--train_text_encoder --text_encoder_lr "$TE_LR")
fi
accelerate launch "${ARGS[@]}"
