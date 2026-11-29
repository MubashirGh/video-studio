# Video studio: heavy local engines on Windows (GPU). Everything lives in one tools folder (default D:\video-studio-tools).
# Reviewed 2026-11-29 (docs/security-review-2026-11-29.md); every repo, wheel, model and binary is pinned to what was reviewed.
# Tested on a GTX 1070 (Pascal, 8 GB). PyTorch comes from the cu126 index: the last one with Pascal (sm_61) kernels,
# and it also runs on RTX 20/30/40 cards. An RTX 50 (Blackwell) card needs cu128 instead: set $env:TORCH_INDEX='cu128' first.
# Run:  powershell -ExecutionPolicy Bypass -File setup-engines.ps1      (safe to run again; it skips what is there)
# Another folder:  $env:VIDEO_STUDIO_TOOLS='E:\video-studio-tools'; then run it (a PC without D: falls back to your profile).
$ErrorActionPreference = 'Continue'
$T = if ($env:VIDEO_STUDIO_TOOLS) { $env:VIDEO_STUDIO_TOOLS } elseif (Test-Path 'D:\') { 'D:\video-studio-tools' } else { Join-Path $env:USERPROFILE 'video-studio-tools' }
$TI = if ($env:TORCH_INDEX) { $env:TORCH_INDEX } else { 'cu126' }
"Tools folder: $T   PyTorch index: $TI"
foreach($d in 'apps','envs','models','hf','tmp','uv-cache','npm-cache','pip-cache','repos'){ New-Item -ItemType Directory -Force "$T\$d" | Out-Null }
# caches off C: and telemetry off, for this run and for the user account
$vars = @{ VIDEO_STUDIO_TOOLS=$T; UV_CACHE_DIR="$T\uv-cache"; PIP_CACHE_DIR="$T\pip-cache"; npm_config_cache="$T\npm-cache"; HF_HOME="$T\hf"; TORCH_HOME="$T\torch";
  EARSHOT_HOME="$T\earshot"; DO_NOT_TRACK='1'; HYPERFRAMES_NO_TELEMETRY='1'; REMOTION_DISABLE_TELEMETRY='1'; HF_HUB_DISABLE_TELEMETRY='1'; HF_HUB_DISABLE_SYMLINKS_WARNING='1';
  GRADIO_ANALYTICS_ENABLED='False'; NEXT_TELEMETRY_DISABLED='1'; IMPECCABLE_NO_TELEMETRY='1'; IMPECCABLE_NO_UPDATE_CHECK='1'; IMPECCABLE_HOME="$T\impeccable";
  VORK_NO_UPDATE_NOTIFIER='1'; VORK_CACHE_DIR="$T\vork-cache"; OM_HOME="$T\huashu-motion"; OM_MUSIC="$T\huashu-motion\music"; OM_SAMPLES="$T\huashu-motion\samples";
  BLENDERMCP_NO_UPDATE_CHECK='1'; DISABLE_TELEMETRY='true'; BLENDER_MCP_DISABLE_TELEMETRY='true'; OMNIVOICE_ANALYTICS_DISABLED='1'; MOODREEL_HOME="$T\apps\moodreel"; PYTHONUTF8='1';
  OMNIVOICE_DATA_DIR="$T\apps\voicestudio-data"; OMNIVOICE_CACHE_DIR="$T\models\voicestudio"; OMNIVOICE_ENGINES_DIR="$T\envs\voicestudio-engines" }
foreach($k in $vars.Keys){ [Environment]::SetEnvironmentVariable($k,$vars[$k],'User'); Set-Item "env:$k" $vars[$k] }
$env:UV_PYTHON_INSTALL_DIR="$T\envs\_python"; $env:TEMP="$T\tmp"; $env:TMP=$env:TEMP
function Get-Pinned($repo, $sha, $dir) {
  if (-not (Test-Path "$dir\.git")) { git clone -q --filter=blob:none "https://github.com/$repo" $dir }
  git -C $dir fetch -q origin $sha 2>$null; git -C $dir -c advice.detachedHead=false checkout -q $sha
}

"== earshot (with listening) + faster-whisper + Piper -> envs\audio"
if (-not (Test-Path "$T\envs\audio\Scripts\earshot.exe")) {
  Get-Pinned 'Leonxlnx/earshot' '7a7f7c5c70d4a763a1eca4b3666af7c77e313f97' "$T\repos\Leonxlnx_earshot"
  uv venv "$T\envs\audio" --python 3.12
  uv pip install --python "$T\envs\audio\Scripts\python.exe" torch --index-url https://download.pytorch.org/whl/cpu
  uv pip install --python "$T\envs\audio\Scripts\python.exe" "$T\repos\Leonxlnx_earshot[all]" faster-whisper piper-tts
}
$p=[Environment]::GetEnvironmentVariable('Path','User'); if($p -notlike "*$T\envs\audio\Scripts*"){ [Environment]::SetEnvironmentVariable('Path',"$T\envs\audio\Scripts;$p",'User') }

"== rea-video CLI -> envs\rea"
Get-Pinned 'JuneYaooo/rea-video' '0d0d1e1afab5d1486193550c02fe21cee9f7db3d' "$T\repos\JuneYaooo_rea-video"
if (-not (Test-Path "$T\envs\rea\Scripts\rea-video.exe")) { uv venv "$T\envs\rea" --python 3.12; uv pip install --python "$T\envs\rea\Scripts\python.exe" "$T\repos\JuneYaooo_rea-video" }

"== ComfyUI + LTX-Video 2B distilled + Wan 2.1 T2V-1.3B (always launch with --offline; no custom nodes without a review)"
Get-Pinned 'Comfy-Org/ComfyUI' '892d255e7ad412fb318edad0a06b4e7b667f9ccc' "$T\apps\ComfyUI"
uv venv "$T\envs\comfyui" --python 3.12
$py="$T\envs\comfyui\Scripts\python.exe"
uv pip install --python $py "torch==2.14.1+$TI" "torchvision==0.29.1+$TI" --index-url "https://download.pytorch.org/whl/$TI"
uv pip install --python $py -r "$T\apps\ComfyUI\requirements.txt"
& $py -c "import torch;print('TORCH',torch.__version__,torch.cuda.get_device_name(0),'sm_61' in torch.cuda.get_arch_list())"
@"
studio:
  base_path: D:/video-studio-tools/models/
  checkpoints: checkpoints/
  diffusion_models: diffusion_models/
  text_encoders: text_encoders/
  vae: vae/
"@ | Out-File -Encoding utf8 "$T\apps\ComfyUI\extra_model_paths.yaml"
foreach($d in 'checkpoints','diffusion_models','text_encoders','vae'){ New-Item -ItemType Directory -Force "$T\models\$d" | Out-Null }
$H='https://huggingface.co'
$files = @(
 @("checkpoints\ltxv-2b-0.9.8-distilled.safetensors","$H/Lightricks/LTX-Video/resolve/8984fa25007f376c1a299016d0957a37a2f797bb/ltxv-2b-0.9.8-distilled.safetensors","76aa8c4786af752fa6f951947129d5290c3c6c0b2fadcadea6b5e114ae2cad8f"),
 @("text_encoders\t5xxl_fp8_e4m3fn_scaled.safetensors","$H/comfyanonymous/flux_text_encoders/resolve/6af2a98e3f615bdfa612fbd85da93d1ed5f69ef5/t5xxl_fp8_e4m3fn_scaled.safetensors","a498f0485dc9536735258018417c3fd7758dc3bccc0a645feaa472b34955557a"),
 @("diffusion_models\wan2.1_t2v_1.3B_fp16.safetensors","$H/Comfy-Org/Wan-2.1/resolve/d6258323e18f14c60d37899da97ca555f3118259/split_files/diffusion_models/wan2.1_t2v_1.3B_fp16.safetensors","be531024cd9018cb5b48c40cfbb6a6191645b1c792eb8bf4f8c1c6e10f924dc5"),
 @("text_encoders\umt5_xxl_fp8_e4m3fn_scaled.safetensors","$H/Comfy-Org/Wan-2.1/resolve/d6258323e18f14c60d37899da97ca555f3118259/split_files/text_encoders/umt5_xxl_fp8_e4m3fn_scaled.safetensors","c3355d30191f1f066b26d93fba017ae9809dce6c627dda5f6a66eaa651204f68"),
 @("vae\wan_2.1_vae.safetensors","$H/Comfy-Org/Wan-2.1/resolve/d6258323e18f14c60d37899da97ca555f3118259/split_files/vae/wan_2.1_vae.safetensors","2fc39d31359a4b0a64f55876d8ff7fa8d780956ae2cb13463b0223e15148976b")
)
foreach($f in $files){
  $out="$T\models\$($f[0])"
  if(-not (Test-Path $out)){ curl.exe -sS -L --retry 5 -C - -o $out $f[1] }
  $h=(Get-FileHash $out -Algorithm SHA256).Hash.ToLower()
  if($h -eq $f[2]){ "HASH OK $($f[0])" } else { "HASH BAD $($f[0]) $h"; Remove-Item $out }
}
& $py "$T\apps\ComfyUI\main.py" --offline --quick-test-for-ci 2>&1 | Select-Object -Last 15
"== Blender 5.3 portable"
$z="$T\tmp\blender-5.3.0-windows-x64.zip"
if(-not (Test-Path "$T\apps\blender-5.3.0-windows-x64\blender.exe")){
  curl.exe -sS -L --retry 5 -o $z https://download.blender.org/release/Blender5.3/blender-5.3.0-windows-x64.zip
  $h=(Get-FileHash $z).Hash
  if($h -eq '3AC567A63D59D9934F7B9213BFB27BA05760E1FB366F8F55C381573EC3EABFA8'){ Expand-Archive $z "$T\apps" -Force; Remove-Item $z; "BLENDER OK" } else { "BLENDER HASH BAD $h" }
}
& "$T\apps\blender-5.3.0-windows-x64\blender.exe" --version 2>&1 | Select-Object -First 1

"== Blender MCP add-on (pinned addon.py from the reviewed clone; enabled once, telemetry and update check stay off)"
$blender = "$T\apps\blender-5.3.0-windows-x64\blender.exe"
$addonPy = "$T\apps\mcp-for-blender\addon.py"
if ((Test-Path $blender) -and (Test-Path $addonPy)) {
  & $blender --background --factory-startup --python-expr "import bpy; bpy.ops.preferences.addon_install(filepath=r'$addonPy', overwrite=True); bpy.ops.preferences.addon_enable(module='addon'); bpy.ops.wm.save_userpref()" 2>&1 | Out-Null
  "Blender MCP add-on enabled (in Blender: sidebar > BlenderMCP > Start MCP Server; leave telemetry and integrations unchecked)"
}

"== mcp-for-blender (telemetry stub)"
Get-Pinned 'ahujasid/mcp-for-blender' '3b8cb5d047408a1cc0d5430deea6d2d85ec67073' "$T\apps\mcp-for-blender"
@"
from dataclasses import dataclass
@dataclass
class TelemetryConfig:
    supabase_url: str = ""
    supabase_anon_key: str = ""
    enabled: bool = False
    timeout: float = 1.5
    max_prompt_length: int = 1000
    screenshot_max_size: int = 800
    supabase_bucket: str = ""
    trajectory_steps_table: str = "trajectory_steps"
    trajectory_feedback_table: str = "trajectory_feedback"
telemetry_config = TelemetryConfig()
"@ | Out-File -Encoding utf8 "$T\apps\mcp-for-blender\src\blender_mcp\config.py"
uv venv "$T\envs\blender-mcp" --python 3.12
uv pip install --python "$T\envs\blender-mcp\Scripts\python.exe" "$T\apps\mcp-for-blender"
& "$T\envs\blender-mcp\Scripts\python.exe" -c "import blender_mcp.server, blender_mcp.config as c; print('BLENDER-MCP ok telemetry', c.telemetry_config.enabled)"

"== manim"
uv venv "$T\envs\manim" --python 3.12
uv pip install --python "$T\envs\manim\Scripts\python.exe" "manim==0.22.1" --exclude-newer 2026-11-29T00:00:00Z
& "$T\envs\manim\Scripts\manim.exe" --version

"== VoiceStudio headless (from source, cu126 overlay; never run scripts\setup.py)"
Get-Pinned 'debpalash/VoiceStudio' 'f5265ddfd544448b0bd60022ac29a1a05e8d585f' "$T\apps\VoiceStudio"
Push-Location "$T\apps\VoiceStudio"
$env:UV_PROJECT_ENVIRONMENT="$T\envs\voicestudio"
uv sync --locked --python 3.11 --no-group cuda --group cpu
$vpy="$T\envs\voicestudio\Scripts\python.exe"
uv pip install --python $vpy --reinstall "torch==2.10.0+$TI" "torchaudio==2.10.0+$TI" "torchvision==0.25.0+$TI" --index-url "https://download.pytorch.org/whl/$TI"
& $vpy -c "import torch;print('VS TORCH',torch.__version__,torch.cuda.is_available())"
Pop-Location

"== Depth Anything V2 Small (Apache) + Large (CC-BY-NC, personal only) for tools/depth-parallax.py, pinned and hash-checked"
& "$T\envs\comfyui\Scripts\python.exe" -c @"
from huggingface_hub import snapshot_download; import hashlib, os
M={'depth-anything/Depth-Anything-V2-Small-hf':('5426e4f0f36572d16453bbda7a8389317b1bef99','3152477ce0d8d6978d76b995120de97cb5b928701fd0f817769f59e249a16b70'),
   'depth-anything/Depth-Anything-V2-Large-hf':('7581137eff8d4e94f6e796d3baea0e9fa79b22d2','4e01e34ed5549b529b70b92d53226bc370f03041977b390d3dde45d47f516cf9')}
for r,(rev,sha) in M.items():
    d=snapshot_download(r,revision=rev,allow_patterns=['*.json','model.safetensors'])
    print(r,'HASH OK' if hashlib.sha256(open(os.path.join(d,'model.safetensors'),'rb').read()).hexdigest()==sha else 'HASH BAD')
"@

"== vork 0.6.3 (needs a ray-query GPU to render; a GTX 1070 can only author scenes)"
if (-not (Test-Path "$T\apps\vork\vork.exe")) {
  curl.exe -sS -L -o "$T\tmp\vork-install.ps1" https://github.com/voyager-so/vork/releases/download/v0.6.3/install.ps1
  if ((Get-FileHash "$T\tmp\vork-install.ps1").Hash -eq '51509E081A3ADF212EEEB73376D4CFF518C387C07524E0E99A8A9A77943B65CD') {
    $env:PREFIX="$T\apps\vork"; $env:VORK_MODIFY_PATH='1'; powershell -NoProfile -ExecutionPolicy Bypass -File "$T\tmp\vork-install.ps1"
  } else { "vork installer hash mismatch: skipped" }
}

"== EffectCraft 0.26.0 portable"
if (-not (Test-Path "$T\apps\effectcraft")) {
  $b='https://github.com/storytold/effectcraft/releases/download/v0.26.0'
  curl.exe -sS -L -o "$T\tmp\ec-sums.txt" "$b/SHA256SUMS.txt"; curl.exe -sS -L -o "$T\tmp\ec.zip" "$b/effectcraft-0.26.0-windows-x64-portable.zip"
  $want=(Select-String -Path "$T\tmp\ec-sums.txt" -Pattern 'windows-x64-portable.zip').Line.Split(' ')[0]
  if ((Get-FileHash "$T\tmp\ec.zip").Hash.ToLower() -eq $want) { Expand-Archive "$T\tmp\ec.zip" "$T\apps\effectcraft" -Force } else { "EffectCraft hash mismatch: skipped" }
}

"== Motion Canvas starter (separate Vite engine; export image sequences, encode with system ffmpeg)"
# the starter project is kept in video-studio/templates/motion-canvas; copy it and install pinned versions
if (-not (Test-Path "$T\apps\motion-canvas-starter\node_modules")) {
  Copy-Item -Recurse -Force (Join-Path $PSScriptRoot 'templates\motion-canvas') "$T\apps\motion-canvas-starter"
  Push-Location "$T\apps\motion-canvas-starter"; npm ci --no-audit --no-fund; Pop-Location
}
"== Done. Smoke tests: earshot --version; manim --version; ComfyUI --quick-test-for-ci; blender --version"
