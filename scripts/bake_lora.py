import argparse, torch
from diffusers import AutoPipelineForText2Image

parser = argparse.ArgumentParser()
parser.add_argument('--base', required=True, help='base model id or path')
parser.add_argument('--lora', required=True, help='lora folder or safetensors')
parser.add_argument('--out',  required=True, help='output diffusers dir')
args = parser.parse_args()

pipe = AutoPipelineForText2Image.from_pretrained(args.base, torch_dtype=torch.float16)
pipe.load_lora_weights(args.lora)
pipe.fuse_lora()
pipe.save_pretrained(args.out)
print('Baked model saved to', args.out)
