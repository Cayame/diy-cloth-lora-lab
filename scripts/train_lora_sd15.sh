#!/usr/bin/env bash
set -euo pipefail
# Requires yq (https://github.com/mikefarah/yq) for YAML parsing. If not available, replace with hard-coded args.
if ! command -v yq >/dev/null 2>&1; then
  echo "yq not found; using defaults from configs/train_sd15.yaml"
  MODEL="runwayml/stable-diffusion-v1-5"
  RES=768
  RANK=32
  ALPHA=16
  LR=1e-4
  TE_LR="null"
  STEPS=6000
  BATCH=1
  ACCUM=8
  SCHED=cosine
  WARM=200
  MP=fp16
  SEED=42
  DATA=data/images
  CAPC=text
  OUT=outputs/lora/sd15_cloth
else
  MODEL=$(yq '.base_model' configs/train_sd15.yaml)
  RES=$(yq '.resolution' configs/train_sd15.yaml)
  RANK=$(yq '.rank' configs/train_sd15.yaml)
  ALPHA=$(yq '.lora_alpha' configs/train_sd15.yaml)
  LR=$(yq '.learning_rate' configs/train_sd15.yaml)
  TE_LR=$(yq '.text_encoder_lr' configs/train_sd15.yaml)
  STEPS=$(yq '.train_steps' configs/train_sd15.yaml)
  BATCH=$(yq '.train_batch_size' configs/train_sd15.yaml)
  ACCUM=$(yq '.grad_accum' configs/train_sd15.yaml)
  SCHED=$(yq '.scheduler' configs/train_sd15.yaml)
  WARM=$(yq '.warmup_steps' configs/train_sd15.yaml)
  MP=$(yq '.mixed_precision' configs/train_sd15.yaml)
  SEED=$(yq '.seed' configs/train_sd15.yaml)
  DATA=$(yq '.train_data_dir' configs/train_sd15.yaml)
  CAPC=$(yq '.caption_column' configs/train_sd15.yaml)
  OUT=$(yq '.output_dir' configs/train_sd15.yaml)
fi

accelerate config default || true
ARGS=(
  -m diffusers.examples.finetune.scripts.text_to_image_lora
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
