#!/usr/bin/env bash
set -euo pipefail
INDIR=${1:?"diffusers dir required"}
OUTFILE=${2:?"output .safetensors path required"}
# NOTE: diffusers format conversion tooling changes over time; if the line below fails,
# consult your installed diffusers version docs for the correct entry point.
python -m diffusers.pipelines.stable_diffusion.convert_from_ckpt \
  --dump_path "$INDIR" \
  --to_safetensors \
  --from_safetensors \
  --checkpoint_path "$OUTFILE"
echo "Wrote: $OUTFILE"
