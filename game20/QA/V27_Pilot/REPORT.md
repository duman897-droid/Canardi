# ÇANARDI V27-PILOT — Bağımsız görsel denetim / sonuç

Temel: Canardi_V26_Pilot_Godot.zip SHA-256 `4e488718861c65fced6d2bb0c582a72ec94ae653b9cfc4cda16d0c4412d74de2`. Godot 4.8 GL Compatibility, hedef yatay Android. Yalnız Çanardı, Gökçay, Gölgeli Koru, Kök Labirenti: V27 sanat cilası. V26 kapatılmadı; `--art-v27-off` gerçek V26 ON görüntülerini geri getirir. APK üretilmedi. Honor 200 Pro: **AÇIK / TEST EDİLMEDİ**.

## P0/P1/P2 sonuçları

- İki kademeli özgün renk dili: mevcut 44 renkli V26 temel remap korunur; yalnız belirlenmiş pilot mat malzeme swatchları yeni soğuk koyu gölge/ılık orta ton rampasına geçer. Sonbahar ve kristal mavi odaklar orijinal kaynak rengi/hue maskesinden ayrı 5 ton rampayla, önceden yassılaştırılmış mat palet sonucundan sonra yeniden eşlenir. Çeşme, beş bina/han, fener ve pazar için 10 yerel native PNG; kaynak alfa ve konumu aynı. Karakter konturu/atkı aynı, okçu omuzda sıcak trim ve büyücü asa 2–3 kademeli piksel efekt. Pencere/kristal/alev global mat renk filtresine tabi değil. Tam ekran grade/blur/bloom yok.
- Gökçay: 9 ayrı native terrain tile yolu, 7 tile R3 rötuşu. Kaynak statik parlak piksel 3230→718 (−%77,77); dinamik 102 fazdan 34 korunuyor (−%66,67). 101 nehir ve 468 koru dikiş örneği aynı; dış kapsam piksel değişimi 0. Koyu turkuaz/lacivert akıntı, kontrollü kıyı köpüğü, köprü tahtası ve çarpışma aynen.
- Gölgeli Koru: ilk 3-ton çim R1 fazla düz bulundu ve reddedildi. R3 yakın tonlu küçük doğal kümeler + köklü otlar, source road mask ve daha az mavi-gri yağmur çizgisi. Kaynak orta çim R3 luma89,1, yatay değişim15,0% vs V26 21,14%. Canlı mavi mantar/kristal odak ve sarı-kızıl sonbahar tacı özgün lokal renk rampası; mevcut wind/fade/alpha aynı.
- Çeşme: 72×76 native / 144×152 ekran boyutu, eski 95×48 collider ve (1100,859) ayak sabit. Temiz mavi havuz, 2–3 tonlu kırık köpük, iki kademeli ritmik halkalar, doğal yaprak kümeleri ve hafif yönlü temas. Gerçek 16/16 erişim OFF/ON, 2880 validity örneği hash eşit.
- Boss: 112×82→140×102 görünen ölçü, +25% yatay / +24,4% düşey; 20 V26 pose değişmedi. 6 yeni native halka (68/83 radius x 3 faz), fan belirgin koyu kenar/amber iç, üst başlıkta saldırı anında Türkçe kaçınma yönü. Siluet gölge/hasar etiketi görsel ankora uydu; hitboxes, HP/radius/damage/rng/timing aynen. Ayrı Godot boss testleri 460/460, 24 eski OFF kare birebir; root_warning entegre nihai test iki oran. Yakın boss/hero üst üste gelmesi ve sağ HUD altında uzak fan çizgisi tamamen ortadan kalkmadı.
- İlk R1 gece ışık halkasını bağımsız denetçi reddetti. R3 çok düşük alfalı üç basamaklı yerel sıcak havuz + native camda 4/2px amber çekirdek, gövde görünür. R3 gece ve zemin bağımsız 16:9 gerçek motor kabulü; eşdeğerlik iddiası yok.

## Kod teşhisi / gerçek dosyalar

V26 satır numaraları: ArtPilot.gd 4–17,79–122,124–149,151–216,228–238; Painter.gd 139–222,258–262,307–355; Frontier.gd 43–114,606–625,629–672; Land.gd 242–302,316–320,353–399; World.gd 735–783,797–845,889–979,1031–1072,1093–1120,1187–1204,1253–1255,2680–2736; WorldCombat.gd 532–581,814–856; WorldHUD.gd 234+. Kaynak teşhis değişiklik öncesi kaydedildi: QA/V27_Pilot/DIAGNOSIS.md.

V27 değişen üretim dosyaları: Painter.gd (A/B, mat/odak materyal ve gece setleri), Frontier.gd (9 terrain anahtarı, yol maskesi, suda 34 faz), Land.gd (çeşme, ışık, yağmur), World.gd (boss görsel ölçü/uyarı, okçu/büyücü, gece), WorldCombat.gd (sadece görsel hit/etiket konumu), WorldHUD.gd (boss uyarı metni), export_presets.cfg (yalnız sürüm 0.27.0-pilot/33; APK yok). 25 yeni PNG, orijinal 4.334 dosya içinden yalnız bu 7 kod/config değişti; eski art/QA/SaveStore/RootDebt/geometry byte aynı. Tam unified diff ve hash manifesti yanında.

