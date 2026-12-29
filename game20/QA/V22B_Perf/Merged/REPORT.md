# Çanardı V22 B merge-independent verification
Read-only frozen actual A and B source copies (canardi_v22_a/integrated/game20, canardi_v22_b/integrated/game20). Non-QA production diff excluding import metadata: Frontier.gd only; 2460 art/import files byte-identical. Exact B Frontier SHA a437d82bf9bbf571622902b404dc2d54e276623449ba8dfcb1ffdb500c73e85a.

## Canonical, movement, collision and timing
- A and B both exact V21.2 canonical full-world hash cb4cb4a614a57db83fd8e4284d8f767727ea0f718bc2d2de9e5a86b54727ce1f, 1,426 sectors, 3323 den and 2545 loot drops, identical logic guide hashes.
- A eager guide texture refs present; B not present. Matching A/B nominal RGBA cache 202,736,156 ->185,456,156 B, −17,280,000 B (16.48MiB). Actual GPU allocation not measured.
- Real game() movement on A/B16:9 and B20:9: 120 crossings and 3600 movement steps per run; 0 failures; all active state hashes match a16c0ce2ab564c5d37bac11bb04e3363e82bf074895abec4be460f1bd1599130 (also V21.2). B both ratios: all 240 crossings fully prewarmed, max pending5, none fell back during normal walk.
- Linux headless timing (concurrent load not controlled): A16:9 median22.335ms,max70.203ms, warm median .949ms; B16:9 median3.392ms,max24.150ms, warm median1.230ms; B20:9 median2.638ms,max12.168ms, warm median .907ms. 60FPS physical phone not established.
- B fallback each ratio 546 checks, 8 genuine diagonal dashes, 4 teleports, identical active collision/projectile results before/after speculative state, all 21 landmarks/29 stops valid, failures 0.
- All five logic processes returned exit0/no script errors; scripts in B QA/V22B_Perf. Separate source version and previous logs preserved; no user save used.

## Matched actual engine software frames
A vs B real Godot software engine camera, identical actual player/HUD/time fixture: eight RGBA-byte-identical frames (village and forest, day and night, 1152×648 and 1440×648). All four capture processes exit0. See frame_compare.log and captures/. No assertion of actual GPU rendering or physical phone FPS.

**GO for the specified merged B technical scope.** No behavioral/visual/collision/progression mismatch from A detected in these audited paths. Does not establish final release quality, reference parity, memory pressure/thermal/audio/native phone performance.
