#!/usr/bin/env bash
# Video studio kit: installs every reviewed skill at the exact commit that was security-reviewed.
# Usage:  bash install.sh                 -> skills into ~/.claude/skills (every project on this computer)
#         bash install.sh --project       -> skills into ./.claude/skills (this project only)
#         bash install.sh --with-local-voice  -> also Piper (free Arabic voice) + faster-whisper (word timing)
# Works on macOS, Linux, WSL and Git Bash. Needs: git, Node.js 22+, Python 3.11+, ffmpeg. uv is optional (for Moodreel).
set -euo pipefail
# Git Bash on Windows rewrites args like /skills/x/ into C:/Program Files/Git/skills/x/; the sparse paths need them as-is
export MSYS_NO_PATHCONV=1

KIT="$(cd "$(dirname "$0")" && pwd)"
DEST="$HOME/.claude/skills"
CACHE="${VIDEO_STUDIO_CACHE:-$HOME/.cache/video-studio}"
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
# put <src dir> <dest name>
put() { rm -rf "$DEST/$2"; cp -R "$1" "$DEST/$2"; rm -rf "$DEST/$2/.git"; ok "$2"; }

echo "== Skills -> $DEST"
d=$(fetch anthropics/skills e4bb5d960d87126ff3b3a8af1a104b7db67560ba /skills/theme-factory/ /skills/web-artifacts-builder/)
put "$d/skills/theme-factory" theme-factory; put "$d/skills/web-artifacts-builder" web-artifacts-builder

d=$(fetch mattpocock/skills bbadaa631c37af594e5a05c9cefacd9956136b18 /skills/productivity/grill-me/ /skills/productivity/grilling/)
put "$d/skills/productivity/grill-me" grill-me; put "$d/skills/productivity/grilling" grilling

d=$(fetch heygen-com/hyperframes 4ea027eb2887d032589ad89a00cef06b0597167a /skills/hyperframes/ /skills/hyperframes-cli/ /skills/reverse-any-video/)
for s in hyperframes hyperframes-cli reverse-any-video; do put "$d/skills/$s" "$s"; done

d=$(fetch remotion-dev/skills a3f4098a2afd0e13f6a6f8c8760e275f75457ea9 /skills/)
for s in "$d"/skills/*/; do put "$s" "$(basename "$s")"; done

d=$(fetch greensock/gsap-skills aed9cfd3277740755f6bfc1155c7aa645403b760 /skills/)
for s in "$d"/skills/gsap-*/; do put "$s" "$(basename "$s")"; done

d=$(fetch Leonxlnx/earshot 7a7f7c5c70d4a763a1eca4b3666af7c77e313f97)
for s in "$d"/skills/*/; do put "$s" "earshot-$(basename "$s")"; done
EARSHOT_SRC="$d"

d=$(fetch lemomo-ai/lemo-opuscar 439b98af08b04400f8fd8a8dd19cd773c0c96532 /plugin/skills/lemo-opuscar/)
put "$d/plugin/skills/lemo-opuscar" lemo-opuscar

d=$(fetch Leonxlnx/taste-skill 952435f63acece7d2fcb4b4d3c1786c1c43603e0 /skills/taste-skill/)
put "$d/skills/taste-skill" taste-skill
d=$(fetch Nutlope/hallmark 04977e15f3dfd6ee4b74c887dac3eb52665d6c92 /skills/hallmark/)
put "$d/skills/hallmark" hallmark
d=$(fetch alexgreensh/anidoodle 4ae27d2c281fcfd01bce87ab13dc5ad4df81a795 /skills/anidoodle/)
put "$d/skills/anidoodle" anidoodle
d=$(fetch xikhar/papercraft 30e9aaff8aa244e2237f3ea8921952dcd2e8cda8 /skills/papercraft/)
put "$d/skills/papercraft" papercraft
d=$(fetch heydamir/unslop 620163eedb3529d9cd23a3994ed8d287d06f760d /skills/unslop/)
put "$d/skills/unslop" unslop
d=$(fetch JDhruv14/line-art-animation f9be468823ce9efa763be038dca1a90077d2404e /skills/line-art-animation/)
put "$d/skills/line-art-animation" line-art-animation
d=$(fetch finktheartist/sakuga-vfx c3dabb173928a3ad2372183103caf2e6f50953d0 /skills/sakuga-vfx/)
put "$d/skills/sakuga-vfx" sakuga-vfx
d=$(fetch LottieFiles/motion-design-skill d77a9fc8cb371cab1ba5420df5bfd232cd14c9bb /skills/motion-design/)
put "$d/skills/motion-design" motion-design
d=$(fetch browser-use/video-use 43cfc566833548093455c9d4a46bd69913b7e552)
put "$d" video-use

d=$(fetch gnipbao/moodreel b2193a560e6abd9ec91cbc318d9213c60aafb133)
put "$d/skills/moodreel" moodreel
MOODREEL_SRC="$d"

put "$KIT/.claude/skills/video-director" video-director

echo "== Tools"
if [ -n "$PY" ] && "$PY" -m pip install -q "$EARSHOT_SRC[mcp]"; then ok "earshot ($("$PY" -m earshot --version 2>/dev/null || echo installed); also: $PY -m earshot)"; else warn "earshot: pip install failed"; fi

MOODREEL_HOME="${MOODREEL_HOME:-$HOME/moodreel}"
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

echo "== Done: $(ls "$DEST" | wc -l | tr -d ' ') skills in $DEST"
echo "   Start a new Claude Code session, then ask for a video (or type /video-director)."
echo "   Telemetry: export DO_NOT_TRACK=1 HYPERFRAMES_NO_TELEMETRY=1 to keep HyperFrames quiet."
