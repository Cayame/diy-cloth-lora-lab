import argparse
from pathlib import Path
from PIL import Image
import imagehash

parser = argparse.ArgumentParser()
parser.add_argument('--indir', required=True)
parser.add_argument('--out', required=True)
parser.add_argument('--threshold', type=int, default=8)
args = parser.parse_args()

in_dir = Path(args.indir); out_dir = Path(args.out)
out_dir.mkdir(parents=True, exist_ok=True)

hashes = []
kept = 0
for p in sorted(in_dir.glob('**/*')):
    if p.suffix.lower() not in {'.jpg','.jpeg','.png','.webp'}:
        continue
    try:
        h = imagehash.phash(Image.open(p).convert('RGB'))
    except Exception:
        continue
    if any(abs(h - h2) <= args.threshold for h2,_ in hashes):
        continue
    hashes.append((h,p))
    rel = p.relative_to(in_dir)
    (out_dir/rel.parent).mkdir(parents=True, exist_ok=True)
    Image.open(p).save(out_dir/rel)
    kept += 1
print(f"Kept {kept} unique images → {out_dir}")
