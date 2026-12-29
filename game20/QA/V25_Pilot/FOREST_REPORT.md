# V25 Gölgeli Koru – woodland-floor authored pilot R2

The V24 exemplar is a mixed temperate woodland with quieter shadowed substrate, a dry worn footpath, ground cover at the shoulders, and fern/moss in sheltered places. This patch preserves V24 road outline, terrain class, guide/collision, biome, lighting, actor identity, other areas, source dimensions and RGB encoding. Native art pitch remains 1 native pixel per 2 world pixels. Reversible candidate tiles: 204, 205, 228, 229. Every changed native pixel is strictly inside `FOREST_EXEMPLAR(3160,620,1560,920)` with biome=1. No water or town change. No new external asset: V24 assets/ palette retained; explicit locally authored fern, moss, grass, gravel and litter motifs. Existing parent-reviewed FreeGameAssets search did not lead to imported art for this bespoke correction.

R1 over-simplified substrate into large flat camouflage after aggressive same-material mode filtering. Rejected. R2 uses 5-pixel same-material consensus for forest, 3-pixel for road, continuous habitat bands preserving original small detail and deliberately designed multi-pixel, rooted shape groups. Preserves material class; never changes a green pixel to soil or vice versa. No blur/sharpen/photo. R1 remains separate. `refine_forest.py` renders deterministic R2 candidate from exact V24 source. `metrics.json` records source-scope and same-coordinate A/B. 65,906 changed native pixels; zero outside scope. Forest 468 measured adjacency pairs exactly preserved. PNGs are source A/B, not engine screenshots.

## ENV13 scoped checks

| Stage | Status | Interpretation/limitation |
|---|---|---|
| 1 Procedural modelling | DEFERRED | deterministic RGB terrain recipe, invariant geometry; actual engine route/framing check due |
| 2 Hydraulic erosion | N/A | no water/runoff/topography changed in scoped forest raster |
| 3 Instanced foliage | DEFERRED | only baked ground cover; existing live foliage untouched; runtime draw-cost/occlusion check due |
| 4 PBR materials | DEFERRED | authored 2D color ramps, no PBR conversion; engine readability check due |
| 5 Surface imperfections | DEFERRED | explicit original 2–12px leaf/gravel/fern marks and transitions; source inspection performed, real camera check due |
| 6 Golden hour | DEFERRED | existing lighting untouched; engine day/night readback due |
| 7 Global illumination | DEFERRED | 2D engine light handling untouched; no true GI assertion |
| 8 Ambient occlusion | DEFERRED | existing larger ground shade retained, lit motif upper-left and lower darker pixels; actor contact validation due |
| 9 Subsurface scattering | N/A | opaque ground raster, leaves in unaffected runtime sprite pipeline |
| 10 Fresnel reflections | N/A | no reflective surfaces edited |
| 11 Volumetric light | DEFERRED | unchanged existing 2D effect; no new cost claimed |
| 12 Wind | DEFERRED | baked low-profile ground plants; live animated plant system untouched, video check due |
| 13 Aerial perspective | DEFERRED | no camera/atmosphere edit; real scene depth check due |

No runtime files modified, no Godot execution, no APK or native Android test. Integrator should compare fixed forest cameras with V25 toggle off/on and the baseline V24 bridge/village unchanged, run existing tests. Source metrics prove scope/format only, not game appearance/performance.
