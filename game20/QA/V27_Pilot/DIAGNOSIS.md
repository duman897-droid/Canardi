# V27-Pilot – değiştirmeden önce V26 teşhisi
Arşiv SHA256: 4e488718861c65fced6d2bb0c582a72ec94ae653b9cfc4cda16d0c4412d74de2.
- ArtPilot.gd 4–17, 79–122, 124–149, 151–216: tek 44 renk, profil materyal maskesi ve Oklab; parlak emissive için ayrı yol yok. Aynı mat renkler pencere/alev/orman kristalinde kaybolabiliyor. 228–238: hash doğrulamalı ön pişmiş yerel doku.
- Painter.gd 139–157 yerel V26 native art alfa kontrolü, 159–222 baked/HUD hariç remap ve cache, 258–262 A/B zinciri, 307–355 put scope ve nearest GRID.
- Frontier.gd 43–114 habitat/terrain anahtarları, 606–625 önbellek/konum, 629–641 köprü ayak dalgası, 642–668 yerel terrain ve ayrı 102 çizgi animasyonu; 669–672 değişmeyecek köprü ritmi/konumu.
- Land.gd 242–278 bitki/yalnız taç sönüm, 280–302 R3 çeşme akış, 316–320 144x152 ve fade, 353–376 yapı gölge/ışık; 386–399 yağmur ve maske.
- World.gd 735–783 Diken uyarı/pose, 797–814 pilot scope, 833–845 actor görsel h, 889–979 hero native kontur ve mevcut kumaş, 1031–1072 staff gem/kıvılcım; 1093–1120 boss visual, 1187–1204 üst sol cast shadow/uyarı, 1253–1255 actual keeper draw; 2680–2736 local lights/dusk/night. WorldCombat.gd 532–581 cache/flash ve 814–856 VFX. WorldHUD.gd 234+ mevcut uyarıda plaka sönüm.
- V26 actual raw frames square/bridge/forest day, no new edit has been performed. Outcome from user independently audited crops is separate from our full-frame measurement.
- V27 A/B default ON; --art-v27-off V26 and --art-v23-off historical V22D rendering. Native Android FPS remains untested.
