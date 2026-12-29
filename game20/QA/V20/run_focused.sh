#!/bin/bash
set -eu
root="$(pwd)"
for ratio in 16 20; do
 d="$root/proof/xdg_aspect$ratio"; mkdir -p "$d"/{config,data,cache}
 WIDE="$([ "$ratio" = 20 ] && echo yes || echo no)" FILM="$root/proof/aspect$ratio" XDG_CONFIG_HOME="$d/config" XDG_DATA_HOME="$d/data" XDG_CACHE_HOME="$d/cache" godot --headless --path "$root/game19" --script "$root/game19/QA/V20_Aspect/aspect_probe.gd" -- --grid-check > "$root/proof/aspect$ratio.log" 2>&1
done
d="$root/proof/xdg_collision"; mkdir -p "$d"/{config,data,cache}
EXPECT_FIX=yes FILM="$root/proof/collision" XDG_CONFIG_HOME="$d/config" XDG_DATA_HOME="$d/data" XDG_CACHE_HOME="$d/cache" godot --headless --path "$root/game19" --script "$root/game19/QA/V20_Collision/collision_probe.gd" > "$root/proof/collision.log" 2>&1
