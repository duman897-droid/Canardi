# V27 P0 terrain and Gökçay material refinement R2

Read-only baseline: exact V26 integrated Godot project; candidate files separate. No asset copied from reference game. Pixel art is original, hand-defined pixel stems/clumps/flow forms plus original common palette, local contact shadows, native 2-world-pixel pitch. Existing terrain silhouette/material classification, guide, path/collision, other regions, bridge board and original files preserved. A/B toggle patch for integration only; no runtime file edited here.

## Code diagnosis (V26 baseline, before edits)

- Frontier.gd 43–53 declares the V23 pilot tiles, village and forest scope; forest exemplar coordinates. 55–107 chooses and materializes forest decorations and existing non-blocking anchors. 109–114 terrain prefix selection uses V26, V25, V24, V23 then landpilot fallback. 123–137 guide/biome/water/lanes. 143–155 art-only bilinear visual lane sampling; actual generation lanes remain at 157–158. 526–538 bridge and world collision rules.
- Frontier.gd 606–625 tile cache state and prefix parser. 629–641 bridge support water contacts; 642–648 actual flat land texture draw. 649–661 existing ground decorations, separate from RGB terrain. 662–668 renders 102 moving local water bars, source of pale scratches besides static pixels; 669–672 bridge drawing.
- Land.gd 200–201 river centerline (preserved); 242–253 forest plant road mask and anchored contact; 378–390 atmospheric rain with road and particle masks.
- Painter.gd 159–203 sprite baked quantization and remap, not the terrain image path. 277–288 native camera grid. 307–341 put snaps position/dimensions to GRID, direct nearest texture when not baked, and offline cache. Thus native RGB tile replacement is correct for terrain rather than postprocess sharpening.

## Art decisions and evidence

- Three original grass colors (#294b35, #416b3a, #669548). Replaced large arbitrary camouflage swaths with a calm mid-tone base, small broken shadows linked to real tree anchors, hand-designed small stems and discrete 8–12 native pixel ground clumps. Plants restricted to exact prior grass material. Existing foreground/runtime plant poses remain separate. Strengthened art-only road exclusion for ground plants when V27 is enabled. R1 flat dotted floor and geometric oval shadows rejected; R2 source inspection showed readable stems with a quiet surface.
- Gökçay: navy/teal depth with 5 original shades (#1d3e47, #2a515d, #3b6571, #537c83, #779b9c), compact stepped low-contrast reflections, sparse foam within actual source blue-water mask. 3,230 old bright pixels in the measured local water mask versus 582 after (defined as R>=115 and B>=155): -81.98%. Dynamic conditional retains 34 of 102 original phase indices (nominal -66.67%), masks water and dims local glints; actual visible on-screen count depends camera/state and must be measured from engine. Original deck geometry/order untouched. Actual old river measured 101 adjacent pairs preserved.
- Square: cool stone palette and restrained warm pavers, dark cool crevices. Paving field recovered from cool-stone density with hole-fill because warm stones share earth hues. Only old stone art and warm-stone pixels within existing field are changed, no path plan alteration. Existing irregular stones remain. Source-only p10 drops 86.59→75.84; not the full-scene p10 target (must measure actual engine frame).
- Exact 856,033 changed native pixels. Outside authorized scope and strict interior = 0. Source dimensions/format unchanged; 468 frozen forest pairs exact. Core grass palette three tones; boundary feather retains legacy interpolation and audited endpoints, so whole scope color count exceeds three. All changes reversible and original V26 source untouched. R1 archived separately. Source A/B panels are offline proof, not screenshots from the motor.

## ENV13 (scoped acceptance)

| # | Stage | Status / scoped evidence |
|----|---|---|
|1|Procedural modelling|DEFERRED: native deterministic RGBA-independent raster source, invariant guide/path; collision and route engine check due|
|2|Hydraulic erosion|DEFERRED: visual water depth/current only, no topography or water collision changes; verify bridge pass/shore look|
|3|Instanced foliage|DEFERRED: baked 3-tone plants plus untouched live sprites, stronger local visual mask; runtime density and timing check|
|4|PBR|DEFERRED: authored 2D material shading, not physical PBR; compare actual engine daylight|
|5|Surface imperfections|DEFERRED: discrete grass/floor, restrained paving, water current; source inspection only, engine quality check due|
|6|Golden hour|DEFERRED: existing day/night unchanged; verify silhouette at night|
|7|GI|DEFERRED: unchanged 2D lighting system, no actual GI claim|
|8|AO|DEFERRED: limited baked root contacts, bridge support remains under deck; compare actual actor shadows|
|9|SSS|N/A for opaque baked terrain; no actor/leaf transmission edited|
|10|Fresnel|DEFERRED: 2D water depiction plus dimmer live bars only, no physical reflection claim|
|11|Volumetric light|DEFERRED: unchanged rain/fog effects; pass actual scene readability|
|12|Wind|DEFERRED: ground stems baked, existing dynamic foliage unchanged; video check due|
|13|Aerial perspective|DEFERRED: camera and atmosphere unchanged; assess reference scene composition in engine|

No Godot or Android run in this work folder; no FPS/device/build claim. Apply patch on exact V26 Frontier and supply art_manual_v27 separately, keep V26 fallback. Compare same camera 1152×648 with V27 false/true and run unaffected routes/scenes. Actual full-frame saturation and p10 targets are not inferred from native texture metrics.
