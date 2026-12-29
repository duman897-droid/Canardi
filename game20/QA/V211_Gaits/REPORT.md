# Çanardı V21.1 — üç sınıf yürüyüş/koşu animasyonları

- Exact source: V21 Godot ZIP SHA256 cce7251d468d551e4eb1d06c2fc612e6548b3bc742189458ae783e14da4db600.
- Root cause verified: V21 hero_draw old sword side had 4 phase slots but 3 actual poses (1,2,3,2), archer/mage side had 2; turning vertical reused same sparse walk frames and sprint lacked distinct sprite motion. WorldCombat already used 188 walking /292 sprint speed plus a normalized step_time. Neither speed, existing step_time, collision, hit timing, equipment or audio timing changed.
- New project-owned derivative sprite work: **144 separate PNG frames, 8 authored poses for each walk AND run of each three classes in side/front/back**; side direction mirrors as old game. No external sprites or reference game art. Upper face, hair/hood, scarf/cloak, class palette, weapon orientation and original hand-painted thigh/boot texture retained from approved V21 assets. New independent hip/knee/ankle curves, far/near limb layering, boot reposing, separate stride amplitude and grounded/flight phases; stable canvas centers. These are assembled/repainted sprite drawings based on existing project art, not 144 unrelated newly generated character designs. Each alpha silhouette checked. Initial sword rear boot crop detached/thin was rejected; final source uses complete w4 boot mask and attaches under coat, verified at native raster and actual rear examples. Original source PNGs unchanged by hash.
- Visual phase tracks actual distance (8 poses per96 world px running, 8 per78 walking; two alternating contact phases aligned with pre-existing 48/39 footstep spacings). Existing class skills, aim, attacks and dash retain original frames; locomotion override only if moving with no active aim/swing/pose/dash. Existing root V21.1 scale/bridge fixes are separate integrator scope. 
- Runtime: two fields/helpers in World.gd, one visual-only phase increment in WorldCombat.gd; no save/schema changes. Existing art pipeline nearest 2×2 plus scoped V21 actor contour reused; no new animation engine/dependency. 144 assets ~3.4 MiB source, static sprite texture baked/cache keyed as current pipeline; phone memory/load unmeasured.

## Actual test evidence
- Before16/20 and After16/20 runs: 18 cycles per run ×8 displacement samples, 3 classes × 3 directions × 2 modes. 72 total cycles/576 phase sample events across baseline/candidate, 4 exit0, no SCRIPT ERROR, 45 actual saved gameplay frames per run (180 total); all captured GRID_TEST 0. Direct movement through existing game(dt,vector,...) with real simulation position, matched distance/time across versions. Each class 187.998px walking and 292.002px sprint one-second movement unchanged, actual touchscreen attack swing .32. New sprite key matched each intended phase while moving, no duplicate slot or lost phase.
- sprite_contract.gd: 288 native raster variants at h36 and h52 logical pixels (18 &26 native rows), every cycle 8/8 unique after actual Godot baked conversion. Minimum largest alpha component 112 cells and maximum detached microfragment one native cell. All source alpha silhouettes largest connected component, no detached source piece >10 pixels. 
- Evidence screenshots: actual Godot 4.8 internal software Image draw from runtime, same viewport and movement distance, not native GPU/phone. Canardi_V211_Run_8_Faz_16.png and ...20.png show eight source-matched side gait samples for each class; 2× nearest crop explicitly labeled. Actual_16/20 full camera examples. Yon_Yuruyus_20 front/rear and walk sample compare. GIF is a deliberately slowed loop of the eight actual 20:9 sampled frames with before/after, not continuous recording or phone FPS.
- Tests: scripts motion_probe.gd, sprite_contract.gd, raw logs under logs. To regenerate art, run build_gaits.py from isolated checkout's parent (game20/ expected) and verify provenance.json. Contact sheet generator reads proof/{before,after}{16,20} actual capture folders. 
- No original terrain changed; all player locomotion classes improved in all game areas, no NPC/enemy/quest changes. All art values original project-owned derivative; no external replacement needed due exact identity constraint.

## ENV13 check (only character gait)
1 Procedural modelling N/A 2D existing character pose system. 
2 Hydraulic erosion N/A terrain unaffected.
3 Foliage N/A no tree/grass edits.
4 PBR N/A authored original pixel sprite layers.
5 Surface detail PASS limited, existing class cloth/metal and boot ramp preserved; actual before/after native pixel textures.
6 Golden hour DEFERRED no special lighting test, no illumination change.
7 GI N/A no GI.
8 AO PASS limited, existing ground shadow and root placement unchanged, articulated foot poses checked at native software raster.
9 SSS N/A no SSS.
10 Fresnel N/A no reflective change.
11 Volumetric N/A no volumetrics.
12 Wind DEFERRED cloak phases retained from existing approved sprite source, no atmospheric wind test; actual locomotion phase samples only.
13 Aerial perspective DEFERRED same camera/target view, device and environment depth not tested.
Physical Android performance, real frame pacing/thermal, touch-screen dimensions, native GL GPU not measured. Actual player feedback remains necessary. 
