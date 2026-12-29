# Çanardı V23-Pilot — Antigravity bulguları / teknik sanat revizyonu
29.12.2026 | Godot 4.8 GL Compatibility | Yalnız kaynak, APK ÜRETİLMEDİ.

**Durum:** Üç pilot alan için doğrulanmış, geri alınabilir geliştirme adayı. Xaliora ile eşit sanat kalitesi veya nihai oyun kabulü değildir. Honor 200 Pro fiziksel cihaz, 60 FPS, ısınma ve native GPU: **AÇIK / TEST EDİLMEDİ**. Görüntüler gerçek Godot World.display() yazılım-Image çıktısı, kayıpsız PNG; konsept değil.

## 1. Kod teşhisi
Ayrıntılı dosya ve V22-D satır aralıkları: QA/V23_DIAGNOSIS.md. Painter.gd 121–145,147–148,171–183,201–257; Frontier.gd 595–638; World.gd display 1028–1203 (_draw override yok); Land.gd 239–259; WorldHUD 9–21. Painter baked 142, World 841/881, WorldCombat 556/564 ekstra mod8 doğrulandı.
- Atkı lekesi 4×2 #B1CF57, Land.gd 254–259 t=4 j=3 (566,300); PNG değil, aktörün üzerine çizilen yaprak. 1276 kaynak PNG'de exact görünür RGB yok.
- V20C generate_pilot.py 64–67 köy maskesi suya yanlış +9,+7,+3 ekliyor; V22C make_forest.py 10–17,76–91 16px ikili guide 2px piksel ile uyuşmuyor. Tespit edilen dikiş 1200px chunk RNG sorunu değil.
- InnRoom 260–265 eski tabela 16×18 / 7 renk PNG; root_keeper World 735–749/1146, QA/V21_Vault/make_root_keeper.py 20 özgün 56×41 poz. Perspektif farkı asset çiziminde, Camera2D; kesin referans açı ölçümü yok.
- Gökçay altında t=4 küçük mavi canlı Land.atmosphere j=2 pet10 uçan kuş: world (1766,969.224), ekran anchor (562,411.224). Bu kare tilki değil. Başka bir karede tilkinin yasal ayak noktasından köpüğe sprite taşması olası; bağımsız kanıt yok, fauna hareketi/collision değiştirilmedi.

## 2. P0 A/B renk ve terrain
- art_pipeline_v23=true; Godot komut satırı: godot --path game20 -- --art-v23-off ile eski çizim. Ayrı cache key; kullanıcı kaydına yazılmaz.
- Özgün 44 renk: 8×5 çevre rampası, sıcak koyu kontur, 3 aktör vurgusu; OKLab yakınlığı, materyal aileleri ve kontrollü küçük kümeler. Env maksimum HSV S .476, aktör vurguları daha yüksek olabilir. R1 soluk/iri düz lekeli, ara R2 aşırı mikro gürültülü; elendi. Son aday daha canlı. Referans asset/palet kopyası yok.
- Meşe yeşil aile R1 %78.3→final %99.9; çatı kırmızı 3224/3224; savaşçı doygun kırmızı 137/137, büyücü mavi 59/61. İzole native doku örnekleri.
- 10 offline ön-pişirme (3 oda, han zemini, 5 bina, köprü), eski RGBA SHA ve boyut kontrolü/fallback. 17/17 palet-alfa, 10/10 görünür dinamikle exact RGBA, 4/4 etiket testi. Son izole CPU oda hazırlığı 501/441/329 ms→13.2/10.6/8.0 ms. Fiziksel FPS değildir; hareketli taç/cache maliyeti cihazda açık.
- 10 ayrı landv23 PNG, 1.394.160 native piksel değişti/0 scope dışı. 5105 yanlış su pikseli restore. Gökçay x1690→1692: farklı komşu 93/101→2/101, mutlak RGB fark 17.703→2.020. Orman 468 eski dikiş komşusundan 344 şimdi eş; x farkı 52.3→15.1, y 46.4→23.9, medyan 0. Kalan doğal tonal sınırlar tamamen sıfır değil.
- Köprü 2px temas gölgesi ve 3 aşamalı ripple, görsel bilinear yol/yağmur/bitki maskesi; collision, guide, seed, route ve loot değişmedi. Köy/orman/köprü local rect + 180/160 world framing margin; yalnız aynı köy biyomunda mevcut kadraja giren taçlara 410 world fringe (y1696 ölçüldü). Arazi maskesi daha dar; 7 uzak şehir ve diğer 6 zindan korunuyor.

