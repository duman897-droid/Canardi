# Çanardı V26-Pilot · Antigravity iş listesi kapanış raporu
**Kaynak zinciri:** V22-D → V23-Pilot → V24 → V25 → V26. Godot 4.8 / GL Compatibility / 2×2 dünya pikseli. Yalnız Çanardı (köy, han, Gökçay), Gölgeli Koru ve Kök Labirenti. Diğer 6 bölgeye yayılmadı; 3 sınıf, 7 şehir, kervanlar, 7 zindan × 3 oda, kayıtlar, tekil ödüller, görev sistemi, savaş dengesi, kamera ve mevcut çarpışma alanları korunuyor. APK YOK. Honor 200 Pro AÇIK / TEST EDİLMEDİ.
 
## Orijinal Antigravity talimatları ve kapanış
| Madde | Durum | Kanıt |
|--|--|--|
| Adım 1 gerçek kod ve satır teşhisi | V23 tamam | QA/V23_DIAGNOSIS.md, dosya/satır, eski 8 kanal yuvarlama, atkıdaki yeşil 8 piksel PNG değil Land atmosfer, guide koordinatı/nehir renk farkı; Diken ve han tabela kaynak yolları. |
| Adım 2 A/B feature flag ve ortak palet | V23 tamam | 44 özgün renk, 10 ön-pişmiş yerel texture, materyal bazlı OKLab palette, eski 8-bit kanal yuvarlaması yalnız pilotta kaldırıldı. V22-D→V23 OFF kıyas; V24→V25→V26 ayrı bayraklar, eski kaynaklar duruyor. |
| Orman ve su dikişi, yağmur/ot yol maskesi | V23 + V24/25/26 | V23 su 93/101→2/101 farklı çift, 468 orman çiftinde iyileşme; V24/25/26 aynı kabul edilmiş seam örnekleri birebir; guide ve collision değişmedi. V26 Gökçay daha kısa akıntı kümeleri, köpük ve kıyı taş/toprak geçişi. |
| Köprü ayağı su teması | V23 + V26 | V23 2px koyu temas ve 3 faz dalga; V26 özgün 134×60 tahta/halat/ön ray maskesi, 1447 RGB değişikliği, alfa aynen. |
| Adım 3 gölge ve gece | V23 tamam | Üst sol ışık, zemin temas gölgeleri, gece hero 43.14→56.35 luma (önceki fixture16:9), alpha korunur. V26 dusk örnekleri. |
| Ateşböceği/saldırı küresi | V23 tamam | 2-3 kademeli gerçek piksel effect, blur/bloom/fog eklenmedi. |
| Tam can barı / etiket / atkı | V23 tamam | Baş üstü HP yalnız çatışmada/hasar, NPC etiketi sönüm/kilit ikonu, 8 yeşil piksel→0. V26 boss uyarısında AUTO dekor plaka alpha 0.34; simgeler, manuel opacity, touch hitbox ve cooldown aynen. |
| Han tabela, Diken ortak palet, canopy fade | V23 + V24/25/26 | Yeni mounted sign V23, Diken palet ve uyarı V23; V24 han R2; V25 meşe R2; V26 çam/bitki/20 Diken pozu; yalnız canopy örtüsü solar, gövde/alpha/pivot aynen. |
| Adım 4 çıktı ve test | Tam | Önceki dört sürüm ayrı kaynak ve rapor; V26 tam diff/manifest, aynı kamera 1152×648 ve 1440×648, ham loglar. |
| Fiziksel cihaz / 60 FPS | AÇIK | Gerçek Honor 200 Pro yok; APK istemendi, üretilmedi. FPS veya ısınma sonucu uydurulmadı. |

