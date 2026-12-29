#!/usr/bin/env bash
# Pass exact immutable baseline & integrated candidate. No APK or native slot.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
B="$(realpath "$1")"
C="$(realpath "$2")"
SUITE_NAME="${3:-local}"
WIDE_FLAG="${4:-no}"
STAMP="${5:-$(date -u +%Y%m%dT%H%M%SZ)}"
OUT_ROOT="$HERE/runs/${STAMP}_${SUITE_NAME}_${WIDE_FLAG}"
mkdir -p "$OUT_ROOT"
rc=0
for mode in baseline off on; do
  P="$C"
  [[ "$mode" == baseline ]] && P="$B"
  mkdir -p "$OUT_ROOT/$mode/frames" "$OUT_ROOT/$mode/data" "$OUT_ROOT/$mode/config" "$OUT_ROOT/$mode/cache"
  args=()
  [[ "$mode" == off ]] && args+=(-- --art-v23-off)
  # Existing fixture uses actual SceneTree and draws real World; headless renderer
  # captures only the game's existing software framebuffer. No real-device claims.
  XDG_DATA_HOME="$OUT_ROOT/$mode/data" XDG_CONFIG_HOME="$OUT_ROOT/$mode/config" XDG_CACHE_HOME="$OUT_ROOT/$mode/cache" \
    CANARDI_TEST=yes OUT="$OUT_ROOT/$mode/frames" MODE="$mode" SUITE="$SUITE_NAME" WIDE="$WIDE_FLAG" \
    godot --headless --path "$P" --script "$HERE/light_hud_probe.gd" "${args[@]}" >"$OUT_ROOT/$mode/log.txt" 2>&1 || rc=1
  if grep -E 'SCRIPT ERROR|Parse Error|ERROR:' "$OUT_ROOT/$mode/log.txt"; then rc=1; fi
  tail -n 4 "$OUT_ROOT/$mode/log.txt"
done
python3 "$HERE/compare_light_hud.py" "$OUT_ROOT/baseline/frames" "$OUT_ROOT/off/frames" "$OUT_ROOT/on/frames" --suite "$SUITE_NAME" | tee "$OUT_ROOT/compare.txt" || rc=1
echo "PROOF_DIR $OUT_ROOT / result $rc"
exit "$rc"
