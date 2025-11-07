# diy-cloth-lora-lab

LoRA training lab to **increase clothing diversity** on top of existing Stable Diffusion models.

- 16GB single GPU friendly (batch=1 + grad accumulation)
- SD1.5 / SDXL LoRA launchers
- Multi‑label caption generation from a **clothing factor space** (style/garment/cut/length/material/pattern)
- Evaluation grid for A/B comparison (fixed prompts & seeds)
- Optional baking: LoRA → fused checkpoint (`.safetensors`) for WebUI

## Quick start

```bash
# 1) create environment
bash scripts/setup_env.sh

# 2) (optional) de‑duplicate images
python src/data/dedup_phash.py --indir data/images --out data/images_clean --threshold 8

# 3) generate/validate metadata.jsonl from label_space
python src/data/gen_metadata.py --images data/images --yaml configs/label_space.yaml \
  --out data/metadata.jsonl --mode assist

# 4) train LoRA (choose SD1.5 or SDXL)
bash scripts/train_lora_sd15.sh     # SD1.5, 768 res
# or
bash scripts/train_lora_sdxl.sh     # SDXL, 1024 res (reduce to 768 if OOM)

# 5) evaluate (A/B seeds on prompt matrix)
python src/eval/run_eval.py --model runwayml/stable-diffusion-v1-5 \
  --lora outputs/lora/sd15_cloth --prompts src/eval/prompt_matrix.txt \
  --outdir outputs/eval/sd15_lora

# 6) (optional) bake LoRA → checkpoint for WebUI
python scripts/bake_lora.py \
  --base runwayml/stable-diffusion-v1-5 \
  --lora outputs/lora/sd15_cloth \
  --out outputs/baked/MySD15-Cloth
```

## Data & captions
- Put images in `data/images/` (recommend 1–3k high‑quality, single subject or waist‑up/full‑body composition 40–80% frame).
- Edit `configs/label_space.yaml` with your clothing factor space.
- Run `gen_metadata.py` to create `data/metadata.jsonl`. You can also drop per‑image `.txt` captions next to files; the script will merge or validate.

## Training knobs (baseline)
- SD1.5: rank 32, lr 1e-4, steps 6k–8k, res 768, batch 1 + accum 8
- SDXL:  rank 32, lr 8e-5, steps 8k,    res 1024 (768 if OOM), batch 1 + accum 12
- Consider TE‑LoRA only if new/rare tokens are not understood; keep TE lr small (5e-6) and rank 16.

## Evaluation
- Edit `src/eval/prompt_matrix.txt` to cover garment × material × pattern × cut. The script saves seed‑grids into `outputs/eval/*`.

## License & model usage
Code under MIT; model usage must follow your chosen base model’s license (e.g., SD1.5 RAIL). Do **not** include copyrighted or personally identifiable training data without proper rights.
