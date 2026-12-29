# Çanardı V20 C — Independent art / scope gate
**GO as an explicitly limited and reversible pilot for user review, conditional on root's runtime gate. Not GO for final/beta, Xaliora parity, or expansion to the remaining six regions.** No independent gameplay/scope blocking regression found in reviewed snapshots. No APK. Inputs: exact B base, merged C; actual Godot 4.8 offline software renderer at 1152×648 / 1440×648; no physical GPU, FPS or device validation.

## Independent outside-scope control
External review script, fresh XDG per source, same camera/hero/clock/fixture: outside pilot (6300,500, biome 1), remote CITIES[2] snowy town (biome 2), both day+night. 4/4 B→C decoded RGBA frames byte-identical; eight GRID checks zero faults / 233280 each. The outside.gd and proof/b, proof/c, asset_and_outside_audit.log files retain evidence. This confirms those representative regions unchanged, not every world frame. Worker tested other six vaults in isolation; root tests traversed all 21 rooms and 7 once-only rewards.
- PNGs 995→1015. 989 original files byte-identical; six replacements only existing ID1 vault gates ×2, halls ×3, pillar ×1. No deletes. 20 added: 10 local terrain tiles, 2 crowns, 2 house palette variants, 3 tuft variants, 3 ID1 torch frames.
- First manifest check expected only hall/pillar prefix but ID1 gates are intentionally changed; corrected QA filter to include gates; no runtime modification.
- World source masks pilot village biome0 and forest biome1; character render height and default controls conditioned on exact rectangles or vault ID1, other region defaults untouched. No external asset mix. Explicit user control preference may change controls outside pilot by intended choice. Source contracts retain original town collider footprints, routes, resources, NPC spawn, reward records; no claim new global enemy safe-zone behavior in unmodified regions such as Buz Tacı.

## Actual visual review
Observed integrated 20:9 village/day/night, forest/day/night, and three Kök Labirenti frames; compared exact matching B captures.
- Village: visual improvement obvious, paved central plaza and approach bands replace uniform sandy ground. Fountain remains legible, door/building pivots intact, larger hero/health bar readable compared to B tiny hero, ground shadow and lighting retained. Remaining gap: paving boundary abruptly changes from dirt into straight stone strip; layout remains cross-shaped instead of convincing winding organic streets. Existing lantern/market/fence placement and only two palette variations do not constitute fully unique building architecture.
- Forest: less cyan/blue saturation, better palette harmony; fern/grass texture and different tree tints improve occupancy. Enemy fade reveals previously hidden mobs, hero reads noticeably larger, no detached health bar visible. Remaining gap: repeated silhouette clusters, broad geometric patches in ground, full-tree transparency feels like a ghost rather than selective near-canopy reveal. Existing trunk proportions and bush material support a coherent local grid but not the reference's painterly crisp depth.
- Vault: three actual rooms now visually differentiated (storage, root/water gallery, seal hall); cover, door, warm animated torch placement and centered path are understandable; hero/boss ratio clearer. Remaining gap: very broad rectilinear slabs and flat stairs have different texture density and depth than outdoor houses; torches have modest pooled lighting, no strong occlusion nuance. Sanctuary's giant floor seal is clean but repetitive. 20:9 outer dark area is room overflow, not screen letterbox.
- HUD: automatic smaller/lower-opacity controls improve view; labels and status generally readable. Remaining gap: several large active icons still obscure near-market/forest; improve specific hitbox-safe control positioning if C proceeds. No need to change controls globally.

## ENV13 ordered acceptance (C pilot, not full game)
1 Procedural Modelling PASS scoped 2D authored masks/layout, true software frames.
2 Hydraulic Erosion N/A 2D no water rework, preserved river/bridge.
3 Instanced Foliage PASS scoped foliage density/palette and enemy reveal in frame; native performance DEFERRED.
4 PBR Materials N/A actual PBR; 2D equivalent material clusters observed, artistic polish pending.
5 Surface Imperfections PASS scoped chipped/irregular stone, root/moss details; abrupt paving/ground transitions remain visible.
6 Golden Hour Lighting PASS scoped distinct matched daytime/nighttime lighting states, no new physically based light system.
7 Global Illumination N/A true GI; existing 2D pooled lights preserved.
8 Ambient Occlusion PASS scoped ground contact shadows and pillar bases; more layered depth desired.
9 Subsurface Scattering N/A 2D sprites.
10 Fresnel Reflections N/A inherited river, no new actual Fresnel.
11 Volumetric Light N/A true volumetrics; inherited atmosphere masks/local torch 2D pools only.
12 Wind Animation DEFERRED independent stills; inherited tree gust/crush and authored torch frames not certified as native motion.
13 Aerial Perspective PASS limited depth/occlusion visibility from normal camera; forest repeated silhouettes and dungeon flatter perspective remain below visual reference.

No phone safe-area, frame times, real FPS, exact graphics parity, benchmark hours, or human visual acceptance claim. User approval required before other six regions are expanded.
