# Çanardı V13 lighting clarity pilot

## Scope and root cause
Baseline V12 uses individual Sprite2D nearest filters; actual world software path is 576×324 pixel grid (1152×648 output) and preserves 2×2 pixel blocks. Thus no indiscriminate post-sharpen was applied. The visual fog comes from accumulation: dawn fullscreen colour alpha max 0.24, night 0.60, five 880×534 cloud masks, three 920×432 blue mist masks, source amber/cyan halos with original max alpha 135/173, plus a warm bloom attached directly to the hero when dawn/night. The baseline screenshot confirms pronounced wash-out in hero/terrain/trees.

Candidate source-only patch modifies five files: `Painter.gd` adds cached environment-derived alpha masks; `Frontier.gd` three smaller moving ground-only cloud masks; `Land.gd` two smaller low-alpha rain mist masks and compact source-local environmental glows; `World.gd` lower ambient alpha and source-specific ground pools drawn before actor silhouette/shadows, no false hero bloom, compact night glows and firefly halo; `project.godot` explicit nearest default inherited canvas filtering. All original world art, camera, hit, collision and save behavior unchanged. Combat sun/blue effects and visual state timers remain unchanged; weather motion and rain streaks retained. Derived masks use existing project-owned art only; no third-party asset fetched. Source provenance: original baseline `art/cloud.png`, `mist.png`, `sun.png`, `blue.png` (scaled alpha caches only, no copied external IP). Ambient alpha dusk 24→8.5%, night 60→46%, cloud center alpha~63→25, mist 56→18, environmental sun 135→59 and blue 173→62; new grounded pools alpha varies with dawn/night, never over the hero sprite.

## Actual evidence
Six exact matched software-engine frame pairs at 1152×648 (not native GPU or Android), same camera/time/position/fixture and scenery: town dawn 06:24, midday 12:00 and night 23:00; forest rain and clear 10:30 and forest night 23:00. Every one of 186,624 2×2 pixel groups identical within each sample, 0 failures in all six baseline & all six candidate views, logs `before.log`,`after.log`. Test-only deterministic frame sampler `capture_hook.py` is not production source. `evidence/*_compare.jpg` pairs and raw PNGs in `before/` and `after/`.

Same hero region 56×53 screenshot ROI mean absolute neighboring luminance difference (8-bit units, composited pixel edge contrast; no claim of resolution or device FPS): dawn 4.01→7.10 (+77%), night 2.71→4.89 (+80%), forest rainy 5.55→6.50 (+17%), midday 7.96→9.04 (+14%), forest clear 6.34→6.73 (+6%), forest night 2.29→3.66 (+60%). Full center region 430×328 edge change all 6 positive; exact numeric JSON in evidence. Night scene remains visibly darker than noon, hero no longer has fake amber cloud. Weather still identifiable by rain streaks. Render calls in sampled software world vary baseline→candidate 466→474 dawn, 437→436 noon, 465→473 town night, 331→328 rain, 327→325 clear, 345→345 forest night; this is counted world draws, not native GPU timing. Added cached source mask data ~8×180×180×4 ≈1MiB raw plus normal cache sizes; no new texture files in APK. Native 16:9/20:9 render, touch and mobile performance still untested. Existing world ground/source art remains as V12; this pass targets fog and lighting, not redraw.

## ENV13 sequential scope
|Stage|Status|Evidence / rationale|
|---|---|---|
|1 Procedural modelling|N/A|No geometry/terrain/collision changes, frame placement fixed.|
|2 Hydraulic erosion|N/A|No water mask or terrain change.|
|3 Instanced foliage|N/A|No foliage density/placement change, same visible tree and grass silhouettes.|
|4 PBR materials|N/A|Original 2D baked lighting retained; no 3D/PBR claim.|
|5 Surface imperfections|DEFERRED|Existing texture detail now less obscured in matching software frames; geometry/source unchanged, native verification pending.|
|6 Golden hour|DEFERRED|Dawn warm trim and nocturnal darkening preserved, smaller local glows; matched 6 software frames passed grid not native QA.|
|7 Global illumination|N/A|No GI added; 2D ambient wash remains art-directed approximation.|
|8 Ambient occlusion|DEFERRED|Existing contact shadows unchanged, new pools layered beneath actor/shadow; native validation pending.|
|9 SSS|N/A|Opaque pixel sprites; no skin/leaf transmission added.|
|10 Fresnel reflections|N/A|No water/material shader edits; existing water streaks intact.|
|11 Volumetric light|DEFERRED|Physical volume not claimed: smaller 2D masks reduce screen haze while rain still reads; native evidence pending.|
|12 Wind animation|DEFERRED|Existing moving cloud mask, rain streaks, foliage and smoke code remain time based; exact screenshots at two forest times; no native movie/FPS.|
|13 Aerial perspective|DEFERRED|Darkness/time and clear silhouettes in composited frames verified with local edge measures; physical screen clarity not measured.|

This pilot is scoped visual evidence, not full ENV13 acceptance or human play validation. Integration owner should rerun existing tests post merge and build signed Android only after verification.
