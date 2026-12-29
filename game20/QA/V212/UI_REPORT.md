# Independent Çanardı V21.1 → V21.2 UI / visual audit
Baseline exact V21.1 isolated copy; no real user save accessed. Godot 4.8, GL project, synthetic fresh XDG; Image/software-rendered actual World display on SubViewport 1152×648 (16:9) and 1440×648 (20:9). No Honor 200 Pro native FPS, native cutout safe insets, vibration or audio playback tested. All interactive state tests invoke actual InputEventScreenTouch except Android back handler invoked directly; content/location fixtures (15 synthetic items, travel cleared camp, city teleport edges) used only to avoid grinding. 
- Baseline smoke 56/56 per ratio, 112 total (proof16/test.log, proof20/test.log): fresh origin/mage/intro skip, bag open/empty, 15-items paging, lock protection, double-confirm sale, equip, mastery, skill tree, map marker, journal, ledger all tabs, back/settings/controls left handed, paid caravan with currency delta. City screenshots cover all seven CITIES; each exact center valid. No script errors.
- Confirmed atlas readability: discovery Sazliman, Yeşilhisar and Güneşhan titles collided with landmark sprites; on default map Buz Tacı and Şafak Hisarı collided with raid level icons. Targeted source hunks `atlas.patch` (World.gd exact atlas_discovery method), `atlas_main.patch` (WorldHUD.gd atlas labels only). World/map hit positions unchanged. Before proof16/20/{map,discovery_map}.png, after final_main16/20/{map,discovery_map}.png.
- Final map regression 14/14 each ratio: normal minimap open, both marker types (Buz Tacı city and adjacent raid), discovery toggle, exact Kök Labirenti world coordinate (9010,-910), close. Actual frames show distinct readable labels. 
- City progression warning: all six PLACES are six settlement centers, intentional warden spawns on each before seals. Actual explore & combat ticks with fresh selected class, synthetic q=5: each spawn one warden; 37/52/59/41/59/66 damage after three seconds stationary (city_proof2/test.log), Buz_Taci_warden_*.png. Do NOT globally suppress city combat without relocating the existing seal loop. Distinct post-clear issue: with synthetic six seals completed, real generated ranged foes can hit valid inside-city edge at Yeşilhisar (58 HP), Sazliman (98 HP), Külkemer (104 HP) over four seconds; no roam entered actual city footprint in this sample. Recommend post-clear city safety only, preserve pre-clear wardens. Root coordinating independently.
- Left-handed UI looked good in actual screenshots; central hero remains visible. Other city layouts were highly repetitive despite region color changes. Prior nonpilot art scope preserved; independent visual parity not established. 
- Software view minimap background appeared stale when jumping between cities: Painter uses dynamic ImageTexture.update in renderer; null/headless behavior may be causative. No native proof; not claimed a confirmed device bug.

## ENV13 visual review (ordered; UI audit only)
| Stage | Status | Evidence / scene | Next action or risk |
|---|---|---|---|
|1 Procedural Modelling|DEFERRED|Actual seven city screenshots + village; repeated plaza templates outside pilot. No whole map topology check by this auditor.|Root/road agents inspect routes, untouched art.|
|2 Hydraulic Erosion|DEFERRED|Village and bridge actual screenshots; stylized 2D water/terrain, not physical erosion.|Separate road/water/bridge checks.|
|3 Instanced Foliage|DEFERRED|Visible biome sprite variation; no native draw-call/density budget.|Native perf measurement.|
|4 PBR Materials|N/A|2D authored sprite color, no real PBR requested.|Preserve baked texture aesthetic.|
|5 Surface Imperfections|DEFERRED|Town stone/roof detail visible; broad repetitive dirt surfaces in remote centers.|Future scoped biome art pilot.|
|6 Golden Hour Lighting|DEFERRED|Daylighting frames at synthetic midday only.|Matched dusk/night.|
|7 Global Illumination|N/A|2D art-directed light, no physically based GI requested.|Avoid true GI claim.|
|8 Ambient Occlusion|DEFERRED|Contact shading in town, no comparative inspection across all biomes.|Actual movement and contact tests.|
|9 Subsurface Scattering|N/A|2D foliage authored color ramps, no native SSS.|No such renderer claim.|
|10 Fresnel Reflections|DEFERRED|Visible river in town but no moving water/reflection capture.|Actual movement capture.|
|11 Volumetric Light|DEFERRED|No native volumetric check.|Test night readability and overdraw.|
|12 Wind Animation|DEFERRED|Only static UI/scene captures; no motion film in this audit.|Actual video needed.|
|13 Aerial Perspective|DEFERRED|2D depth and occlusion apparent; no matched camera travel visual pass.|Native travel capture.|
Scope: UI and actual game inputs only; no claim of art acceptance, whole-world visual pass, physical device or final release.
