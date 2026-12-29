# Çanardı V13 — skill/path icon-only pilot

Scope: 42 newly authored PNG textures at exact 48×48 native pixel resolution. 9 skills; 24 one-per-node motifs; 6 HUD utility glyphs (including distinct dash/run, potion, interact, pack, mastery); 3 state overlays. World.gd changes 6 narrow visual hunks. Original icon art, no runtime/saved data changes, no altered touch hit bounds. `skillpix` and path assets do not overwrite existing world items. Existing gold/teal HUD frame retained. Locked path icons retain readability (separate alpha108 circle plus 20px padlock) versus prior alpha189 overlay; active state retained. Art assets use integer-pixel shapes, a consistent deep contour, short material-specific ramps, common highlights. The FreeGameAssets first-party catalog was searched for appropriate native pixel skill art; catalog has broad Fantasy RPG Icons collections but the existing HUD's 30–82px target and semantic consistency favor a self-authored coherent set; no download or borrowed third-party artwork used. Manifest and generation file included. Total raw RGBA texture memory for 42 icons ~0.37 MiB, pre-existing image cache unchanged. No claim of measured GPU time.

## Verification
- Exact V12 and candidate Godot4.8 run separately with private XDG directories, original `--uitest`: `MOBILE_HUD_SPEECH_JOURNAL_PACK_COOLDOWN_OK` both. V12/Candidate exact game software Image frame 1152x648; actual headless engine images, not GPU renderer and not a physical phone.
- First candidate `--pathtest`: `LOADOUT_MATRIX_OK 27` and `PATH_GRAPH_HYBRID_RESET_CAPSTONE_OK`; second candidate visual only after updated dim/lock. No file or gameplay architecture change.
- Retain actual before/after full snapshots in evidence/before and evidence/after: class.png, ui10.png, ui300.png, ui356.png. Crops and paired frames have no geometric changes (same resolution and state). Actual phone visual/device FPS and touch ergonomics not measured. No release acceptance.

## ENV13 sequential scoped audit
| Stage | Result | Evidence or rationale |
|---|---|---|
|1 Procedural Modelling|N/A|HUD-only generated 2D integer glyph geometry; no terrain/scene geometry changed. Actual UI frames verify placements.|
|2 Hydraulic Erosion|N/A|No terrain/water/collision change.|
|3 Instanced Foliage|N/A|No foliage change.|
|4 PBR materials|N/A|Pixel symbols intentionally use short authored material ramps, not PBR.|
|5 Surface Imperfections|DEFERRED|Clarity prioritised at 30–82 logical px; tiny facets and edge highlights visible in actual software frame, no native GPU approval.|
|6 Golden Hour|N/A|HUD unlit and independent of scene time; no world lights changed.|
|7 GI|N/A|HUD no physical illumination.|
|8 AO|N/A|HUD no world contact shadow; existing panel backgrounds preserved.|
|9 Subsurface Scattering|N/A|Opaque symbolic 2D artwork; no skin/foliage shading change.|
|10 Fresnel Reflection|N/A|No physical surface/scene material change; ice and glass motifs baked only.|
|11 Volumetric Light|N/A|No shader or VFX changes.|
|12 Wind Animation|N/A|No scene-motion changes.|
|13 Aerial Perspective|DEFERRED|HUD contrast and fixed perspective examined in software game frames; actual phone and native GPU readability still open.|

No damage, save, input, progression or reward claim from this isolated visual pilot. Integration owner must rerun relevant functional tests after merging other specialists' work.