## Antigravity'nin P0/P1 elle çizim listesi
| Öncelik | V24-V26 özgün yeniden işlem | Durum |
|--|--|--|
| Han + evler, çatı, cephe, kepenk | V24 han 110×110 native; V26 4 yerel ev için özgün roof/kapı/jamb/kiremit/ahşap. Boyut ve alfa birebir. | Pilot görsel kabul; yeni referans mimarisi tamamen kopyalanmadı. |
| Meşe ve çam | V25 2 meşe varyantı; V26 2 çam varyantı, aynı 9 normal ve 9 örtü wind fazı. | Yönlü ışık ve hacim korunuyor; önceki düz aday elendi. |
| 3 çim/fern tipi | Sedge/Fern/Rush × 5 kaynak pose = 15 PNG; aynı prop footprint, wind/ezilme seçicisi. | Özgün kaynak; mevcut bitki tekrarları tamamen kalkmadı. |
| Gökçay köpük ve taş/toprak/patika kenarı | V24 12.847, V25 koru 65.906, V26 3421 native renk pikseli yalnız strict pilot, sınır dışı 0. 569 seam çiftinin V25 öncesi/sonrası aynı korunumu. | Geometri, guide, mask, köprü suyu korunur. |
| Çit / köprü tahtası | V26 33×16 native çit ve 134×60 native deck; 349 ve 1447 RGB değişimi. Ön maskede 1320 görünür pikselle eşleşen alpha; yeni art kaynak ayrı. | Gerçek motor ve rota kontrolü. |
| Pazar örtüsü | V26 normal/fade 75×49 native, yerel BAZAAR, özgün kıvrım ve panel, ürün/tezgâh aynı. | Gerçek motor kabul. |
| Çeşme | Kullanıcı R2'yi belirsiz buldu, R3 büyük özgün çeşme; daha uzun su, katmanlı taş, belirgin fon ayrımı, aynı ayak konumu/collider. | R2 kullanıcı tarafından reddedildi; nihai R3 144×152, 72×76 native. %28.6 daha geniş, %38.2 daha yüksek; 3712 opaque piksel. 6 su fazı, iki oran 4 yaklaşım ve arka fade, 2.880 validity sample exact. |
| Diken Nöbetçisi 20 poz | 4 yön × idle/walk1/walk2/slam/fan, 56×41 native, 112×82 ekran, tüm poz alpha/ink/activation korundu, yeni bark/amber/moss ayrımı, mevcut saldırı ve hit/fall seçici. | Gerçek motor ve bağımsız uyarı kontrolü, yeni mekanik/animasyon zamanı yok. |
| Kahraman kıyafet / HUD | 3 sınıfta yalnız existing native torso cloth küçük seam highlight, kıyafet kimliği ve ölçek korunur; HP paneli önceki V23; boss HUD dekor plaka kendi kendine geçici sönümlenir. | 15 gerçek poz A/B; yeni baştan çizilmiş kahraman değil. |
 
**Sınırlar:** Xaliora'dan hiçbir varlık/palet alınmadı. Kullanıcıya sunulan önce/sonra gerçek Godot yazılım çizimi, telefon testi değil. Yalnız özgün V22–V25 kaynak materyali/yerel pixel-level Pillow/NumPy çizimi ve mevcut atlas. Açık kaynak Pixelorama/LibreSprite aracı önceki ortamda kurulu değil; bu araçta el çizimi yapılmış iddiası yok. İstekteki sanat kalitesi, yalnız pilot seviyesinde artımlı iyileştirme; referans eşdeğerliği, beta veya bütün oyunun finali değil.

## Son R3 ve bağımsız denetim
Kullanıcı R2 çeşmeyi belirsiz buldu; R3 144×152 görüntü (72×76 native) eski 112×110 yerine özgün geometri ve taş işçiliği. 95×48 collider ve (1100,859) foot anchor aynen. Alt 12 native satır en fazla 96 logical px; geniş havuz üstten taşar. Arkadan geçildiğinde %32 alpha fade. Eski R2 üretimden çıkarıldı. Hikâye çanı 64px yukarı alındı, öykü mekanizması değişmedi. Metal ağız (1,-73) → havuz (1,-43) 30px akış, 10 su şeridi, iki kademeli ripple; reduced FX 6 ve 1. Dört koşumda 2880 validity örneği SHA 804d2f3f254e05fc5472092352ec33c0222ca80cd61bf6ebed49e003abec5204 eşit; 4×16/16. Bağımsız denetçi gerçek iki oranda R3 görsel kabulü verdi, suyun altı fazı farklı, kahraman arkada görünür, çan ayrı. Fiziksel video/FPS değil, gerçek motor kareleri.