## 3. Gece, VFX, HUD
- Aktörler üst-sol key light ile küçük temas ve güneydoğu gölge; night tier rim/value lift Y-sort öncesi; tam ekran blur/sharpen veya yeni pahalı shader yok. 16:9 actor-mask (1392 px) gündüz Y67.24→71.94, gece43.14→56.35, oran .6415→.7833. 20:9 gece42.40→55.89, oran .6427→.7868. Alfa alanı değişmedi.
- Full HP + at_rest overhead bar yok; dokunmatik iksir, tam candayken gerçek saldırı ve düşman AI hasarı (145→131 tick70 aynı) barı getirir. Üst sol HP korunur. NPC etiketi mesafeye bağlı .58/.85, Kilitli metni sadeleşti, kilit simgesi duruyor. Aktör üstü eski yeşil yaprak 8→0; 20:9 t=4 doğal olarak maskeye düşmüyor; ek deterministik t=464/120 kontrolü 8→0.
- Firefly pixel square; genel düşman mermisi 14×14 üç kademeli köşeli sprite, kök iğnesi ayrı. Görsel flash/fall renk modu, hasar/XP yok. Han 20×20 özgün asılı tabla, gerçek mount 512,206 40×40, eski 508,258 32×36. 1076/1076 görünür kaynak piksel exact. Taç gerçek örtüşme (811,1311) oyuncu(800,1216): 29404 üst piksel fade, 4456 taban pikseli değişmedi.

## 4. Gerçek 1152×648 ölçümleri
Tam kare HUD, transparan ışık ve kompozisyonu içerir; 44 swatch tüm ekran renk sayısı değildir. Yatay oran = farklı RGB komşuların oranı; 2×2 = dört RGB exact; Y Rec.709 ağırlıklı RGB; S HSV 0..1. Aynı kamera, koordinat ve fixture; kayıpsız PNG.

| Gerçek kare | Renk sayısı | Yatay değişim % | 2×2 blok % | Ort. Y (0–255) | Ort. HSV S |
|---|---:|---:|---:|---:|---:|
| Gökçay | 55126→29979 | 36.76→29.41 | 84.48→84.60 | 98.17→104.40 | 0.573→0.420 |
| Gökçay/gece | 47692→26174 | 36.59→29.18 | 84.56→84.67 | 67.00→70.32 | 0.500→0.381 |
| Koru ikinci kadraj | 40192→19188 | 35.62→26.45 | 86.79→86.80 | 93.44→96.48 | 0.513→0.396 |
| Koru/çatışma | 45794→19510 | 36.97→26.35 | 86.81→86.80 | 93.32→96.58 | 0.530→0.395 |
| Gölgeli Koru | 45485→19330 | 36.92→26.32 | 86.81→86.80 | 93.40→96.66 | 0.530→0.395 |
| Koru/gece | 39000→17195 | 36.05→25.55 | 86.87→86.87 | 62.19→63.95 | 0.486→0.371 |
| Yolcu Hanı | 45366→26072 | 38.77→28.60 | 86.47→86.82 | 106.25→109.10 | 0.585→0.419 |
| Kök Lab. 1 | 22102→12228 | 18.66→14.21 | 89.52→89.52 | 65.28→66.37 | 0.221→0.278 |
| Kök Lab. 2 | 24275→12730 | 19.85→14.85 | 89.49→89.49 | 61.22→62.09 | 0.291→0.279 |
| Kök Lab. 3 | 21246→12126 | 18.10→13.79 | 89.11→89.10 | 63.06→63.25 | 0.238→0.274 |
| Çanardı meydan | 58727→29741 | 40.77→31.62 | 86.34→86.91 | 103.73→108.06 | 0.504→0.372 |
| Meydan/gece | 55742→28675 | 40.70→32.22 | 86.40→86.97 | 69.22→71.34 | 0.410→0.322 |

**HUD dışı merkez örneği (x420–729, y214–433):**

