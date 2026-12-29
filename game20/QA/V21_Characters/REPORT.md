# Çanardı V21 – karakter / sıradan düşman kontrast pilotu
**Temel:** Canardi_V20_C_Godot.zip SHA256 bb62266f684b2d6281ad4ab115807e0225d2cf2f873ae6bfd9251c3c61364e2b (frozen). Godot 4.8 GL Compatibility, Android yatay, ayrı yerel checkout. Sadece mevcut World.gd render yardımcı fonksiyonu + hero ve iki düşman çizim çağrısı. Mevcut Çanardı/Koru pilot dikdörtgenleri ve Kök Labirenti ID1; guardian elite dalı önceki C görselinde, vault ekibi ayrı yeni guardian çalışır. NPC/usta/çocuk/atmosfer değişmedi. Other region c_character_pilot() false → unchanged c_actor_put() behavior.
 
**Uygulama:** V20-C'deki mevcut 52 dünya px vücut boyu, kılıç pozu, hareket kareleri, ekipman rengi ve temas noktası değişmeden tutulur. Native 2×2 gridde bir hücre (2 logical px) koyu navy kontur, sadece mevcut opak silüetin 4 komşuluğu; alt boşluk eklenmez, ayak zeminden kaymaz. Aynı renk ailesinden seçici iç kontrast (üst/aydınlık kenar ve doygun renkler), dışarı taşan glow/bulanıklık yok. Tek cache key per frame+size+orientation; source art byte-for-byte aynı, fizik, çarpışma, HUD/HP, VFX anchor, hasar, kayıt ve ödül değişmedi. İlk deneme eski soluk iç kenar ışığına göre daha koyu görünüyordu; ikinci sürüm iç kenar ışığı 24/16 ve doygun vurgular korunarak tamamlandı. Sprite model redesign değil: approved assets preserved.
 
**Ölçü:** Both 1152×648 and 1440×648 actual same-camera proof. Sword player opaque body a0 42×52→46×54 incl 2px outer contour; ranger hero0 34×52→38×54; mage hero8 38×52→42×54. Original pixels/footprint retained; added pixels only connected cardinal outline. Ordinary wolf a8 56×42→60×44; bat a10 84×42→88×44. Body sizing not altered. In village actual changed bbox 46×54, 928 pixels each screen ratio. Forest at same location 2996 pixels changed day and night; scope outside (6300,500) exact RGBA/RGB decoded match (both ratios). No other art files added/overwritten. 
   
**Oynanış testi:** exact same probe with fixed fixtures and actual touchscreen joystick/attack input before and after, each of 3 classes moved 3.13330078125 logical units per selected step and swing 0.32, unchanged. 11 actual built-in Godot software raster frames per aspect (village, forest day/night, 3 class idle, 3 class attacks, vault1 ordinary enemies, outside) before + after, all GRID_TEST=0. 44 total frames, 4 exit0. contrast_contract_v21.gd: both ratios exit0, 116 texture variants, 37,362 original opaque cells preserved and 12,248 cardinal connected outline cells added per run. No unavailable frame entries. Both native viewport sizes verified. Probe --grid-check actual renderer not manufactured; captures use existing project's Godot Image recorder which shares drawing positions/texture pipeline, **not native GPU / phone**. Evidence full screenshots and 2× close-up crops clearly labeled. Exact runtime visual changes scoped at source; independent all six region QA recommended at integration. No fake 60 FPS estimate.
 
**Asset provenance:** no third-party file sourced. Existing approved project a*, w*, hero*, mob*, beast* PNGs unchanged. FreeGameAssets first-priority sourcing in parent V21 project; no third-party replacement attempted because exact prior approved player identity/animation constraints. New runtime derivative generated in v21_actor_put; no external art or reference assets.
 
## ENV13 (actor scope)
1. Procedural modelling – N/A, existing sprite poses retained, no new topology, exact source alpha invariant.
2. Hydraulic erosion – N/A, no terrain edits.
3. Instanced foliage – DEFERRED, separate world team (no change).
4. PBR – N/A, existing baked 2D sprites, no PBR.
5. Surface imperfections – PASS scoped, actual same-camera class cloth/metal highlights remain distinct; no new surface material.
6. Golden hour – DEFERRED golden-hour specialist check; day+night actual separation, no new light.
7. GI – N/A no GI change.
8. AO – PASS scoped, existing foot shadow/pivot unchanged, actual images, cardinal outline not disconnected halo; contour deliberately stylized, not physics AO.
9. SSS – N/A no SSS, selective baked interior edge light only.
10. Fresnel – N/A no reflections changed.
11. Volumetric – N/A no volumetrics.
12. Wind – DEFERRED environment team; actor move/attack step and actual attack still tested, no physical animated video or wind metric.
13. Aerial perspective – DEFERRED no new atmosphere; same-camera source contrast, full world depth/device acceptance remains open.
 
**Not verified:** Android/GL native phone display, FPS, thermal or human play acceptance; no added motion tracking video or gameplay damage tests in isolated art branch (integrator runs contract). Three classes existing identity, same visual silhouette plus outline; no claim of reference game parity. User asked same source visuals only, not all-region changes.
