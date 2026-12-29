# Çanardı V26 pilot – wood native material pass
Scope: exact V25 source under integrated/game20 read-only. No engine/project modifications, no collision, size/pivot, water, rail-mask or gameplay changes. Existing actual V25 1440×648 day frame inspected (`V25_bridge_day_actual_engine_crop.png`). Source A/B is 2× exact native pitch and 6×/12× inspection, **not a V26 engine frame**.
## Bridge
- Actual key `house3` from Frontier.gd put at a+Vector2(0,60), height120, width267→grid268. Existing V23 native prebake `art/v23_palette_r2b/house3_268x120.png` is134×60. Preserve original raw `house3.png` (544×250), existing front-post mask `house3Rail.png` (544×250) and exact native alpha, all 4900 nontransparent pixels unchanged. New candidate changes 1447 opaque RGB pixels; only 25 of1320 actual nearest-mask front-post/rope RGB pixels changed and exact front-layer alpha same. Main original bridge posts, braces, rails and lamps retained. Clearer varied 5–8 pixel plank spacing, restrained grain wear and nail joins, warmer wood bands. First overly flat retouch was rejected and not admission candidate.
- Candidate `house3_268x120_v26_native.png`, SHA256 41d8d9d8bc0ae94d196abee4e3553428bd6b283d77f506f149ac4bfeebeca72f. Native base RGBA SHA aa0531a4a8235ddb5fe915c3113884f95640f166aa0803d8557364c0389ae950; candidate RGBA 0e44e43f9e70df0cd7af1741c2aca01b30fd070b9e41b43a214b8664f652bdd0. Witness front alpha identical after existing source mask nearest resize threshold102; actual runtime uses Godot's existing resize, not the witness PNG. NEVER replace mask or put full bridge over hero.
## Fence
- Actual key `tree6`, raw 401×193, normal pilot placement height32 implies width66, native33×16. Exact V25 engine exported `tree6_66x32_v25_native.png` (not guessed). All alpha byte-identical 388 nontransparent pixels, preserving grass and feet/contact. 349 visible RGB changes; source 23→14 visible palette colors. Warm top rim and underside, square timber posts, worn small rails and dark join accents instead of pink roof tint.
- Candidate `tree6_66x32_v26_native.png`, SHA74ec70c87685d6890fae695076f3e8e3807282663a56f8c188af2beadae71ebd. Native base RGBA SHA74fa52ac2a9af6c41040f3e9d04d0963cba0195400bcfc090123ee14401b0df3; candidate rgba90356f91084fb8fe5a631d5d83af269477845a6af4328a30501b2c1ed5348c7e.
## Hook recommendation
Add optional V26 guard only when pilot true and exact key/dims; path `res://art/v26_manual/{candidate}`. Candidate size and bytewise exact alpha relative to actual base mandatory; failure fallback original. For bridge native apply in baked after verified V23 prebake, before cache return; build_v23_rail must derive front mask from same new baked source and existing raw mask. Legacy OFF uses original baked deck/rail. Fence apply to native runtime remap after verified baseline texture at key tree6_66x32, regional gate existing art_v23_asset_at; city/different dimensions untouched (no broad raw sprite replacing). Only new two PNGs, cache once, no per-frame draw or texture budget growth. Main integration owned by root.
## ENV13 audit (in sequence — all changes source only, real verification pending)
1. Procedural modelling: existing exact shape/colliders/pivot unaffected; engine bridge/road route regression pending.
2. Hydraulic erosion: existing water under bridge untouched; actual crossing/day-night A/B pending.
3. Instanced foliage: fence existing grounded moss untouched; foliage density unchanged; no new draws.
4. PBR materials: 2D original limited palette authored warm wood planes (not physical PBR); source candidate inspected; runtime exposure/day-night check pending.
5. Surface imperfections: source controlled plank seams, grain rhythm and nails; reject over-regular flat first attempt, inspect actual bridge camera.
6. Golden hour: unchanged; actual day/night review pending.
7. GI: existing authored 2D light untouched; no 3D claim, verify exposure at game scale.
8. AO: old underside, post/contact geometry retained; source visible exact alpha; actor leg/rail layer actual validation pending.
9. SSS: N/A opaque timber; no new effect.
10. Fresnel: existing water reflections untouched; actual frame verify no new spills.
11. Volumetric: existing atmosphere unaffected; no new shader or overdraw.
12. Wind: fence/bridge rigid, existing nearby trees unchanged; real movement QA pending.
13. Aerial perspective: existing camera/time and ambient layers unchanged; actual game-scale comparison pending.
Not visual release acceptance; no APK/device/FPS claim.
