#!/usr/bin/env bash
# Video studio kit: installs every reviewed skill at the exact commit that was security-reviewed.
# Usage:  bash install.sh                 -> skills into ~/.claude/skills (every project on this computer)
#         bash install.sh --project       -> skills into ./.claude/skills (this project only)
#         bash install.sh --with-local-voice  -> also Piper (free Arabic voice) + faster-whisper (word timing)
# Works on macOS, Linux, WSL and Git Bash. Needs: git, Node.js 22+, Python 3.11+, ffmpeg. uv is optional (for Moodreel).
set -euo pipefail

KIT="$(cd "$(dirname "$0")" && pwd)"
DEST="$HOME/.claude/skills"
# Windows (Git Bash): Windows paths like D:\x from setup-windows.ps1 become /d/x; Python tools go to D: venvs (setup-windows.ps1)
WIN=0; command -v cmd.exe >/dev/null 2>&1 && WIN=1
upath() { if [ "$WIN" = 1 ] && command -v cygpath >/dev/null 2>&1; then cygpath -u "$1"; else printf '%s' "$1"; fi; }
CACHE="$(upath "${VIDEO_STUDIO_CACHE:-$HOME/.cache/video-studio}")"
LOCAL_VOICE=0
for a in "$@"; do
  case "$a" in
    --project) DEST="$PWD/.claude/skills" ;;
    --with-local-voice) LOCAL_VOICE=1 ;;
    *) echo "unknown option: $a"; exit 1 ;;
  esac
done
mkdir -p "$DEST" "$CACHE"

ok()   { printf '  \033[32m✓\033[0m %s\n' "$*"; }
warn() { printf '  \033[33m!\033[0m %s\n' "$*"; }

echo "== Checking tools"
for t in git node ffmpeg; do command -v "$t" >/dev/null && ok "$t" || warn "$t missing: install it first"; done
# Windows has python/py instead of python3, and a Store stub named python3 that does nothing: test each one
PY=""
for c in python3 python py; do
  if command -v "$c" >/dev/null && "$c" -c 'import sys; sys.exit(sys.version_info < (3, 11))' 2>/dev/null; then PY="$c"; break; fi
done
[ -n "$PY" ] && ok "python ($PY)" || warn "Python 3.11+ missing: install it first"
command -v node >/dev/null && [ "$(node -p 'process.versions.node.split(".")[0]')" -ge 22 ] || warn "Node.js 22+ is needed for HyperFrames"

