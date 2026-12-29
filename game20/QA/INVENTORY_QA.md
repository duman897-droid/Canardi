# Çanardı V13 — HEYBE / PoE2-inspired original inventory
Scope: V12 isolated source; changes only pack_draw, pack_tap, closely scoped UI geometry helpers, page size 8→12. Existing actual slots (Silah, Zırh, Tılsım), items, affix formulas, sale value, bonuses, inventory list, lock flags, inventory semantics, save/reward code and item art unchanged. One item uses one slot; no brand asset copies or invented equipment/affixes. No new asset required; original project artwork retained. Sort, lock, equip, sell and close centers retained for inherited input tests. 6×2 grid cell touch geometry matches rendering; next/previous separate from item cells.
The selected and currently equipped item show actual grade, item level (selected, equipped row), power and signed stat change, plus current and replacement figures. Rarity border uses actual INK[]; locked gear has an original code-rendered padlock; equipped/empty slot icons are inherited. Page count accurately reports visible items and inactive arrows are inert.

## Executed tests
- Godot 4.8 Linux headless, original V12 and isolated candidate --uitest, same test: both PASS MOBILE_HUD_SPEECH_JOURNAL_PACK_COOLDOWN_OK. Actual software-rendered logical 1152×648 frame images (evidence/before/ui215.png, after/ui215.png, before/after/ui272.png) show same fixture. Device screen scaling and actual GPU performance NOT tested.
- Separate inventory_probe.gd, fixture script explicitly not integrated into World.gd or shipped: Godot headless software render, actual InputEventScreenTouch path via press_test, 83 checks PASS. All 27 occupied/9 empty grid cells, three pages, boundaries, lock/unlock sale prohibition, equipment swap retaining lock, two-tap confirmed sale amount once, cancellation on new selection, descending power sort, close, and empty bag operations. Probe screenshots use synthetic item fixtures and do not claim live user inventory.
- Existing --survey regression not yet run on this isolated inventory candidate; root will run full check after integration. No mobile/hardware/phone acceptance claims.

## ENV13 scoped audit in mandatory order
| Stage | Result | Implementation/evidence, risk |
|---|---|---|
|1 Procedural Modelling|N/A|2D interface geometry only; no map mesh, changes or collision. Grid slot rectangles checked; actual UI frames.|
|2 Hydraulic Erosion|N/A|No terrain/water edits.|
|3 Instanced Foliage|N/A|No foliage edits.|
|4 PBR Materials|N/A|Opaque existing 2D sprites; no new PBR.|
|5 Surface Imperfections|DEFERRED|Existing pixel frame edges, gold/cyan border detail; meaningful UI readability reviewed in actual software frame; native/mobile still open.|
|6 Golden Hour|N/A|HUD independent of day cycle. World lighting unchanged.|
|7 Global Illumination|N/A|2D HUD unlit.|
|8 Ambient Occlusion|N/A|Existing pixel bevel panels and separation; no physical AO or world contact changes.|
|9 Subsurface Scattering|N/A|Opaque UI panels.|
|10 Fresnel Reflections|N/A|No new physical surface.|
|11 Volumetric Light|N/A|No world shader/particles changes.|
|12 Wind Animation|N/A|No motion changes.|
|13 Aerial Perspective|DEFERRED|Overlay contrast/readability on software gameplay frame verified; actual Android/native GPU awaits.|
No new gameplay/reward/save behavior by design. Original last full source unaffected. Preserve QA probe separately; root must rerun integrated regression after other specialists' changes.
