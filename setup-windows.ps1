# Video studio: one-time local setup on Windows 10/11.
# Open PowerShell (normal, not admin) and paste this whole file, or run:
#   powershell -ExecutionPolicy Bypass -File setup-windows.ps1
# Safe to run again: it skips what is installed and updates the rest.

# wrapped in a script block so it also works when pasted into the PowerShell window
& {
$Repo = 'https://github.com/MubashirGh/video-studio.git'
$Dir  = Join-Path $env:USERPROFILE 'video-studio'
function Step($m) { Write-Host "`n== $m" -ForegroundColor Cyan }
function RefreshPath { $env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User') }

Step '1/4 Tools (Git, Node.js, Python, ffmpeg, uv) via winget'
if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
  Write-Host 'winget is missing: install "App Installer" from the Microsoft Store, then run this again.' -ForegroundColor Red; return
}
foreach ($p in 'Git.Git','OpenJS.NodeJS.LTS','Python.Python.3.12','Gyan.FFmpeg','astral-sh.uv') {
  winget install --id $p -e --silent --accept-package-agreements --accept-source-agreements | Out-Null
  Write-Host "  $p"
}
RefreshPath

Step '2/4 The video-studio repo'
# private repo: a GitHub sign-in window may open once
if (Test-Path (Join-Path $Dir '.git')) { git -C $Dir pull --ff-only } else { git clone $Repo $Dir }
if (-not (Test-Path (Join-Path $Dir 'install.sh'))) { Write-Host "Clone failed: $Dir has no install.sh" -ForegroundColor Red; return }

Step '3/4 Skills and video tools (a few minutes the first time)'
# heavy caches and Moodreel go to the tools folder (D:\video-studio-tools when there is a D: drive), not C:
$Tools = if ($env:VIDEO_STUDIO_TOOLS) { $env:VIDEO_STUDIO_TOOLS } elseif (Test-Path 'D:\') { 'D:\video-studio-tools' } else { Join-Path $env:USERPROFILE 'video-studio-tools' }
foreach ($kv in @{ VIDEO_STUDIO_TOOLS=$Tools; VIDEO_STUDIO_CACHE="$Tools\cache"; MOODREEL_HOME="$Tools\apps\moodreel"; UV_CACHE_DIR="$Tools\uv-cache"; PIP_CACHE_DIR="$Tools\pip-cache"; npm_config_cache="$Tools\npm-cache"; HF_HOME="$Tools\hf"; EARSHOT_HOME="$Tools\earshot"; PYTHONUTF8='1' }.GetEnumerator()) {
  [Environment]::SetEnvironmentVariable($kv.Key, $kv.Value, 'User'); Set-Item "env:$($kv.Key)" $kv.Value
}
New-Item -ItemType Directory -Force "$Tools\apps" | Out-Null
# winget may install Git per-user (AppData) instead of Program Files: find bash next to git.exe
$gitRoot = Split-Path (Split-Path (Get-Command git).Source)
$bash = Join-Path $gitRoot 'bin\bash.exe'
& $bash -lc "cd '$($Dir -replace '\\','/')' && bash install.sh"

Step '4/4 Settings'
# earshot is a Python command: make sure Python's Scripts folder is on the user PATH
$py = Get-Command py -ErrorAction SilentlyContinue
if (-not $py) { $py = Get-Command python -ErrorAction SilentlyContinue }
if ($py) {
  $scripts = & $py.Source -c "import sysconfig; print(sysconfig.get_path('scripts'))"
  $userPath = [Environment]::GetEnvironmentVariable('Path','User')
  if ($scripts -and ($userPath -notlike "*$scripts*")) { [Environment]::SetEnvironmentVariable('Path', "$userPath;$scripts", 'User') }
}
# keep HyperFrames from sending usage data
[Environment]::SetEnvironmentVariable('DO_NOT_TRACK','1','User')
[Environment]::SetEnvironmentVariable('HYPERFRAMES_NO_TELEMETRY','1','User')
# npm 11 blocks puppeteer's Chrome download; Moodreel renders with the Edge every Windows PC has
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
if (Test-Path $edge) { [Environment]::SetEnvironmentVariable('MOODREEL_CHROME', $edge, 'User') }

Write-Host "`nDone. Open the Claude app > Code > Local, pick the folder $Dir, and ask for a video." -ForegroundColor Green
Write-Host "Heavy engines (GPU: ComfyUI + LTX/Wan, VoiceStudio, Blender, Manim, depth parallax), tens of GB in $Tools :" -ForegroundColor Cyan
Write-Host "  powershell -ExecutionPolicy Bypass -File `"$Dir\setup-engines.ps1`""
}
