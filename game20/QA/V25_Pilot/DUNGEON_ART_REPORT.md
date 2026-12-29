# V25 pilot — Kök Labirenti hall material pass (candidate)
Scope exclusively existing vault==1, stages 0/1/2. No new gameplay or collisions.
Source: V24 project exact existing original native prebakes under art/v23_palette_r2c_hall; authored original pixel strokes and material clusters using Pillow, no external art introduced. Three opaque native 640x352 textures, 2x in world. The baseline source file hashes and candidate hashes, source palette counts and changed pixel count for every room appear in dungeon_metrics.json. Each candidate preserves dimensions and byte-exact alpha. build_halls.py recreates assets. Rejected R1/R2 images retained separately, not for integration.

## Art decisions
- 0 & 1: attached stone pilasters on *existing* wall face, bevel at wall-floor contact, wall-hugging root/moss detail and deliberately sparse chipped slab accents. Existing room-specific tile/grate/board/channel motifs remain exactly positioned. Fixed existing warm torch pool material tint is honored where strokes intersect it.
- 2: original art's seal remains centered, unchanged basic elliptical signature/bronze symbolic glyph and approximate envelope. Deliberate warm stone ring segments, softer engraved glyph and muted tiled inset; no bright new warning-like color. R3 repairs R2 gap-to-opaque-black artifact with layer-alpha intersection before pasting. All doors, torches, existing pillar and actor sprite positions/animations untouched.
- Do not confuse source A/B boards with real engine images. Agent does not run engine because root has one reserved engine slot. Parent must accept only after matched real 16:9 and 20:9 room/telegraph captures.

## Integration
World.gd original room_floor() at 3700 draws floor, gate, exit, torches in order. Only replace floor key at 3702:
```gdscript
 var hall_key="vaultHall%d_%d"%[vault,room_stage]
 if vault==1 and art_manual_v25:hall_key="v25VaultHall1_%d"%room_stage
 put(hall_key,room_center+Vector2(0,352),704,false,1280)
```
art_manual_v25 is root-owned flag; ensure default behavior and A/B off map to V24. Copy exact three candidate PNGs directly into game's art/; import normally. New key deliberately misses Painter.gd art_v23_key() prefix and solid_art() tests, so no repeated runtime remap. Painter.gd put() snaps same dimensions and nearest, cache/visible sprite count same number of draw calls. No other files required. Frontier.gd room_pillars()/valid() fixed old geometry untouched; WorldCombat.gd untouched; World.gd root_keeper(), root_sprite(), root_warning() unchanged.

## ENV13 source-stage review (engine QA pending)
| Stage | Status | Implementation / evidence / limitations |
|---|---|---|
| 1 Procedural modelling | DEFERRED | Repeatable fixed authored 2D grid, collision and map not edited. Verify normal route. |
| 2 Hydraulic erosion | N/A | Indoor rooms no landscape erosion; preserve room1 existing damp-channel/board motif. |
| 3 Instanced foliage | N/A | No foliage instance addition; rooted wall moss is baked artwork, no draw calls. |
| 4 PBR materials | DEFERRED | 2D baked stone, wood, bronze ramps; no full physically based lighting. Compare actual frames. |
| 5 Surface imperfections | DEFERRED | Sparse chipped slabs, joints, lichen, stone rim. Check regularity at native camera. |
| 6 Golden hour | N/A | Indoor warm existing torch pools not artificial outdoor sun. |
| 7 Global illumination | DEFERRED | Baked warm contact tint only; existing torch sprites unchanged. |
| 8 Ambient occlusion | DEFERRED | Narrow wall-foot groove, attached pilaster shadow and roots. Existing actor shadows unchanged. |
| 9 Subsurface scattering | N/A | No skin/translucent asset edit. |
| 10 Fresnel reflections | N/A | Matte stone and roots, no mirror/reflection shader; no wet material change. |
| 11 Volumetric light | N/A | No fog/rays/full-screen effect added. Existing local torch unchanged. |
| 12 Wind animation | N/A | Inert indoor stone/root trim, not outdoor foliage; existing fire animation unchanged. |
| 13 Aerial perspective | DEFERRED | Baked perspective/depth cues not volumetrics; inspect normal aspect camera. |

## Guard art critique / risks
Current keeper is a small brown root silhouette and readable title. V25 does not redraw its existing directional idle/walk/slam/fan frames, HP, telegraph, speed or attack timings. A future original sprite redesign requires preserving 56×41 native directional artwork footprint/112×82 world scale, baseline phase/anchor contracts and readability on the floor. No claim that this task resolves sprite quality or boss movement. Floor is matte, traversable; no new false obstructions, drops, light sources or hazard marks. Validate actual warning overlays and character contrast, 16:9 / 20:9 captures, old 11 core + focused root warning, route and 6 unaffected vault scenes. Physical Honor 200 Pro FPS not tested here; APK scope excluded.
