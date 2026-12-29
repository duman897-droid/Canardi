# Çanardı V21.1 — Render-only Gökçay bridge correction
Baseline exact V21 Godot archive SHA256 cce7251d468d551e4eb1d06c2fc612e6548b3bc742189458ae783e14da4db600.
User physical report: “Köprüden geçişte adam köprünün içinden yürüyor.”

**Confirmed** from actual source and matched real Godot software engine frames. Old Land.gd cropped lower 49% of the full house3 sprite and declared it foreground rail. That crop includes visible deck boards. World.gd sorted it in front of actors on all bridge trajectories and redrew the planks (logical relative y≈0 through +60); at legal bridge y=+12 the old foreground obscures the moving mage's legs/feet. The accurate deck is already drawn in Frontier.gd.ground before the actor pass.

**Fix:** house3Rail.png is an exact original asset pixel subset (not newly sourced or repainted): transparent mask isolates nearest rope and posts, omits deck/back rail/understructure. In Land.gd the existing baked 268×120 ground bridge is partitioned into a cached, native 134×60 foreground alpha mask; retained pixel color is byte-identical to baked bridge, no double LANCZOS bake. World.gd uses front y-sort pivot crossing y+22, foreground anchor crossing y+60 matching full bridge ground draw. Deck always remains below actors, near rail alone may obscure lower bodies where genuinely in front. No movement, collision, bridge positions, water, traffic, progression, save, quest, stats, camera or non-bridge asset changes. Six bridge instances receive only shared render fix. All previous PNG assets byte-identical; one new source mask; no deleted file. Mobile cost one small native 134×60 cached texture, runtime actor pass same draw count; physical memory/FPS not measured.

## Proof
- Actual 16:9 (1152×648) and 20:9 (1440×648), fixed day time and state. Real movement via engine InputEventScreenTouch/InputEventScreenDrag; uses normal game movement/valid() and player camera tracking. For each of six bridge sites: center eastward and y+12 westward. Additional central village crossing y+12 eastward captured at three actual progression positions. QA-only invulnerability prevents remote combat from interrupting crossing; at screenshots only, blink suppressed/restored, normal daytime clock phase keeps moving cart away from bridge. These fixture controls do not modify production gameplay. No user data used.
- Old 82/82 per ratio; candidate 90/90 per ratio. All four exact path hashes equal 8607a39f58536a4dc694bbfc72d7aabd358c10b228ab17087b9cde64e4626cea, 13 traversals each. Each crossing 83 normal input ticks with 62 river ticks, movement remains valid and non-bridge water y+40 blocked. Native bridge mask 1320 of 8040 pixels, exact RGBA subset; six representative walkable deck gaps transparent in foreground (formerly deck crop drew). All world grid checks zero, no SCRIPT ERROR; all previous path/physical simulation unchanged.
- Supplemental ordinary gameplay regressions: collision 20/20, path graph/hybrid/loadout matrix, 29 travel stops/economic fee 758, harvest/cargo/ledger one-time all passed. Raw logs stored; preliminary fixture screenshot run retained, rejected as visual proof because natural cart overlap and invulnerability blink masked hero, then rerun as specified above.
- Comparison PNG outside source pack Canardi_V211_Kopru_16x9.png, Canardi_V211_Kopru_20x9.png composed only from actual raw captures, lower three nearest-neighbor crop sequences, no synthetic content. Engine headless software drawing is not Honor 200 Pro physical validation. Independent root hero-size fix separate; this test isolates only bridge render.

## ENV13 scoped bridge audit
1 Procedural modelling PASS scoped exact existing bridge assembly split, same all-six traversable centers and physical trace.
2 Hydraulic erosion N/A existing river unchanged, exact blocked-water/crossing proof.
3 Instanced foliage N/A bridge only, previous foliage unchanged.
4 PBR N/A original 2D pixel wood, no simulated PBR.
5 Surface imperfections PASS existing baked wood pixel colors exactly reused.
6 Golden hour DEFERRED, daytime matched only.
7 GI N/A 2D retained lighting.
8 Ambient occlusion PASS scoped, deck/feet/foreground layering visible in real game captures; same contact shadows.
9 SSS N/A.
10 Fresnel DEFERRED existing river reflection unchanged, not retested as visual motion.
11 Volumetric N/A 2D.
12 Wind N/A wooden structure, other foliage unchanged.
13 Aerial perspective DEFERRED phone visual and performance not measured.
