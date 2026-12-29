# V26-Pilot — Diken Nöbetçisi 20-pose material & readable anatomy candidate
Scope actual existing elite keeper, Kök Labirenti vault=1, room_stage=2. No new gameplay. Every canonical PNG in V25 verified directly: four directional headings × idle/walk1/walk2/slam/fan = 20 sprites, all 56×41 native = 112×82 screen-world at fixed render size. R2 candidate art is original native-pixel modification of V25 source and owned palette family, not external art. No source edits, no game engine run and no APK by this specialist. R1 rejected and preserved separately (subdued moss/collar). No hero or unrelated enemy files touched.

## Files & structural facts
All 20 v26Keeper0..3_[idle/walk1/walk2/slam/fan].png, alpha and transparent pixel bytes exact, source dark ink footprint and activation (source glow/flare) footprint exact. Visible native pixels across all 20 = 23,044. Existing palette approximate offline comparison uses independently transcribed ArtPilot actor color selection, 4,674 visible pixels differ across all 20 (20.3%). Individual sizes, visible/changed counts, sha256, old and new palette counts are in keeper_metrics.json. Original authored source has 8–10 visible colors; estimated V25 runtime remap 8–9; R2 13–19 deliberate art colors. build_keeper.py and existing_palette_reference.py reproduce exact candidates + native sheets. keeper_ab_2x.png compares unrendered original source to candidate at normal 112×82 nearest; keeper_v25_offline_ab_2x.png compares offline V25 palette reconstruction to candidate; neither is a gameplay screenshot. 4x versions for inspection.

## Improvement intent
- Existing runtime art pipeline maps original exposed bark and amber body seed to same swatch (ae925f), rim and eye glow to same gold (d4b477). Semantic color separation restores readability of amber heart, alert eye and brighter fan activation while retaining dark contour; no extra glow pixels or silhouettes.
- Art-directed short layered wood grain creases on head (front, left, right and rear separately), shoulder/collar bark plates, forearm facets and wrists coordinated per idle/walk, raised slam and open fan pose; back view has no front seed/core drawn.
- Guard is a tree-armor creature: crest and shoulder moss fold through darker leaf grouping and restrained cell-edge highlights, NOT all-body uniform sparkle. Existing antler branch contour unchanged.
- No changed animation timing/transition, pose count, anchor, dimensions, hitbox, guard stats, telegraph, damage, AI, actor speed, reward, save or input. No stronger outline thickness, no particle or full-screen glow.

## Root integration
Original World.gd root_sprite(e) returns canonical strings and is tested against them; do not change. In shared enemy_visual(a) after key=root_sprite(a) for actual root_keeper, only when art_manual_v26 true, use key=key.replace("rootKeeper","v26Keeper") (direct raw-native candidate asset key; keep 112×82 and flip false). This name does not match Painter legacy/art_v23_key checks, so engine nearest path will display 56×41 texture at exact scale with no second remap. Collapse consumes enemy_visual result (WorldCombat.gd kill handler) and living/hit flash same selector. Alternatively if root selects guarded Painter.baked(...) substitution retain canonical string at outer layers and return the direct candidate when correct dimensions/alpha and pilot flag, keep prior cache names for OFF. Copy only accepted native PNGs into art/ and import; leave originals unchanged. Parent may choose fallback if candidate fails actual actor/telegraph readability.

## ENV13 — source-stage check (native QA remains pending)
| Stage | Status | Location / implementation / next action |
|---|---|---|
| 1 Procedural modelling | N/A | Original sprite footprint and pose count exact, no terrain/geometry work. |
| 2 Hydraulic erosion | N/A | No ground/water edits. |
| 3 Instanced foliage | N/A | Actor moss pixels, no separate foliage instances. |
| 4 PBR materials | DEFERRED | Original manually authored 2D bark, resin, personal moss ramps (no PBR claim), verify actual camera. |
| 5 Surface imperfections | DEFERRED | Short bark grain, facets, creases, branch highlights; verify detail not noisy over dungeon. |
| 6 Golden hour | N/A | Indoor existing torch light, no time-of-day change. |
| 7 Global illumination | N/A | No lighting system change. 2D material contrast only. |
| 8 Ambient occlusion | DEFERRED | Original dark ink silhouette mask exact; explicit root/bark folds and same existing actor shadow unchanged; actual view pending. |
| 9 Subsurface scattering | DEFERRED | Baked amber/resin color variation only, no SSS claim; verify active fan and seed color. |
| 10 Fresnel reflections | N/A | Matte bark/moss, no reflective surfaces. |
| 11 Volumetric light | N/A | No shader or extra glow geometry. Original activation mask exact. |
| 12 Wind animation | N/A | Existing animated 20 poses unchanged, no wind. |
| 13 Aerial perspective | DEFERRED | Fixed 2D silhouette; verify separation from revised boss arena in actual normal/alert frames. |

Physical Honor 200 Pro performance not tested. Actual engine before/after frames and root warning tests (16:9/20:9), route/wallet/core tests, unaffected vaults, OFF byte-identical are root acceptance requirements. Source inspection does not establish performance, reference-game parity or full visual release quality.

