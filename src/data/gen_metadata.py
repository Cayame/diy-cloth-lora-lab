import argparse, json, os, random, yaml
from pathlib import Path

def load_space(yaml_path):
    with open(yaml_path, 'r', encoding='utf-8') as f:
        space = yaml.safe_load(f)
    for k in ['style','garment','cut','sleeves','length','material','pattern']:
        if k not in space:
            space[k] = []
    space.setdefault('prefix', 'garment++')
    space.setdefault('negatives', [])
    return space

def synth_caption(space):
    parts = [space['prefix']]
    pick = lambda k: random.choice(space[k]) if space[k] else None
    for k in ['garment','material','pattern','sleeves','length','cut','style']:
        v = pick(k)
        if v: parts.append(v)
    parts += ["full body or waist-up", "studio lighting"]
    return ", ".join(parts)

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--images', required=True)
    ap.add_argument('--yaml', required=True)
    ap.add_argument('--out', required=True)
    ap.add_argument('--mode', choices=['assist','validate'], default='assist')
    args = ap.parse_args()

    space = load_space(args.yaml)
    img_dir = Path(args.images)

    existing = {}
    if os.path.exists(args.out):
        with open(args.out,'r',encoding='utf-8') as f:
            for line in f:
                try:
                    o = json.loads(line)
                    existing[o['file_name']] = o['text']
                except Exception:
                    pass

    out = open(args.out, 'w', encoding='utf-8')
    n_new = 0
    for p in sorted(img_dir.glob('**/*')):
        if p.suffix.lower() not in {'.jpg','.jpeg','.png','.webp'}:
            continue
        fn = str(p.relative_to(img_dir))
        txt_path = p.with_suffix('.txt')
        if args.mode=='assist':
            if fn in existing:
                text = existing[fn]
            elif txt_path.exists():
                text = txt_path.read_text(encoding='utf-8').strip()
            else:
                text = synth_caption(space)
                n_new += 1
        else:  # validate
            text = existing.get(fn, txt_path.read_text(encoding='utf-8').strip() if txt_path.exists() else '')
        out.write(json.dumps({"file_name": fn, "text": text}, ensure_ascii=False)+"
")
    out.close()
    print(f"Wrote {args.out}. New captions: {n_new}")

if __name__ == '__main__':
    main()
