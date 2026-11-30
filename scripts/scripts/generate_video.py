#!/usr/bin/env python3
"""Image -> short video using the free Wan2.2 Space on Hugging Face (ZeroGPU).
Setup:  pip install gradio_client
        export HF_TOKEN=hf_xxx   (free read token, never commit it)
Run:    python scripts/generate_video.py product.jpg out.mp4 "slow push in on the product" 3
"""
import os, sys, shutil
from gradio_client import Client, handle_file

img, out = sys.argv[1], sys.argv[2]
prompt = sys.argv[3] if len(sys.argv) > 3 else "slow smooth camera push in on the product, soft studio light, product stays sharp"
secs = float(sys.argv[4]) if len(sys.argv) > 4 else 3
token = os.environ.get("HF_TOKEN")
if not token:
    sys.exit("Set HF_TOKEN first (free read token from huggingface.co/settings/tokens)")
c = Client("Saravutw/WAN2.2_I2V_LIGHTNING_4-8step_custom", token=token)
r = c.predict(input_image=handle_file(img), last_image=None, prompt=prompt, steps=4,
              duration_seconds=secs, guidance_scale=1, guidance_scale_2=1, seed=42,
              randomize_seed=False, quality=5, scheduler="UniPCMultistep", flow_shift=3.0,
              frame_multiplier=16, safe_mode=False, video_component=True, api_name="/generate_video")
shutil.copy(r[0], out)
print("saved", out)
