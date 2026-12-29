# V27 focal village art and fountain — isolated source pilot

## Before code audit (performed before creating candidates)
Baseline V26 exact source: Land.gd SHA256 920e8b8cb0b11afeeeb95dd907f680a4d01236d18150b37a9b795d62da84e10d; Painter.gd e55f0a64afac038e1a4a491fe58df96002c208e2c4fd4f740b0bfac5d0158b58; World.gd 768df311170b722fbac25dc82eb9d8e7cbf12fcbd5c05735bfa136e7cf427510. Land:161–166 positions; 280–302 R3 lookup/flow; 316–320 R3 render and occlusion; 353–376 existing architecture and lighting. World:1187–1194 existing cast/contact shadows; 2680–2725 local night pools/glows; 3399–3402 exact local market override. Painter:139–175 native V26 cache/scope. Source fountain R3 ed7fee3f... and fade f771d073...; 72x76 native, 144x152 rendered, (1100,859), existing 95x48 collision.

Observed actual V26 final_on_yes square_day/square_night frames: higher fountain is coherent/recognizable but very flat cyan water and a mechanical dark foot bar; ivy blobs repeated. Windows and lamp glass muted, particularly lamp glass oddly green. Existing roof/awning details should not be flattened; preserve geometry.

## Candidate
- art/v27_manual includes fountain normal/fade, all five village facade native replacements (house0, house1, house2 inn, housePilot0 and housePilot2), exact local roadMarket0 normal/fade, native tree4 lantern. All dimensions, original alpha (including fade), bbox and foot unchanged. Fountain uses existing project palette 4194c2 blue accent in existing water pixels only; all authored colors within ArtPilot.COLORS. No extra model/sprite imported.
- make_focal.py reproducible authored masks/pixel clusters, no global color filter; manifest exact source files and world anchors. Source candidate before/after at same nearest scaling in proof. Facade altered 2.49–3.84% opaque pixels; localized pane warmth, small roof tile cluster accent and selective upper fabric fold. Market nine pixels only. Lantern 11 pane pixels changed green→amber.
- Fountain 695/3712 RGB pixels changed; exact R3 alpha, bottom footprint unchanged; more saturated blue midwater, layered broken reflection bands, two/three tone static foam; purposeful ivy leaf fan clusters within old silhouette, softened/two-tone base foot.
- Land_fountain_v27.diff is a V27-only opt-in patch for art lookup with exact 72x76 normal/fade dimensions, fallback to exact V26, local low-alpha direction contact shadow and moving blue/aqua lanes + broken foam/ripples. Existing reduced-FX setting, world anchor, mask, collision and story unchanged. Integrator owns actual art_manual_v27 flag, scoped facade routing/fade, lantern runtime light and regression. No integration file touched in focal task.

## ENV13 ordered acceptance
|#|Stage|Status|Evidence/next|
|---:|---|---|---|
|1|Procedural modelling|DEFERRED native|Original source positions, alpha and dimensions exact; no geometry/collision changes, actual frame pending.|
|2|Hydraulic erosion|N/A|No terrain or hydrology edit in this task.|
|3|Instanced foliage|N/A|Decorative source ivy RGB only, no plants/instances changed.|
|4|PBR materials|DEFERRED native|2D material pixel ramps, not physical PBR; compare actual day/night.|
|5|Surface imperfections|DEFERRED native|Localized pane, ridge, fold, masonry, leaf and foam pixel clusters; source A/B checked.|
|6|Golden hour lighting|DEFERRED|Night source routing/glow is integrator; verify exact matching captures.|
|7|Global illumination|N/A physical|No physical GI. Existing 2D lighting retained.|
|8|Ambient occlusion|DEFERRED native|Existing cast plus one proposed low-alpha directional contact under exact foot, hidden case skips; visual QA.|
|9|Subsurface scattering|N/A physical|No 3D SSS; hand-authored foliage/canvas colors.|
|10|Fresnel reflections|DEFERRED native|Authored blue basin bands and real moving 2D fountain particles/rings; not physical Fresnel. Actual animation check.|
|11|Volumetric light|N/A|No volume/atmosphere project change in this subtask.|
|12|Wind animation|N/A|Static decorative fountain ivy artwork only; existing vegetation motion unchanged.|
|13|Aerial perspective|N/A|Same camera and scene geometry in proposed focal scope.|

V27 actual motor screenshot, runtime behavior, physical Android FPS and acceptance remain integrator gates. Source zoom is explicitly not a game screenshot; no APK.