## Kayıpsız motor görüntüsü ölçümü (1152×648)

Her üç sürüm aynı kamera, koordinat, saat ve test fixture. V22-D gerçek baseline PNG arşivi; V23 OFF eş kare SHA da doğrulandı. V26 ve V27 gerçek Godot software framebuffer, telefon ekranı değil. Tam karede HUD da işlendiği için 2×2 % tüm kare ~85–89; dünya çekirdek örneği 99–100%; oyun GRID_TEST 0 hatalı blok. HSV S=(max−min)/max; luma Rec.709; p10 yüzdelik. Odak/zemin oranı sabit iki ROI ort. luma (max+1)/(min+1), yüksek değer daha fazla kontrast. Dünya örnek maskesi ayrı tutulur: HUD ağırlığını düşürmek için orta/üst-orta oyun bölgeleri; ham PNG ve ölçüm kodu verilir. Kullanıcının önceki denetiminde başka crop kullanıldı; o kesin sayılarla eş yöntem diye sunulmaz.

| Sahne | Sürüm | Tam S | Tam luma | Tam p10 | Dünya S | Dünya luma | Dünya p10 | Odak/zemin | 2×2 tam/çekirdek % |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Çanardı meydanı | V22-D | 0.5037 | 103.73 | 35.54 | 0.4507 | 110.85 | 45.00 | 1.008 | 86.34 / 99.46 |
| Çanardı meydanı | V26 ON | 0.3705 | 107.88 | 43.26 | 0.3305 | 114.92 | 55.67 | 1.031 | 86.91 / 99.46 |
| Çanardı meydanı | V27 ON | 0.3834 | 102.39 | 39.80 | 0.3405 | 108.34 | 53.08 | 1.068 | 86.90 / 99.46 |
| Gökçay köprüsü | V22-D | 0.5727 | 98.17 | 35.54 | 0.5959 | 104.48 | 71.47 | 1.026 | 84.48 / 99.99 |
| Gökçay köprüsü | V26 ON | 0.4193 | 104.76 | 41.83 | 0.4148 | 113.60 | 79.59 | 1.086 | 84.60 / 99.99 |
| Gökçay köprüsü | V27 ON | 0.4395 | 95.56 | 39.80 | 0.4412 | 97.83 | 63.90 | 1.001 | 84.60 / 99.99 |
| Gölgeli Koru | V22-D | 0.5296 | 93.40 | 37.82 | 0.5157 | 95.04 | 52.21 | 1.098 | 86.81 / 100.00 |
| Gölgeli Koru | V26 ON | 0.3948 | 97.56 | 40.68 | 0.3724 | 99.66 | 55.67 | 1.013 | 86.80 / 100.00 |
| Gölgeli Koru | V27 ON | 0.4260 | 95.71 | 39.80 | 0.4075 | 97.17 | 47.32 | 1.041 | 86.80 / 100.00 |
| Kök Labirenti | V22-D | 0.2382 | 63.06 | 29.44 | 0.2013 | 61.62 | 30.86 | 1.016 | 89.11 / 100.00 |
| Kök Labirenti | V26 ON | 0.2749 | 62.95 | 29.78 | 0.2474 | 60.82 | 29.78 | 1.076 | 89.10 / 100.00 |
| Kök Labirenti | V27 ON | 0.2754 | 63.04 | 29.78 | 0.2478 | 60.78 | 29.78 | 1.091 | 89.10 / 100.00 |

**Hedefler:** Koru tam kare S≈0,426, hedef bandında; meydan ≈0,383 ve Gökçay ≈0,440, kılavuz doygunluk alt sınırının altında. Dünya örnek p10 değerleri de kılavuzdan tam olarak düşük değil; tam kare p10 HUD yüzünden yanıltıcı, ayrı raporlandı. Sayısal hedefler kısmen açık, görsel bağımsız kabul yalnız pilot. P1 kalan sanat borcu: Yolcu Hanı `house2` (850,1186), konut `house0` (804,768) ve ocak/demirci `house1` (1392,762). Orijinal 3/4 cepheyle kardinal köprü/zemin perspektifi farklı; sonraki turda ortak projeksiyonla yeniden çizilmeli. Bütün haritaya yayılmadı.

### Bağımsız R3 gözlem (aynı crop)

Forest_day baskın renk payı V26→R1→R3 %8,73→15,55→6,35; yatay değişim %14,88→11,01→16,53. Forest2 baskın %10,39→16,65→12,29. Han %31,8→42,35→29,53; yatay %14,50→17,55→21,91. Alt Gökçay su örneği yatay %11,77→7,41→11,98. Büyük yapay düz bant/lekeler R3’te giderildi, az sayıda geniş akım ve tekrar eden bazı ot/fern hâlâ var. Bağımsız denetçi R1 ret, R3 scoped GO; Xaliora eşdeğerliği DEFERRED.

