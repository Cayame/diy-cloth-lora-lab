import argparse, torch, os
from diffusers import AutoPipelineForText2Image
from PIL import Image

def grid(imgs, ncol):
    w,h = imgs[0].size; nrow = (len(imgs)+ncol-1)//ncol
    canvas = Image.new('RGB', (w*ncol, h*nrow))
    for i,img in enumerate(imgs):
        canvas.paste(img,(w*(i%ncol), h*(i//ncol)))
    return canvas

ap = argparse.ArgumentParser()
ap.add_argument('--model', required=True)
ap.add_argument('--lora', default=None)
ap.add_argument('--prompts', default='src/eval/prompt_matrix.txt')
ap.add_argument('--outdir', default='outputs/eval')
ap.add_argument('--steps', type=int, default=30)
ap.add_argument('--gs', type=float, default=7.0)
ap.add_argument('--seeds', type=int, nargs='+', default=[42,123,777])
args = ap.parse_args()

pipe = AutoPipelineForText2Image.from_pretrained(args.model, torch_dtype=torch.float16).to('cuda')
if args.lora:
    pipe.load_lora_weights(args.lora)
os.makedirs(args.outdir, exist_ok=True)

with open(args.prompts,'r',encoding='utf-8') as f:
    prompts = [l.strip() for l in f if l.strip() and not l.strip().startswith('#')]

for ptxt in prompts:
    imgs=[]
    for s in args.seeds:
        g = torch.Generator(device='cuda').manual_seed(s)
        img = pipe(ptxt, num_inference_steps=args.steps, guidance_scale=args.gs, generator=g).images[0]
        imgs.append(img)
    gimg = grid(imgs, ncol=len(args.seeds))
    safe_name = ptxt[:70].replace(' ','_').replace(',','_')
    gimg.save(os.path.join(args.outdir, f"{safe_name}.jpg"))
print('Eval done ->', args.outdir)
