# Wan 2.1 T2V-1.3B text-to-video through a running ComfyUI (start it with --offline on 127.0.0.1:8188).
# usage: python tools/comfy-wan.py "prompt in English, no text in frame" [width height frames steps prefix]
# Defaults 832x480, 33 frames (about 2 s at 16 fps), 20 steps. Frames must be 4n+1. Slow on a GTX 1070: run it in the background.
import json, time, urllib.request, sys
a = sys.argv[1:]
PROMPT = a[0] if a else "a cup of arabic coffee steaming on a wooden table, morning window light, shallow depth of field, cinematic"
W, H, N = (int(a[1]), int(a[2]), int(a[3])) if len(a) >= 4 else (832, 480, 33)
STEPS = int(a[4]) if len(a) >= 5 else 20
PREFIX = a[5] if len(a) >= 6 else "wan/clip"
B = "http://127.0.0.1:8188"
wf = {
  "1": {"class_type": "UNETLoader", "inputs": {"unet_name": "wan2.1_t2v_1.3B_fp16.safetensors", "weight_dtype": "default"}},
  "2": {"class_type": "CLIPLoader", "inputs": {"clip_name": "umt5_xxl_fp8_e4m3fn_scaled.safetensors", "type": "wan"}},
  "3": {"class_type": "VAELoader", "inputs": {"vae_name": "wan_2.1_vae.safetensors"}},
  "4": {"class_type": "CLIPTextEncode", "inputs": {"text": PROMPT, "clip": ["2", 0]}},
  "5": {"class_type": "CLIPTextEncode", "inputs": {"text": "text, subtitles, watermark, logo, blurry, low quality, distorted, static", "clip": ["2", 0]}},
  "6": {"class_type": "EmptyHunyuanLatentVideo", "inputs": {"width": W, "height": H, "length": N, "batch_size": 1}},
  "7": {"class_type": "ModelSamplingSD3", "inputs": {"model": ["1", 0], "shift": 8.0}},
  "8": {"class_type": "KSampler", "inputs": {"model": ["7", 0], "seed": 7, "steps": STEPS, "cfg": 6.0, "sampler_name": "uni_pc", "scheduler": "simple", "positive": ["4", 0], "negative": ["5", 0], "latent_image": ["6", 0], "denoise": 1.0}},
  "9": {"class_type": "VAEDecode", "inputs": {"samples": ["8", 0], "vae": ["3", 0]}},
  "10": {"class_type": "SaveAnimatedWEBP", "inputs": {"images": ["9", 0], "filename_prefix": PREFIX, "fps": 16, "lossless": False, "quality": 85, "method": "default"}},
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
    if time.time() - t0 > 3600:
        print("timeout"); sys.exit(1)
    time.sleep(10)