| Gerçek kare | Renk sayısı | Yatay değişim % | 2×2 blok % | Ort. Y (0–255) | Ort. HSV S |
|---|---:|---:|---:|---:|---:|
| Gökçay | 6673→2567 | 38.20→27.14 | 100.00→100.00 | 96.95→109.03 | 0.641→0.397 |
| Gökçay/gece | 5578→1860 | 37.35→25.95 | 100.00→100.00 | 60.22→66.67 | 0.547→0.354 |
| Koru ikinci kadraj | 4467→936 | 32.86→20.92 | 100.00→100.00 | 103.55→109.89 | 0.523→0.373 |
| Koru/çatışma | 3565→815 | 29.44→20.34 | 100.00→100.00 | 104.81→107.26 | 0.483→0.363 |
| Gölgeli Koru | 3274→693 | 28.81→20.00 | 100.00→100.00 | 105.34→107.80 | 0.482→0.363 |
| Koru/gece | 2686→376 | 27.69→18.64 | 100.00→100.00 | 64.07→65.37 | 0.433→0.321 |
| Yolcu Hanı | 6434→1183 | 42.15→27.31 | 100.00→100.00 | 103.39→107.50 | 0.665→0.386 |
| Kök Lab. 1 | 145→16 | 10.58→8.59 | 100.00→100.00 | 77.83→77.99 | 0.138→0.252 |
| Kök Lab. 2 | 506→106 | 10.89→6.78 | 100.00→100.00 | 72.48→74.02 | 0.222→0.257 |
| Kök Lab. 3 | 92→22 | 6.12→3.78 | 100.00→100.00 | 67.92→64.04 | 0.172→0.226 |
| Çanardı meydan | 5471→1588 | 38.26→27.98 | 99.09→99.09 | 110.17→111.41 | 0.270→0.284 |
| Meydan/gece | 5585→2716 | 38.89→29.71 | 99.09→99.09 | 69.73→70.47 | 0.201→0.232 |

## 5. Final testler
- 11/11 önceki çekirdek işlem exit0; SCRIPT ERROR0 ve ERROR0. test, storytest, progressiontest, pathtest, roadtest, realmtest, survey, travel, uitest, origin-test, oath-test.
- 13/13 final ek işlem exit0/errors0: bridge16 ve20 82/82; forest16/20 35/35; inn16/20 48/48; root warning16/20 54/54; collision, vault collision16/20, road ve normal vault route. 21 gerçek savaş odası, 7 tekil ödül; Diken 5/8 mermi, .84s hazırlık, 240 hız korunur. Köklerin Borcu ayrı test 72 kontrol/3858 sim adım, reload12/607, coin293 XP12169 aynı, tekrar ödeme yok. Kullanıcı kaydı kullanılmadı. Bu script sim süreleri insan saatleri/FPS değildir.
- Ana kamera test 27/27 OFF, 27/27 ON; bütün 19 OFF kare eskiyle exact RGBA, 7 uzak şehir ON exact. İlk fixture bitmiş vault işaretiyle gerçek girişe izin vermedi; yanlış isimli dış mekân kareleri elendi, explicit gerçek giriş assertion'lı fixture kullanıldı.
- Bağımsız final local16 baseline47/47 OFF48/48 ON50/50; 20:9 51/51,52/52,54/54. OFF 23/23 actual kare pixel-exact. Dış kapsam 16:9 ve20:9 her baseline92/92 OFF93/93 ON106/106; 78/78 uzak OFF ve 78/78 uzak ON kare V22-D ile birebir. Gerçek 7 başkent day/night/hurt, 6 diğer zindan ×3 oda; toplam 884 assertion, 12 işlem SCRIPT ERROR/ERROR/WARNING yok. Tam dünya boydan boya görsel eşitlik değil, temsilî dış kapsam ve değişmeyen kaynak kanıtı.
- Grid world-before-HUD test 16:9 0 / 186624 uyumsuz blok. Full frame HUD nedeniyle 84–90% eşleşir; Antigravity'nin %95.9–98.2 seçili crop metriğiyle doğrudan eşit yöntem değil. HUD dışı center crop 99–100%.

