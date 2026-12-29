# Çanardı V22 B • streaming/caching

## Production changes (Frontier.gd only)
- Logic-only guide and generationGuide are loaded into their CPU Images directly, and excluded from the eager rendering-texture cache. Both image data hashes identical to V21.2. Runtime cache estimated 201,261,596 to 183,981,596 bytes in matching nominal RGBA accounting (not physical GPU memory): −17,280,000 bytes = 16.48 MiB. CPU logic images are preserved.
- Existing seeded sector generation split into begin/items/finalize without reordering RNG, placement, drops, or den home corrections. A conservative sector bounding box filters distant planned sites in the item loop, preserving the same exact distance predicates and all generation bytes. The active 5×3 window remains exactly 15 entries; speculative generation is isolated from rendering, movement, projectile collision, den activation and rewards.
- While player approaches a border, update_cells prewarms at most one neighboring row/column (3 or 5 sector records), with one partially generated sector state, 8 placements per chunk, a 950 µs soft per-call budget. The most imminent movement-aligned border wins. Approaching a new border discards the old speculative work, and activation promotes the ready record (or finishes unfinished/full canonical generation synchronously when required), then clears speculative state.
- No threads, renderer/project settings, World.gd, Painter.gd, saves, paths/assets, RNG seed, named points or combat rules changed. No APK generated in this specialist workstream.

## Actual Godot 4.8 Linux headless CPU, not Honor/GPU/FPS measurements
| Test | Baseline exact V21.2 | Final candidate |
|---|---:|---:|
| Full canonical map generated | 1,426 cells | 1,426 cells |
| Canonical SHA-256 | cb4cb4a614a57db83fd8e4284d8f767727ea0f718bc2d2de9e5a86b54727ce1f | identical |
| Den/drop records | 3,323 / 2,545 | identical |
| 16:9 / 20:9 ordinary movement | baseline 120 boundaries, 3,600 steps | 120 boundaries and 3,600 steps **each ratio**, 0 failures |
| Active state SHA-256 | a16c0ce2ab564c5d37bac11bb04e3363e82bf074895abec4be460f1bd1599130 | identical both ratios |
| Border normally fully prepared | N/A | 119/120 (16:9), 120/120 (20:9) |
| Max speculative sectors | 0 | 5 |
| Full game-tick crossing medians | 22.461ms | 4.001ms (16:9), 6.978ms (20:9) |
| Full game-tick crossing maxima | 215.837ms | 106.871ms (16:9), 62.830ms (20:9) |
| Non-crossing game-tick median | 0.892ms | 1.666ms, 1.579ms |
| Actual isolated prewarm slice time | N/A | 258 calls, median0.984ms, p95 1.198ms, p99 1.747ms, max3.305ms, 2/258 >2ms |
| Direct teleport, true dash, speculation/normal collision | N/A | 546 checks each ratio, 8 diagonal dash crossings, 0 failures |
| Real legacy roadtest / pathtest / realmtest | previous verified | all exit0, zero script errors; cargo/harvest once, 27 loadout matrix; 7 cities/28 sites/21 waves |
| Named landmarks + travel stops | 21 +29 | all 50 valid in both ratios |

Cloud load and scheduling varied between runs; these timings show the task's CPU redistribution, not a controlled hardware speed multiplier or 60FPS guarantee. Startup remains synchronous; arbitrary last-second dash/teleport falls back to original canonical generator. The prewarm budget is soft (single finite chunk may overshoot or OS may preempt); exact max observed 3.305ms in separate 32-path budget probe. Frame drawing, cold texture baking, actual Android GPU memory, thermals, physical performance, save/reward device lifecycle untested in this workstream. Existing geometry and data fingerprints are preserved; V21.2 road broad-edge imperfect areas remain unchanged, not falsely claimed fixed.

### ENV13 continuity
1 procedural generation byte-identical verified; 2 actual hydraulic simulation N/A (existing 2D river/road proxies untouched); 3 foliage generation byte-identical; 4 PBR N/A existing 2D art; 5 material imperfections asset unchanged; 6 golden hour unchanged; 7 GI N/A 2D project; 8 AO unchanged; 9 SSS N/A; 10 reflection unchanged; 11 volumetrics N/A; 12 wind unchanged; 13 aerial perspective unchanged. No new visual art/effect acceptance inferred from CPU data.

### Matched visual and repeat timing
- Existing software Godot camera renderer, same camera/time/player fixture: 8/8 RGBA-identical village and forest day/night frames (1152×648, 1440×648). Raw PNGs in specialist captures directory and hashes in frame_compare.log.
- Additional sequential same 12 genuine walk cases: crossover per-case timings all reduced; median baseline 15.613ms -> final 3.408ms, max59.705ms ->18.598ms, warm regular tick median0.718ms ->1.143ms. All 12 full prepared and same movement state SHA 2b117a5bd276d74836a99918ae42891c8324b9b82d185adcd5eedadf00acf7, 0 failures. See short_baseline.log and short_candidate.log, including each position/direction; still cloud load varied, not an Android/native performance measurement.
