.PHONY: env dedup meta train-sd15 train-sdxl eval bake pack

env:
	bash scripts/setup_env.sh

dedup:
	python src/data/dedup_phash.py --indir data/images --out data/images_clean --threshold 8

meta:
	python src/data/gen_metadata.py --images data/images --yaml configs/label_space.yaml --out data/metadata.jsonl --mode assist

train-sd15:
	bash scripts/train_lora_sd15.sh

train-sdxl:
	bash scripts/train_lora_sdxl.sh

eval:
	python src/eval/run_eval.py --model runwayml/stable-diffusion-v1-5 --lora outputs/lora/sd15_cloth --prompts src/eval/prompt_matrix.txt --outdir outputs/eval/sd15_lora

bake:
	python scripts/bake_lora.py --base runwayml/stable-diffusion-v1-5 --lora outputs/lora/sd15_cloth --out outputs/baked/MySD15-Cloth