## Nihai entegre regresyon

- 11/11 çekirdek + 13/13 odak = **24/24**; exit 0, SCRIPT ERROR 0, ERROR: 0. 4×27/27 gerçek capture (OFF/ON iki oran), 2×106/106 scope. **38/38 V27 OFF vs V26** tam kare piksel eşit (19×2). **78/78 uzak alan V27 ON vs V26** tam kare piksel eşit (39×2). Sınır dışı source terrain RGB değişimi sıfır. Normal script 21 oda ve 7 benzersiz zindan ödülü (NORMAL_COMBAT_21_ROOMS_7_REWARDS_OK). İzole XDG fixture kayıtları; gerçek kullanıcı kaydı dahil değil.
- Diğer bağımsız V27 odak testleri: boss 460/460 (4×34 keeper; 4×54 fan; 2×26 OFF/2×28 ON radial), hero 15/15 ON/OFF, çeşme 16/16 ON/OFF; ilkin R1’den bu yana boss, hero ve fountain kodu aynı, son R3 sadece terrain/light. Nihai capture ve odaklar tekrar. AÇIK: Android fiziksel FPS/ısı/bellek, gerçek insan oynayışı.

| Test | Exit | SCRIPT ERROR | ERROR: | Süre (s) |
|---|---:|---:|---:|---:|
| storytest | 0 | 0 | 0 | 8.7 |
| pathtest | 0 | 0 | 0 | 3.7 |
| progressiontest | 0 | 0 | 0 | 16.1 |
| roadtest | 0 | 0 | 0 | 5.1 |
| test | 0 | 0 | 0 | 27.5 |
| travel | 0 | 0 | 0 | 8.0 |
| uitest | 0 | 0 | 0 | 11.1 |
| origin-test | 0 | 0 | 0 | 7.0 |
| realmtest | 0 | 0 | 0 | 42.6 |
| oath-test | 0 | 0 | 0 | 10.3 |
| survey | 0 | 0 | 0 | 57.0 |
| inn16 | 0 | 0 | 0 | 11.8 |
| forest16 | 0 | 0 | 0 | 8.7 |
| root_warning16 | 0 | 0 | 0 | 6.6 |
| vault_collision16 | 0 | 0 | 0 | 4.6 |
| bridge16 | 0 | 0 | 0 | 47.5 |
| inn20 | 0 | 0 | 0 | 26.1 |
| bridge20 | 0 | 0 | 0 | 54.9 |
| root_warning20 | 0 | 0 | 0 | 13.8 |
| vault_collision20 | 0 | 0 | 0 | 3.2 |
| forest20 | 0 | 0 | 0 | 35.8 |
| vault_route | 0 | 0 | 0 | 5.8 |
| collision | 0 | 0 | 0 | 6.7 |
| road16 | 0 | 0 | 0 | 32.5 |

## ENV13 — sıralı kabul kontrolü

| # | Aşama | Durum | Kanıt ve sınır |
|---:|---|---|---|
| 1 | Procedural Modelling | PASS | 2D native terrain tile/props; matched motor, collider rota aynı |
| 2 | Hydraulic Erosion | N/A | 2D özgün taş/su; 3D erosion uygulanmaz, kıyı dikiş kontrolü |
| 3 | Instanced Foliage | PASS | Mevcut dağıtım/fade korunur, pilot ot maskesi ve 2 oran gerçek görüntü |
| 4 | PBR Materials | N/A | 2D elle yerel materyal rampası, PBR iddiası yok |
| 5 | Surface Imperfections | PASS | R3 küçük doğal derz/ground cluster, gerçek kare ve bağımsız kabul |
| 6 | Golden Hour Lighting | PASS | Zaman/gündüz/gece kontrast, gece küçük amber yerel ışık; dusk sistemi değişmedi |
| 7 | Global Illumination | N/A | 2D material/dusk yansıtma yaklaşımı; gerçek GI yok |
| 8 | Ambient Occlusion | PASS | Var olan yönlü temas + çeşme toe shadow, actual |
| 9 | Subsurface Scattering | N/A | 2D sprite, SSS iddiası yok |
| 10 | Fresnel Reflections | PASS (2D eşdeğeri) | Native su/shore, donanım Fresnel değil |
| 11 | Volumetric Light | N/A | Tam ekran fog/bloom/shader yok; yerel piksel ışık |
| 12 | Wind Animation | DEFERRED | Eski wind/cover maskesi ve frame selector korunur; bu turun finalinde tam hareket videosu yok |
| 13 | Aerial Perspective | PASS (2D eşdeğeri) | Pilot gün/gece kadrajı ve katmanlar; gerçek volumetric atmosfer değil |

**Sonuç:** V27 R3 yalnız üç pilot sahnede cilalanmış görsel aday. Yeni bölge, kaynak IP kopyası, APK, oyuncu kaydı veya final/beta iddiası yok. Kullanıcı ve Antigravity son kararı; niceliksel renk hedeflerinin tamamı karşılanmadı.
