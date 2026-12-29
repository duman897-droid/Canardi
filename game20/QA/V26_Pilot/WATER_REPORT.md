# V26 Gökçay water and village material border R2

Original raster refinement from exact V25 source, no external assets or palette copying. Native pixel = 2 world pixels. RGB 600×600 per tile retained, original source files not overwritten. Scope limited to V23 approved village/bridge/water strict interior, with V25 forest explicitly protected. 3,421 changed native pixels, zero outside, max HSV saturation .46784. V25 source seam metrics 101 river pairs + 468 frozen forest pairs exactly retained. Actual collision, guide, route and asset dimensions untouched.

## Art decisions

- Current: 2–5 pixel rows of stepped 3–10 pixel clusters cross the flow direction lightly, alternating shallow/medium tones inside actual water only. No new dark lines. Existing large value structure broken with small low-profile ripples.
- Shore: compact 2–6 pixel foam fragments placed within source water mask, no bright pixels on land; one-pixel outer edge untouched. Source isolated foam speck may be changed to neighboring existing lighter tone. No alpha or river geometry changes.
- Dry edges: tiny hand-defined 2–5 pixel stone chips, earth crumbs, moss groups follow existing material boundaries. Warm pavers use earth colors; R1 mistakenly put gravel amidst them. R2 rejects that: recovers entire paved footprint via local cool-stone occupancy + hole-fill, only permits gray chips in nearby earth *outside* paving field. Existing paving field geometry remains; no new path.
- R1 rejected and retained; R2 source visuals reviewed. Water horizontal-change metric 13.07%→15.97% (not a universal quality target). Production quality has to be judged in the engine.

## ENV13
| # | Stage | Status / scope |
|---|---|---|
| 1 | Procedural modelling | DEFERRED: deterministic original source raster, invariant guide/collision; engine route check due |
| 2 | Hydraulic erosion | DEFERRED: only visual bank/current, no physical erosion; bridge traversal/mask check due |
| 3 | Instanced foliage | DEFERRED: no instancing/runtime changes; shoulder baked moss only, engine check due |
| 4 | PBR materials | DEFERRED: existing palette, 2D depiction only; no PBR claim |
| 5 | Surface imperfections | DEFERRED: authored pixel current and small material edges; real camera check due |
| 6 | Golden hour lighting | DEFERRED: unchanged time-cycle; compare engine day/night |
| 7 | Global illumination | DEFERRED: existing 2D system untouched; no GI claim |
| 8 | Ambient occlusion | DEFERRED: existing contact shadows; source chip shading upper-left/lower-right, camera check due |
| 9 | SSS | N/A opaque surface raster, no actors/leaf transmission amended |
| 10 | Fresnel reflections | DEFERRED: hand-authored water glints only, actual animation/reflection behavior unchanged and untested here |
| 11 | Volumetric light | DEFERRED: no fog/shader edits; existing visual regression check due |
| 12 | Wind animation | DEFERRED: no live foliage changes; V25 wind baseline should remain |
| 13 | Aerial perspective | DEFERRED: no camera or depth effect changes, engine frame comparison due |

Source A/B screenshots are offline and clearly labeled. No Godot run, APK, native FPS or device claims. Integrator should capture same bridge/day and village camera, verify V25 forest no regression, test core controller and routes.