Bağımsız denetçi diğer bütün sanat gruplarını kabul etti; 15 kahraman A/B'de red scarf/green archer/blue mage aynen; 4–36 ekran pikseli küçük kumaş dikişi, yeni kahraman tasarımı değil. 12 aktif boss uyarı çifti normal/rage/reduced/release: iki oranda simgeler okunur, dekor plaka geçici sönüyor, önceki yakın sprite/HUD çakışması tamamen çözülmedi. V25 geri dönüş: 38/38 OFF gerçek kare birebir, 78/78 uzak kapsam ON kare birebir.
4147 mevcut yoldan 4140 byte-identical, yedi mevcut kod/config değişti: Frontier, Land, Painter, World, WorldCombat, WorldHUD, export_presets. 50 yeni PNG + import, QA. 20 boss pose, 15 plant pose, 2 pine, 3 terrain, 4 ev, deck+fence, 2 market, 2 çeşme. Bütün eski art/guide/SaveStore/RootDebt korunuyor. V26 sürüm adı 0.26.0-pilot/32, APK yok. A/B --art-v26-off V25'i, --art-v25-off V24'ü, --art-v24-off V23'ü, --art-v23-off V22-D hattını koruyor.

## Gerçek motor ölçümü (1152×648)
Tam kare RGB (HUD, alfa kompozisyonu dahil), Antigravity'nin seçili crop metrikleriyle doğrudan aynı yöntem değil. 20:9 ve center crop ayrı frame_metrics.json. World GRID_TEST sıfır uyumsuz blok.
| Sahne | Değişen ekran pikseli | Benzersiz RGB | Yatay yerel değişim % | Tam kare 2×2 % | Ortalama luma | Doygunluk |
|---|---:|---:|---:|---:|---:|---:|
| Meydan R3 | 57003 | 29714 → 29633 | 56.677 → 55.702 | 86.908 → 86.906 | 107.894 → 107.881 | 0.3715 → 0.3705 |
| Yolcu Hanı | 7244 | 26062 → 26081 | 50.609 → 50.517 | 86.817 → 86.817 | 108.953 → 108.968 | 0.4183 → 0.4178 |
| Gökçay | 30461 | 30010 → 29974 | 51.682 → 51.748 | 84.6 → 84.6 | 104.584 → 104.764 | 0.4202 → 0.4193 |
| Gölgeli Koru | 13264 | 19465 → 19578 | 46.605 → 47.138 | 86.804 → 86.803 | 97.271 → 97.562 | 0.3948 → 0.3948 |
| Koru gece | 13233 | 17215 → 17292 | 45.158 → 45.697 | 86.866 → 86.867 | 64.284 → 64.442 | 0.3704 → 0.3701 |
| Diken Mühür Salonu | 1028 | 12626 → 12635 | 23.753 → 23.801 | 89.101 → 89.101 | 62.947 → 62.946 | 0.2749 → 0.2749 |

