# V22A – Ortak aktör ölçeği (izole yama)
Baseline: exact V21.2 integrated game20, World.gd SHA256 742edf68b81433ec1df6aba63f9b74576cea4a07b84a5ea5aeb062b74c355657. Candidate World.gd SHA256 a186d805e2eccf60b13ab85c1eeb34932936c0ca56c3704c3a373c933adc3e37. Other production files byte-identical (recursive diff excluding .godot and newly authored QA folder); no asset, save, collision, portal, camera, reward or terrain modifications.
 
* Hero body now 52 logical pixels everywhere, the previously approved local scale. Existing native 2×2 outline, palette, source sprite, pivot and hand offsets become constant; no geographical switch in actor render. Compatibility predicate used solely by actor/HUD functions (all call sites reviewed); pilot_world_area() remains unchanged.
* Adult NPCs 48–52 dependent on old visual stature, masters 52; vendors/keepers/carriers use same range; children remain visibly smaller at 34. Wildlife and pets retain original size. Existing ordinary enemy size increase *1.23 (2×2 snapped) now global; champions with h≥65 unchanged, Root Keeper's labels/shadow use its actual 82px source. Enemy display bar width/label integration owned by combat agent, not edited here. Hero existing bar 44×8, height offset69 now constant.
* Existing actor-specific shadow size follows visual body size and foot anchor. Props/camera/hitbox unaffected. No new art or cached source mutation. Larger sprites may raise cache cost; physical benchmark not attempted.

## Real Godot 4.8 software rendering / movement
- Baseline 16:9 and 20:9, 67/67 each, 585 normal World.game movement ticks each. Size pop reproduced: three boundary routes (village south/north, forest east) min36/max52; bridge alone stayed52. Cities36, one scoped vault52, other six36. Existing historical assertions/logs retained untouched.
- Candidate both aspect ratios 108/108 each, 585 normal movement ticks each; 18 locations all actual drawn hero body52, all frame grids zero; total 72 matched before/after engine PNGs (36 baseline +36 candidate).
- Additional same-candidate joystick_probe.gd 108/108 each aspect: 18 routes use actual InputEventScreenTouch start, InputEventScreenDrag direction/60-scaled pixels and release; movement uses the exact _process stick_pos-fed World.game(dt..) path, 585 ticks, no visual height pop. No physical phone or FPS claim. Logs no SCRIPT ERROR/ERROR.
- Seven vault routes use actual enter_room() and player movement within entry room. Cities and exterior paths use disposable setup, then continuous movement. Captures deterministic same location + camera + time + role each side; test seed disables encounters, so no combat proof. Child/NPC role sizes, hero and large/small enemy helper contract validated. Full integrated attack/reward/save regression root responsibility.
- Door/scale caveat: city0 actual house door ~40–44 visible logical px against 52 sprite canvas; small facade doors remain asset proportion concern. Actor-only work does not relocate/resize houses or change gates. Vault entrance visually generous at124 and route clears; no physical collision widening. Central mentor overlap (city0 fixture) is separate placement issue. No urban design completion claim.
- Evidence: before16, before20, after16, after20 full PNGs; six preview JPG sheets. Candidate here standalone scale patch, not integrated directional/combat/lighting/HUD work; root must re-test merged.

## ENV13 ordered scoped review
1. Procedural modelling – PASS unchanged 2D geometry/movement.
2. Hydraulic erosion – N/A, 2D actor-only task.
3. Instanced foliage – DEFERRED unmodified, no dynamic acceptance.
4. PBR materials – N/A 3D; existing pixel colors retained.
5. Surface imperfections – PASS actor source/2×2 clustered edges (18 actual locations each aspect), terrain materials untouched.
6. Golden hour – DEFERRED; captures 10:05.
7. Global illumination – N/A true 3D; existing 2D lighting not revalidated.
8. Ambient occlusion – PASS visible actor contact shadows, foot pivot retained (city0/vault1); scene AO unchanged.
9. Subsurface scattering – N/A 2D pixel sprites.
10. Fresnel reflection – DEFERRED river untouched.
11. Volumetric light – DEFERRED untouched.
12. Wind animation – DEFERRED untouched, no nature motion capture.
13. Aerial perspective – DEFERRED unchanged, not verified.
Physical Honor200 Pro 60 FPS, cache peak and appearance are unverified.