## 6. Sonraki minimum elle pixel-art listesi
P0: han/evler ortak 3/4 perspektif, çatı kiremidi/ahşap/taş/kepenk; meşe/çam gövde, kök ve 3 çim/fern tipi, 5 tonlu materyal rampası; Gökçay su köpüğü, taş/patika/toprak edge ve organik geçiş karoları. Şu anki dönüşüm ortak renk dili sağlar ama çizim perspektifini veya ışık asset anatomisini yeniden çizmez. Su yüzeyinde hâlâ irice tonal alanlar var.
P1: çeşme/çit/pazar örtüsü (mimari oran ve malzeme), Diken Nöbetçisi özgün 20 pozda hacim ve tutarlı siluet; kahraman kıyafet ve HP/HUD okunurluğu, küçük öğeler. Pixelorama/LibreSprite 1× native pixel temizlik, gerekirse Blender ortak perspektif blockout; runtime 2D. Kaynaklar mevcut proje ve yeni özgün üretim; dış referanstan asset/palet kopyası yok. Manuel sanatsal kabul ve gerçek cihaz ölçümü açık.

## 7. ENV13 (sırayla)
| # | Madde | Durum | Uygulama / sınır |
|---|---|---|---|
|1|Procedural Modelling|PASS scoped 2D|10 yerel doku, kapsam, rota ve gerçek kareler. 3D değil.|
|2|Hydraulic Erosion|N/A fiziksel / görsel PASS|2D dikiş ve su temas; erozyon simülasyonu yok.|
|3|Instanced Foliage|PASS scoped|Sprite2D pool, canopy ve forest35/35; GPU cihaz ölçümü açık.|
|4|PBR|N/A|Baked 2D materyal rampası, PBR renderer değil.|
|5|Surface Imperfections|PASS scoped|Yerel piksel kümeleri; elle materyal detayı daha iyileştirilebilir.|
|6|Golden Hour|DEFERRED|Gündüz/gece gerçek, ayrı sunset A/B henüz yok.|
|7|Global Illumination|N/A gerçek GI|2D yerel ışık/meşale, GI iddiası yok.|
|8|Ambient Occlusion|PASS scoped 2D|Temas/yönlü gölgeler, köprü/han gerçek kare.|
|9|SSS|N/A|El-rampası, fiziksel SSS yok.|
|10|Fresnel|DEFERRED|3 faz 2D ripple; gerçek açısal yansıma yok.|
|11|Volumetric Light|N/A gerçek / DEFERRED atmosfer|Yeni full-screen efekt yok, gerçek volumetrik yok.|
|12|Wind Animation|PASS scoped|Forest35/35 iki oran, gerçek bitki frame/ezilme.|
|13|Aerial Perspective|DEFERRED|Mevcut 2D sis/derinlik korunur; ayrı depth A/B yok.|
Açık: fiziksel Honor 200 Pro 60FPS/ısınma, referans Xaliora eşitliği ve tam oyun sanat kabulü. No APK.

## 8. Değişen tüm üretim dosyaları
- Painter.gd: A/B flag, baked ve raw renk modu, cache/asset scope, alpha etiket.
- Yeni ArtPilot.gd: 44 swatch, OKLab LUT, materyal profili, cluster, checked offline cache.
- Frontier.gd: yeni tile cache, bilinear görsel lane mask, bridge ripple.
- Land.gd: candidate rail, parçacık mask, canopy, ground plant shadow.
- World.gd: scope/crown fringe, aktör mod/cache, gece rim, NPC etiketleri, gölge, mermi/ateşböceği.
- WorldHUD.gd: full/rest HP bar ve icon-only lock; WorldCombat.gd: yalnız flash/fall visual_source palette.
- InnRoom.gd: yeni mounted tabela; export_presets.cfg: yalnız export adı ve version29/0.23.0-pilot, aynı com.muhammed.canardi. APK ve key yok.
- 21 yeni art PNG: 10 landv23, 7 v23_palette_r2b, 3 v23_palette_r2c_hall ve innSignV23. Tam liste/hash manifestte. 1276 eski üretim PNG'si ve SaveStore.gd, RootDebt.gd, guide, project.godot byte-identical. 3927 önceki dosyadan hiçbiri silinmedi; 8 mevcut kod/config değişti. QA/V23_DIAGNOSIS.md, QA/V23_Palette, QA/V23_Terrain, QA/V23_Final ve iki fixture yeni; QA export dışı.
- Tam birleşik diff ve SHA manifest ek dosyada. Patch yalnız V22-D ZIP SHA 81ab8098f62c78c4cdf81aafdc088eafbe1cebabfaeb4155eb8f35eb3026d7f5 üzerine uygulanır. V22-D orijinali korunur.
