# One photo -> a short camera move with real depth (2.5D parallax), for product shots and backgrounds.
# Depth from Depth Anything V2 (reviewed, pinned): Small = Apache-2.0 (default, any use);
# Large = CC-BY-NC (personal videos only, credit "Depth Anything V2" when published).
#
# usage (from the comfyui env, which has torch cu126 + transformers):
#   D:\video-studio-tools\envs\comfyui\Scripts\python.exe tools/depth-parallax.py IMAGE OUT.mp4
#       [--model small|large] [--move orbit|push|pan] [--seconds 4] [--fps 30] [--strength 0.06]
#       [--width 1080 --height 1920] [--depth-png depth.png]
# The image is cover-fitted to the output size. Keep --strength small (0.03-0.08): bigger moves tear at edges.
import argparse, math, os, subprocess, sys, tempfile
os.environ.setdefault("HF_HOME", r"D:\video-studio-tools\hf")
os.environ.setdefault("HF_HUB_DISABLE_TELEMETRY", "1")
os.environ.setdefault("HF_HUB_OFFLINE", "1")  # models are already downloaded at the reviewed revisions
import numpy as np, torch, torch.nn.functional as F
from PIL import Image
from transformers import AutoImageProcessor, DepthAnythingForDepthEstimation

MODELS = {
    "small": ("depth-anything/Depth-Anything-V2-Small-hf", "5426e4f0f36572d16453bbda7a8389317b1bef99"),
    "large": ("depth-anything/Depth-Anything-V2-Large-hf", "7581137eff8d4e94f6e796d3baea0e9fa79b22d2"),
}

ap = argparse.ArgumentParser()
ap.add_argument("image"); ap.add_argument("out")
ap.add_argument("--model", default="small", choices=MODELS)
ap.add_argument("--move", default="orbit", choices=["orbit", "push", "pan"])
ap.add_argument("--seconds", type=float, default=4); ap.add_argument("--fps", type=int, default=30)
ap.add_argument("--strength", type=float, default=0.06)
ap.add_argument("--width", type=int, default=1080); ap.add_argument("--height", type=int, default=1920)
ap.add_argument("--depth-png", default=None)
a = ap.parse_args()
dev = "cuda" if torch.cuda.is_available() else "cpu"

# cover-fit the photo to the output frame (with a margin so the move never shows an edge)
src = Image.open(a.image).convert("RGB")
m = 1 + a.strength * 2.5
W, H = a.width, a.height
s = max(W * m / src.width, H * m / src.height)
big = src.resize((round(src.width * s), round(src.height * s)), Image.LANCZOS)
l, t = (big.width - round(W * m)) // 2, (big.height - round(H * m)) // 2
img = big.crop((l, t, l + round(W * m), t + round(H * m)))

# depth (bigger = nearer), normalized 0..1, lightly blurred so edges stretch instead of tearing
repo, rev = MODELS[a.model]
proc = AutoImageProcessor.from_pretrained(repo, revision=rev)
net = DepthAnythingForDepthEstimation.from_pretrained(repo, revision=rev).to(dev).eval()
with torch.no_grad():
    pred = net(**proc(images=img, return_tensors="pt").to(dev)).predicted_depth
d = F.interpolate(pred[:, None], size=(img.height, img.width), mode="bicubic", align_corners=False)[0, 0]
d = (d - d.min()) / (d.max() - d.min() + 1e-6)
k = 15
d = F.avg_pool2d(d[None, None], k, stride=1, padding=k // 2)[0, 0]
if a.depth_png:
    Image.fromarray((d.cpu().numpy() * 255).astype(np.uint8)).save(a.depth_png)

im = torch.from_numpy(np.asarray(img)).float().div(255).permute(2, 0, 1)[None].to(dev)
ys, xs = torch.meshgrid(torch.linspace(-1, 1, H, device=dev), torch.linspace(-1, 1, W, device=dev), indexing="ij")
# sample the output window out of the larger image
sx, sy = 1 / m, 1 / m
dd = F.interpolate(d[None, None], size=(H, W), mode="bilinear", align_corners=False)[0, 0]

n = round(a.seconds * a.fps)
tmp = tempfile.mkdtemp(prefix="parallax-", dir=os.environ.get("TEMP"))
for i in range(n):
    p = i / max(1, n - 1)
    e = 0.5 - 0.5 * math.cos(math.pi * p)  # ease in-out
    if a.move == "orbit":
        cx, cy, z = a.strength * math.sin(2 * math.pi * p) , a.strength * 0.35 * math.sin(4 * math.pi * p), 0.0
    elif a.move == "push":
        cx, cy, z = 0.0, 0.0, a.strength * 0.9 * e
    else:  # pan, right to left (RTL reading)
        cx, cy, z = a.strength * (1 - 2 * e), 0.0, 0.0
    # nearer pixels move more than far ones; push zooms near pixels more
    scale = 1 - z * (0.4 + dd)
    gx = (xs * scale) * sx - cx * (dd - 0.5) * 2 * sx
    gy = (ys * scale) * sy - cy * (dd - 0.5) * 2 * sy
    grid = torch.stack([gx, gy], -1)[None]
    fr = F.grid_sample(im, grid, mode="bicubic", padding_mode="border", align_corners=False)
    Image.fromarray((fr[0].clamp(0, 1).permute(1, 2, 0).cpu().numpy() * 255).astype(np.uint8)).save(f"{tmp}/{i:04d}.png")

subprocess.run(["ffmpeg", "-v", "error", "-y", "-framerate", str(a.fps), "-i", f"{tmp}/%04d.png",
                "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "18", "-movflags", "+faststart", a.out], check=True)
for f in os.listdir(tmp): os.remove(os.path.join(tmp, f))
os.rmdir(tmp)
print(f"done: {a.out}  model={a.model} move={a.move} {W}x{H} {n} frames on {dev}")
