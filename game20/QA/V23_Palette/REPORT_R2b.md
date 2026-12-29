# V23-Pilot R2b palette correction (headless asset QA)
The first shared 44-color R1 mapping passed unit structure but was REJECTED visually in actual stage2 captures (gray/pale materials, boundary contrast, muted scarf); do not call R1 accepted. R1 source, logs, output retained separately in rejected_v1; R2 intermediate preview showed pink deck/timber, preserved before refinement. R2b does not alter any old PNG or source geometry; current native PNGs in art/v23_palette_r2b only. Source QA captures here are not full engine scene or physical phone.

Original 44 shared swatches revised collaboratively with terrain: saturated foliage stays within five green tones instead of leaking into slate/earth; red roof pixels constrain to warm red ramp; blue hues retain water/slate and actor blue, gold hues retain warm color; dark edges use shared ink. Deck and lower facade/bark have separate wooden profile when reddish brown could become roof color. This is a simple local row mask for source assets (house lower >=51%, trees lower >=70%), not a hand-authored material map. Source silhouette and alpha unaffected. For deliberate art-grade result, manual semantic masks/hand pixel cleanup can replace this conservative shortcut if real engine review finds a visible profile boundary.

Measured environmental max saturation .475904; actor accents red .673/blue .665 allowed. 12/12 original alpha/size and palette/cache integrity on selected native source samples; 10/10 imported R2b static pre-bakes exact visible RGBA versus dynamic, plus source modification rejected. R2b path is explicitly named so old v1 or R2 generated textures cannot satisfy cache. Existing six-region flag integration by root, no gameplay code touched here.

Hue retention on corresponding old native output saturated colored pixels (old S>0.28, V>0.25 and hue family mask; new slightly wider family mask for perceptual variation):
- Crown0 green 1,800/1,802 (99.9% vs R1 78.3%); avg saturation R1 .315 → R2b .414.
- Upper 51% house2 red 3,224/3,224; avg S R1 .375 → R2b .453.
- Warrior red 137/137; avg S R1 .404 → R2b .473; max .673. Mage blue 59/61; max .665. These are color pixel stats on native sprite samples, not an anatomy or animation claim.
- Autumn crown red 2,356/2,356; avg S .442, max .476.

Latest mixed-load headless imported CPU prepare (dynamic→prebake): halls 404456→13640us, 288789→74794us, 249314→19832us; inn 132932→3538us, others ~18–44ms→1.6–4ms. Some hall loads still exceed 16.67ms; no 60FPS claim, Honor 200 Pro AÇIK/TEST EDİLMEDİ. Preload/import in prior transition could hide residual I/O; measure on device before acceptance. R1/R2 logs and visual captures retained outside candidate.

Metrics use opaque-or-visible native sprites; RGB distinct count, adjacent horizontal both visible change ratio, Rec709 lum, HSV saturation and per-channel mod8. Not substitute for actual entire frame statistics.

|Asset|Renk OFF→ON|Yatay değişim %|Ortalama Y 0–255|Ort HSV S|max S ON|Mod8 %|
|---|---:|---:|---:|---:|---:|---:|
|crown0|1530→28|97.8→50.0|92.1→98.8|0.829→0.354|0.476|100.0→0.0|
|crown1|1292→22|97.8→50.7|88.0→112.2|0.886→0.418|0.476|100.0→0.0|
|forestFern0|6→5|54.0→43.3|105.1→102.3|0.521→0.391|0.417|0.0→0.0|
|heroAttack0_f0|224→26|99.1→72.9|65.8→78.2|0.631→0.375|0.673|100.0→0.0|
|heroAttack2_f0|248→36|99.6→91.1|96.1→99.9|0.484→0.307|0.665|100.0→0.0|
|house2|2526→32|98.6→67.4|82.9→95.6|0.675→0.373|0.476|100.0→0.0|
|house3|1380→24|98.0→74.2|88.2→96.9|0.602→0.332|0.464|100.0→0.0|
|innSign|7→7|31.2→31.2|87.5→80.6|0.355→0.321|0.454|0.0→0.0|
|rootKeeper0_idle|10→8|44.8→44.8|70.1→76.3|0.435→0.298|0.454|0.0→0.0|
|tree5|1474→38|99.1→75.0|103.9→110.0|0.606→0.352|0.476|100.0→0.0|
|tree6|315→24|97.7→70.6|82.3→96.9|0.819→0.394|0.476|100.0→0.0|
|vaultHall1_2|1938→23|20.0→13.8|57.5→58.9|0.201→0.269|0.476|0.6→0.0|
