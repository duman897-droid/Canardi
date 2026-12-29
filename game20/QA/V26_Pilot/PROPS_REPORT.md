# Çanardı V26 — P1 local fountain & bazaar awning (original native paintover)

## Exact live slots, not suggested assets

| Key | Actual source | World anchor | Actual logical render | Native art | Change |
|---|---|---:|---:|---:|---|
| tree5 / tree5fade | art/tree5.png, fade from Land.landscape | (1100,859) | 112×110 | 56×55 | Deliberate sandstone arch, cool chiseled shadow plane, original shrine/bell motif, bronze spout, blue-water basin, stepped foundation & ivy clusters |
| roadMarket0 / roadMarket0fade | art/roadMarket0.png, fade from World.init_life | (1390,1010) | 150×98 | 75×49 | Green/cream folded awning planes, local cloth seams, darker curved valance, top beam light; vendor counter/produce rows 23+ exactly unchanged |

The fountain's water effect in Land.gd uses existing anchor p+(sin(j*19)*f*9,-51+31*f*f). No script, collision, world position, water VFX, light, interaction, tree, house or route changed. RoadMarket0 is used outside the local bazaar, so the integrator must scope override to exact anchor rather than replace the global source. Both normal/faded PNGs use their own unchanged exact V25 native alpha masks and unchanged dimensions/pivot. Source visual work only; no gameplay rendering acceptance claim.

## Reproducibility and evidence

- /original contains exact V25 native textures extracted by an isolated copy of the real unmodified Painter.baked() and ArtPilot.gd, using actual draw sizes derived from source images, same fade alpha rules and same active pilot palette.
- build_props.py is the original deliberate manual pixel contour/material paintover. No external or reference asset was downloaded, copied or required; uses existing approved Çanardı art and original authored shapes. No global sharpening/saturation.
- /native contains four proposed PNGs for visual-only runtime mapping.
- props_manifest.json records per-file hashes, exact native dimensions, alpha and bbox equality, changed RGB counts and palette count; all candidate visible RGB values validated against ArtPilot.COLORS 0..40. A/B native source-only zoom under /proof.
- Old fountain source is more ornate; candidate improves distinct surface planes, cool blue water and readability, but relative ornament detail differs and must be judged in actual gameplay. Market awning improvement is clearly localized folded-cloth material modeling; old market goods remain.
- Actual engine V25 square_day reference observed; V26 native source art only, no phone/frame timing or in-engine V26 frame captured by this subtask.

## ENV13 ordered art acceptance

| # | Stage | Status | Evidence/risk/next |
|---:|---|---|---|
| 1 | Procedural modelling | DEFERRED native | Exact original alpha bounds/dimensions and world anchors, hand-authored 2D material planes. Verify candidate in same actual engine camera. |
| 2 | Hydraulic erosion | N/A | No terrain/hydrology/river geometry changed. Basin appearance only. |
| 3 | Instanced foliage | N/A | No vegetation placement, batching or foliage animation changed; fountain decorative ivy RGB only. |
| 4 | PBR materials | DEFERRED native | Palette-constrained 2D sandstone, metal, cloth, water ramps; no physical PBR. Native screenshot required. |
| 5 | Surface imperfections | DEFERRED native | Authored mortar seams, beveled stone clusters, folds and moss; compare source A/B and actual scene. |
| 6 | Golden hour lighting | DEFERRED | Existing lighting behavior not edited; inspect matching day/dusk frames. |
| 7 | Global illumination | N/A physical | Existing 2D ambient/local light remains; no true 3D GI claim. |
| 8 | Ambient occlusion | DEFERRED | Existing prop contact shadow and pivot unchanged, exact alpha. Verify in-engine ground contact and fade. |
| 9 | Subsurface scattering | N/A | No physical SSS; cloth/ivy hand-authored. |
|10 | Fresnel reflections | DEFERRED | Blue basin paintover retains existing dynamic particle timing and anchor; no physical Fresnel claim. Verify moving fountain in engine. |
|11 | Volumetric light | N/A | No atmospheric or light layer change. |
|12 | Wind animation | N/A | Canopy static fabric artwork only; existing world wind systems untouched. |
|13 | Aerial perspective | N/A | No camera/depth/terrain geometry or distance rendering changes. |

Physical Honor device performance, native scene captures and gameplay regression remain integrator gates. Do not count this source-only A/B as an actual game screenshot.
