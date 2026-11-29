# LTX-Video 2B text-to-video through a running ComfyUI (start it with --offline on 127.0.0.1:8188).
# usage: python tools/comfy-ltx.py "prompt in English, no text in frame" [width height frames prefix]
# 512x320x25 took 90 s on a GTX 1070 (6 s sampling, the rest is loading). Frames must be 8n+1; sizes multiples of 32.
import json, time, urllib.request, sys
a = sys.argv[1:]
PROMPT = a[0] if a else "slow aerial shot over golden desert dunes at sunset, soft light, cinematic"
W, H, N = (int(a[1]), int(a[2]), int(a[3])) if len(a) >= 4 else (512, 320, 25)
PREFIX = a[4] if len(a) >= 5 else "ltx/clip"
B = "http://127.0.0.1:8188"
wf = {
  "1": {"class_type": "CheckpointLoaderSimple", "inputs": {"ckpt_name": "ltxv-2b-0.9.8-distilled.safetensors"}},
  "2": {"class_type": "CLIPLoader", "inputs": {"clip_name": "t5xxl_fp8_e4m3fn_scaled.safetensors", "type": "ltxv"}},
  "3": {"class_type": "CLIPTextEncode", "inputs": {"text": PROMPT, "clip": ["2", 0]}},
  "4": {"class_type": "CLIPTextEncode", "inputs": {"text": "text, watermark, blurry, distorted", "clip": ["2", 0]}},
  "5": {"class_type": "LTXVConditioning", "inputs": {"positive": ["3", 0], "negative": ["4", 0], "frame_rate": 24}},
  "6": {"class_type": "EmptyLTXVLatentVideo", "inputs": {"width": W, "height": H, "length": N, "batch_size": 1}},
  "7": {"class_type": "KSampler", "inputs": {"model": ["1", 0], "seed": 42, "steps": 8, "cfg": 1.0, "sampler_name": "euler", "scheduler": "simple", "positive": ["5", 0], "negative": ["5", 1], "latent_image": ["6", 0], "denoise": 1.0}},
  "8": {"class_type": "VAEDecode", "inputs": {"samples": ["7", 0], "vae": ["1", 2]}},
  "9": {"class_type": "SaveAnimatedWEBP", "inputs": {"images": ["8", 0], "filename_prefix": PREFIX, "fps": 24, "lossless": False, "quality": 80, "method": "default"}},
}
req = urllib.request.Request(B + "/prompt", data=json.dumps({"prompt": wf}).encode(), headers={"Content-Type": "application/json"})
pid = json.load(urllib.request.urlopen(req))["prompt_id"]
t0 = time.time()
while True:
    h = json.load(urllib.request.urlopen(f"{B}/history/{pid}"))
    if pid in h:
        st = h[pid]["status"]
        print("status", st.get("status_str"), "seconds", round(time.time() - t0))
        if st.get("status_str") != "success":
            print(json.dumps(st.get("messages", [])[-2:], ensure_ascii=False)[:1500])
        print(json.dumps(h[pid]["outputs"])[:300])
        break
    if time.time() - t0 > 1500:
        print("timeout"); sys.exit(1)
    time.sleep(5)
