# Çanardı V20 A — Independent integrated review
Scope: read-only production snapshot from integrated/game19; baseline V19. Fresh disposable XDG data; no user record, no Android export/signing. All captures are actual Godot 4.8 project software-render frames from a 1440×648 SubViewport, not device screenshots.

## GO for A private Godot source, contingent on parent’s full test suite
- Application starts at real class selection. Touch Archer, confirmation, intro skip, field; menu and role correct.
- Android-back Node notification from active field opens centered pause. Actual game(dt) leaves player, world clock, and t unchanged. Resume and open inventory use layout-transformed touch coordinates. Back closes inventory. Ordinary hurt action followed by application-pause notification produces readable V20 state with exact HP and potion stock. Touch resume also works with simulated asymmetric safe rectangle. Five grid checks 0/233280 invalid pixel groups. Six PNG captures and combined.log.
- Source inspection verified that integrated lifecycle tap uses centered coordinates after safe-area conversion, warning/back modal blocks input in warning, save records use separately versioned V20 path and old paths are fallback candidates, backup staging validates old valid current record before overwriting backup. No new recovery or malformed-record tests independently executed (owner tests separate).
- V19 normal save field producers checked against V20 validation: item levels 1–20, slot 0–2, rarity 0–3; biome/landmark 0–6, trained/mastery/deep paths in matching producer ranges; caravan cargo and camps in range. Valid ordinary class selection and save smoke passed. Full V18/V19 progression migration evidence supplied by lifecycle worker separately.
- Enemy collision path now routes original quest pursuit through existing move_field/substepped move_safe. Projectile barrier sweep checks world solid footprints distinct from water, plus dungeon solid perimeter, pillars, and reachability. No new full battle traversal run independently.
- All 995 source asset PNG SHA256 mappings identical to V19. Stable package identity com.muhammed.canardi, code20, version 0.20, arm64, signed preset; native sign/install and package migration not exercised. Existing app id differs; data does not auto-transfer on Android.
- Headless native viewport safe-area discovery not testable. Simulated safe rect tests only the coordinate math; cutouts/actual physical touches and FPS on Honor 200 Pro remain open. Collision checks may add runtime cost in large projectile volleys; only target-device profiling can settle.

## ENV13 (technical viewport scope)
|Stage|Status and evidence|
|---|---|
|1 Procedural Modelling|N/A, original 2D assets and architecture unchanged|
|2 Hydraulic Erosion|N/A, no terrain editing; widened field capture covers original river and bridge|
|3 Instanced Foliage|DEFERRED physical performance; existing 2D foliage visible in actual viewport, no art changes|
|4 PBR Materials|N/A 2D pixel textures; no texture change|
|5 Surface Imperfections|N/A unchanged artwork; 995 PNG hashes match|
|6 Golden Hour Lighting|N/A inherited art, no light change; existing field capture retains atmospheric colors|
|7 Global Illumination|N/A original 2D renderer, no physically based global illumination|
|8 Ambient Occlusion|N/A existing 2D shadow equivalent not altered; screenshot visible, no full lighting review|
|9 Subsurface Scattering|N/A original pixel art|
|10 Fresnel Reflections|N/A unchanged water assets|
|11 Volumetric Light|N/A unchanged 2D atmosphere masks|
|12 Wind Animation|DEFERRED physical motion test; no changes to original art/animation in independent snapshot|
|13 Aerial Perspective|N/A unchanged palette/scene art; true expanded software viewport captures preserve view|