## Gerçek testler
11/11 çekirdek + 13/13 odak çıkış0/errors0. Dört 27/27 A/B, iki 106/106 kapsam, V26 sözleşme 68/68 OFF ve 92/92 ON, 15/15 hero OFF/ON, 14/14 wind OFF/ON, 17/17 dusk/su OFF/ON; 16/16 çeşme 4 koşum. Köprü82/82, han48/48, orman35/35, boss uyarı54/54 iki oran; keeper34/34 her oran, üç sınıf gerçek dokunma-hareket-vuruş fixture CAPTURE PASS her oran. 21 oda gerçek script savaşları, 7 tekil ödül. İzole test kayıtları, kullanıcı kaydı yok. Çan visual offset sonrası ayrı storytest PROLOGUE_JOURNAL_REPLAY_OK. İlk R3 import'ta Land reduced_fx parse hatası çıktı; World override ile düzeltildi, geçici negatif log ve son temiz import raporda korunuyor. Fiziksel test yok.
### Çekirdek
| Test | Exit | SCRIPT ERROR | ERROR: | Süre sn |
|---|---:|---:|---:|---:|
| test | 0 | 0 | 0 | 9.6 |
| pathtest | 0 | 0 | 0 | 6.2 |
| storytest | 0 | 0 | 0 | 18.2 |
| progressiontest | 0 | 0 | 0 | 29.8 |
| roadtest | 0 | 0 | 0 | 16.6 |
| realmtest | 0 | 0 | 0 | 16.1 |
| uitest | 0 | 0 | 0 | 24.7 |
| survey | 0 | 0 | 0 | 30.2 |
| travel | 0 | 0 | 0 | 33.0 |
| origin-test | 0 | 0 | 0 | 41.6 |
| oath-test | 0 | 0 | 0 | 45.4 |
### Odak
| Test | Exit | SCRIPT ERROR | ERROR: | Süre sn |
|---|---:|---:|---:|---:|
| inn16 | 0 | 0 | 0 | 9.3 |
| forest16 | 0 | 0 | 0 | 13.2 |
| root_warning16 | 0 | 0 | 0 | 4.6 |
| vault_collision16 | 0 | 0 | 0 | 3.8 |
| bridge16 | 0 | 0 | 0 | 37.1 |
| inn20 | 0 | 0 | 0 | 8.5 |
| forest20 | 0 | 0 | 0 | 8.7 |
| bridge20 | 0 | 0 | 0 | 25.2 |
| root_warning20 | 0 | 0 | 0 | 3.7 |
| vault_route | 0 | 0 | 0 | 5.7 |
| vault_collision20 | 0 | 0 | 0 | 11.6 |
| collision | 0 | 0 | 0 | 10.4 |
| road16 | 0 | 0 | 0 | 12.2 |

## ENV13 sıralı
1. Procedural modelling PASS scoped 2D: aynı guide ve rota, 21 oda.
2. Hydraulic erosion PASS görsel 2D: kıyı, su, dikiş, fiziksel simülasyon değil.
3. Instanced foliage PASS görsel: pine/oak/grass/root mask, wind, cihaz draw/bellek açık.
4. PBR N/A 2D: özgün materyal rampası, gerçek 3D PBR değil.
5. Surface imperfections PASS: ahşap/cephe/taş/fern actual A/B.
6. Golden hour PASS 2D fixture: saat18.2 amber, üç gerçek dusk.
7. GI N/A: mevcut 2D authored light, gerçek GI değil.
8. AO PASS 2D: cephe/duvar/taş/footpoint, collider aynı.
9. SSS N/A: gerçek materyal transmission yok.
10. Fresnel PASS 2D yaklaşım: akıntı/ripple fazı; gerçek açısal Fresnel değil.
11. Volumetric N/A: yeni fog/glow yok.
12. Wind PASS software fixture: 12 actual phase, plant pose, pine cover; sürekli telefon FPS yok.
13. Aerial perspective PASS 2D mevcut katman ve day/night/dusk; yeni pahalı sis yok.

**AÇIK / TEST EDİLMEDİ:** Honor 200 Pro fiziksel FPS/ısınma/dokunma/bellek, insan oynayışı, kullanıcı görsel nihai kabulü. APK yok. Antigravity kod teşhisi ve P0/P1 yerel sanat önerilerinin tümüne kapsam içinde müdahale edildi; bu kalite eşitliği veya bütün oyunun beta/finali iddiası değildir. Hero baştan yeniden çizilmedi; var olan sınıf silueti korunarak küçük seam detayları işlendi.