# fetch <owner/repo> <commit> [sparse paths...]: shallow, pinned, only the folders we need
# sparse paths have no leading slash: Git Bash would rewrite /x into C:/Program Files/Git/x (a slash in the middle still anchors them to the root)
fetch() {
  local repo="$1" sha="$2"; shift 2
  local dir="$CACHE/${repo//\//_}"
  if [ ! -d "$dir/.git" ]; then
    git clone -q --filter=blob:none --no-checkout https://github.com/"$repo" "$dir"
  fi
  git -C "$dir" fetch -q origin "$sha" 2>/dev/null || true
  if [ $# -gt 0 ]; then git -C "$dir" sparse-checkout set --no-cone "$@" >/dev/null; else git -C "$dir" sparse-checkout disable >/dev/null 2>&1 || true; fi
  git -C "$dir" -c advice.detachedHead=false checkout -q "$sha"
  echo "$dir"
}
# put <src dir> <dest name>; a junction/symlink (e.g. pointing at D:\video-studio-tools\repos) is left alone, never deleted through
put() { if [ -L "$DEST/$2" ]; then ok "$2 (linked, kept)"; return; fi; rm -rf "$DEST/$2"; cp -R "$1" "$DEST/$2"; rm -rf "$DEST/$2/.git"; ok "$2"; }
# link <src dir> <dest name>: skills that need their whole repo next to them (scripts, kits) stay in the cache and get a link
link() {
  if [ -e "$DEST/$2" ] || [ -L "$DEST/$2" ]; then ok "$2 (present)"; return; fi
  if command -v cmd.exe >/dev/null 2>&1; then cmd.exe //c mklink //J "$(cygpath -w "$DEST/$2")" "$(cygpath -w "$1")" >/dev/null; else ln -s "$1" "$DEST/$2"; fi
  ok "$2 -> $1"
}

echo "== Skills -> $DEST"
d=$(fetch anthropics/skills e4bb5d960d87126ff3b3a8af1a104b7db67560ba skills/theme-factory/ skills/web-artifacts-builder/)
put "$d/skills/theme-factory" theme-factory; put "$d/skills/web-artifacts-builder" web-artifacts-builder

d=$(fetch mattpocock/skills bbadaa631c37af594e5a05c9cefacd9956136b18 skills/productivity/grill-me/ skills/productivity/grilling/)
put "$d/skills/productivity/grill-me" grill-me; put "$d/skills/productivity/grilling" grilling

d=$(fetch heygen-com/hyperframes 4ea027eb2887d032589ad89a00cef06b0597167a skills/hyperframes/ skills/hyperframes-cli/ skills/reverse-any-video/)
for s in hyperframes hyperframes-cli reverse-any-video; do put "$d/skills/$s" "$s"; done

d=$(fetch remotion-dev/skills a3f4098a2afd0e13f6a6f8c8760e275f75457ea9 skills/)
for s in "$d"/skills/*/; do put "$s" "$(basename "$s")"; done

d=$(fetch greensock/gsap-skills aed9cfd3277740755f6bfc1155c7aa645403b760 skills/)
for s in "$d"/skills/gsap-*/; do put "$s" "$(basename "$s")"; done

d=$(fetch Leonxlnx/earshot 7a7f7c5c70d4a763a1eca4b3666af7c77e313f97)
for s in "$d"/skills/*/; do put "$s" "earshot-$(basename "$s")"; done
EARSHOT_SRC="$d"

d=$(fetch lemomo-ai/lemo-opuscar 439b98af08b04400f8fd8a8dd19cd773c0c96532 plugin/skills/lemo-opuscar/)
put "$d/plugin/skills/lemo-opuscar" lemo-opuscar

d=$(fetch Leonxlnx/taste-skill 952435f63acece7d2fcb4b4d3c1786c1c43603e0 skills/taste-skill/)
put "$d/skills/taste-skill" taste-skill
d=$(fetch Nutlope/hallmark 04977e15f3dfd6ee4b74c887dac3eb52665d6c92 skills/hallmark/)
put "$d/skills/hallmark" hallmark
d=$(fetch alexgreensh/anidoodle 4ae27d2c281fcfd01bce87ab13dc5ad4df81a795 skills/anidoodle/)
put "$d/skills/anidoodle" anidoodle
d=$(fetch xikhar/papercraft 30e9aaff8aa244e2237f3ea8921952dcd2e8cda8 skills/papercraft/)
put "$d/skills/papercraft" papercraft
d=$(fetch heydamir/unslop 620163eedb3529d9cd23a3994ed8d287d06f760d skills/unslop/)
put "$d/skills/unslop" unslop
d=$(fetch JDhruv14/line-art-animation f9be468823ce9efa763be038dca1a90077d2404e skills/line-art-animation/)
put "$d/skills/line-art-animation" line-art-animation
d=$(fetch finktheartist/sakuga-vfx c3dabb173928a3ad2372183103caf2e6f50953d0 skills/sakuga-vfx/)
put "$d/skills/sakuga-vfx" sakuga-vfx
d=$(fetch LottieFiles/motion-design-skill d77a9fc8cb371cab1ba5420df5bfd232cd14c9bb skills/motion-design/)
put "$d/skills/motion-design" motion-design
d=$(fetch browser-use/video-use 43cfc566833548093455c9d4a46bd69913b7e552)
put "$d" video-use

d=$(fetch gnipbao/moodreel b2193a560e6abd9ec91cbc318d9213c60aafb133)
put "$d/skills/moodreel" moodreel
MOODREEL_SRC="$d"

# --- added 2026-11-29 after the security review (see docs/security-review-2026-11-29.md) ---
d=$(fetch JuneYaooo/rea-video 0d0d1e1afab5d1486193550c02fe21cee9f7db3d); link "$d/skills/rea-video" rea-video; REA_SRC="$d"
d=$(fetch patch-gg/pixelfx 5294518ce7c72e48b6100a744596e0acf57f2826); link "$d/skills/pixelfx" pixelfx
d=$(fetch wheresryan22/anatomy 1482e8469b0a9e0d8cc18ea2740a01423d29ae80); link "$d" anatomy
d=$(fetch kubai087/kubai-icons 987587493594827d16df1ac1e555e3b5c7919d16)
link "$d" kubai-icons; link "$d/styles/duotone" kubai-duotone; link "$d/styles/line" kubai-line
d=$(fetch petergyang/video-explainer be2f729161585be2482f6a5699e8cfb47da3daeb); link "$d/skills/video-explainer" video-explainer
d=$(fetch alchaincyf/huashu-motion f4f38bfe295a3f768753857be9236cc3277c7dad); link "$d/skills/huashu-motion" huashu-motion
d=$(fetch Leonxlnx/cinetic 95252313ff821e8c450455e13bdf013acb557369); link "$d/skills/cinetic" cinetic
d=$(fetch voyager-so/vork e4981c2d23bb4ed36992747f7a5ea807b3820ec3); link "$d/skills/vork" vork
d=$(fetch pbakaus/impeccable 89dd7ea1627fa5a68fc528212293fa9e46ee8972 .claude/skills/impeccable/); put "$d/.claude/skills/impeccable" impeccable
# reference only (no skill): prompt gallery, motion-style gallery, the DESIGN.md spec
fetch yihui-dev/awesome-opus5-5-videos 92aee2f586ac0715cb3cbcb6384834f98a33383d >/dev/null && ok "awesome-opus5-5-videos (reference) in $CACHE"
fetch Vincentwei1021/mg-styles-15 51703de5019bd945e8b1ffe1417f425615f9c144 >/dev/null && ok "mg-styles-15 (reference) in $CACHE"
fetch google-labs-code/design.md db977b3c1d1f309269f43d5d17ae828d54bd6ae3 >/dev/null && ok "design.md spec (reference; CLI: npx @google/design.md@0.4.0)"

put "$KIT/.claude/skills/video-director" video-director

echo "== Tools"
if [ "$WIN" = 1 ] && [ -n "${VIDEO_STUDIO_TOOLS:-}" ]; then ok "earshot: installed by setup-windows.ps1 into envs\\audio on D"
elif [ -n "$PY" ] && (cd "$EARSHOT_SRC" && "$PY" -m pip install -q ".[all]"); then ok "earshot ($("$PY" -m earshot --version 2>/dev/null || echo installed); also: $PY -m earshot)"; else warn "earshot: pip install failed"; fi

MOODREEL_HOME="$(upath "${MOODREEL_HOME:-$HOME/moodreel}")"
rm -rf "$MOODREEL_HOME"; cp -R "$MOODREEL_SRC" "$MOODREEL_HOME"; rm -rf "$MOODREEL_HOME/.git"
if command -v uv >/dev/null; then
  (cd "$MOODREEL_HOME" && uv sync --locked -q) && ok "moodreel python deps" || warn "moodreel: uv sync failed"
else
  warn "moodreel: install uv (https://docs.astral.sh/uv/) then run: cd $MOODREEL_HOME && uv sync --locked"
fi
# framevelo's lockfile points at registry.npmmirror.com; fetch the same versions from the default npm registry instead
# and its git dependency is locked to an ssh:// URL; use https so it works without SSH keys
(cd "$MOODREEL_HOME" && GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=url.https://github.com/.insteadOf GIT_CONFIG_VALUE_0=ssh://git@github.com/ \
  npm ci --no-audit --no-fund --replace-registry-host=registry.npmmirror.com >/dev/null) \
  && ok "moodreel node deps" || warn "moodreel: npm ci failed"

if [ "$LOCAL_VOICE" = 1 ]; then
  "$PY" -m pip install -q piper-tts faster-whisper && ok "piper-tts + faster-whisper" || warn "local voice: pip install failed"
  (cd "$CACHE" && "$PY" -m piper.download_voices ar_JO-kareem-medium >/dev/null) && ok "Arabic voice ar_JO-kareem-medium -> $CACHE" \
    || warn "Arabic voice download failed (needs huggingface.co)"
fi

if [ "$WIN" = 1 ] && [ -n "${VIDEO_STUDIO_TOOLS:-}" ]; then ok "rea-video: installed by setup-windows.ps1 into envs\\rea on D"
elif [ -n "$PY" ] && (cd "$REA_SRC" && "$PY" -m pip install -q .); then ok "rea-video CLI"; else warn "rea-video: pip install failed"; fi

echo "== Heavy engines (GPU, many GB): not run here. On Windows run setup-engines.ps1, which installs"
echo "   ComfyUI + LTX-Video + Wan 2.1, VoiceStudio, Blender + MCP, Manim, vork, EffectCraft and Motion Canvas into D:\\video-studio-tools"

echo "== Done: $(ls "$DEST" | wc -l | tr -d ' ') skills in $DEST"
echo "   Start a new Claude Code session, then ask for a video (or type /video-director)."
echo "   Telemetry: export DO_NOT_TRACK=1 HYPERFRAMES_NO_TELEMETRY=1 REMOTION_DISABLE_TELEMETRY=1 IMPECCABLE_NO_TELEMETRY=1 IMPECCABLE_NO_UPDATE_CHECK=1 VORK_NO_UPDATE_NOTIFIER=1"
