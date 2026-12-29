# V23-Pilot palette unit QA — isolated source
- Old default V22 Painter path unchanged when pilot=false; --art-v23-off forces off.
- Original 44 swatches, environment first 41 ≤ .45912 HSV saturation. Accent indices 41–43 actor-only. Weighted OKLab nearest, deterministic 5-bit lookup of representative bins (only memo acceleration; output always exact swatch), existing alpha gates for legacy baked art; raw native labels, keeper, room and furnishings keep source alpha.
- Existing 2×2 GRID/pivot logic unchanged. Opaque interior singleton noise: 3+ matching cardinal neighbours, same band or unanimous 4, limited perceived distance, no outline or alpha edge alteration. Existing character identity/equipment contrast is an integrated visual acceptance task.
- Static offline pre-bakes use source image SHA256 + exact key/dimensions; ResourceLoader.exists; stale/missing/mismatch dynamically recomputed. 10 fixed imported textures validated headless, exact visible RGBA matches dynamic route and stale-source rejection; transparent RGB bytes may differ because importer fixes alpha border. All old PNG remain byte-identical; new pre-bakes under art/v23_palette (304K). QA scripts/logs excluded by existing QA/*.
- Raw unit samples use Image.load_from_file then Godot texture native rendering; alpha and palette 10/10. Offline native pixels (not scene screenshot). 2×2 block invariant trivially preserved if nearest-expanded; independent real engine frame measurement still required. All visible alpha>0 counted, horizontal transitions only adjacent both alpha>0, lum Rec.709 0-255, HSV S, mod8 all RGB channels %8==0 or 255.
- Headless CPU measured prepared/us vs dynamic/us per exact imported source (check_prebakes.log): hall0 18098 vs449612, hall1 38341 vs271725, hall2 7373 vs261338; innFloor 3724 vs153251; houses/bridge 1508–3825 vs19375–62316. Timing not native FPS and not mobile. First manually unit test baseline had failed because raw RGB before compared to RGBA; corrected test normalizes format; no production change. Initial XDG write warnings corrected with isolated XDG dirs.
- Generation recipe: run godot --headless --path <project> --script res://QA/V23_Palette/prebake.gd with OUT pointing to a separate folder; script bypasses pre-bake; manifest JSON contains source/pixel SHA. Verify sources and update PREBAKED_SOURCE keys if new approved art; never overwrite originals.
- Scope: Painter calls virtual art_v23_at(world_anchor) for opted-in art only; World override and actor/reaction/rail-specific handling by integrator. All six other regions stay OFF by geometry guard. The assignment does not add or alter physical collision, save, combat, HUD or world state.

|Asset|Renk OFF→ON|Yatay değişim %|Ortalama Y 0–255|Ort HSV S|max S ON|Mod8 %|
|---|---:|---:|---:|---:|---:|---:|
|crown0|1530→30|97.8→57.9|92.1→99.2|0.829→0.291|0.459|100.0→0.0|
|forestFern0|6→5|54.0→43.3|105.1→105.3|0.521→0.310|0.331|0.0→0.0|
|heroAttack0_f0|224→27|99.1→79.2|65.8→78.6|0.631→0.320|0.657|100.0→0.0|
|house2|2526→32|98.6→70.1|82.9→95.8|0.675→0.343|0.459|100.0→0.0|
|house3|1380→27|98.0→72.0|88.2→95.4|0.602→0.341|0.459|100.0→0.0|
|innSign|7→7|31.2→31.2|87.5→87.5|0.355→0.278|0.402|0.0→0.0|
|rootKeeper0_idle|10→9|44.8→44.8|70.1→75.8|0.435→0.271|0.627|0.0→0.0|
|tree5|1474→41|99.1→77.3|103.9→109.5|0.606→0.311|0.459|100.0→0.0|
|tree6|315→24|97.7→74.6|82.3→98.9|0.819→0.325|0.459|100.0→0.0|
|vaultHall1_2|1938→23|20.0→14.0|57.5→58.7|0.201→0.222|0.459|0.6→0.0|
