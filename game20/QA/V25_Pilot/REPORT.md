# Çanardı V25-Pilot — meşe, Gölgeli Koru ve Kök Labirenti

**Kapsam:** V24-Pilot tam kaynak (SHA c37d258767a47a041e3bc4646472a263519489f7592b8ca4833b2421fb2f5765). Görsel değişiklik yalnız mevcut pilot alanlarında. Yeni bölge yok. Sınıflar, şehirler, kervanlar, 7×3 zindan rotası, düşmanlar, hasar, ödül tekilliği, kayıt, çarpışma ve kamera değişmedi. APK üretilmedi. V24 tam kaynak geri dönüş olarak korunuyor. V25 ayrı çalışma kopyası ve `--art-v25-off` geri dönüş seçeneği.

## Görsel kararlar ve kaynak kanıtı
- **Meşe R2: kabul.** V24b'nin hacim kaybı yapan düz taç denemesi önceki sürümde reddedilmişti. Yeni aday yalnız yaprak sırtı, gölge oluğu ve kök kabuğu kümelerinde özgün, sınırlı piksel rötuşu yapıyor. İki kaynak 247×250; 3458/4284 görünür piksel (%8.34/%10.33), alfa ve taç örtme maskesi birebir. 9 orijinal rüzgâr pozu ve 9 örtü pozu aynı şerit kaymasıyla korunuyor. Actual Godot 40/40 sözleşme ON, 20/20 OFF; 12 eşleşen fazlı görüntü ON/OFF 14/14. Kaynak art belirginlik artışı küçük; bütün ağaç türleri yeniden çizilmiş değil. Lazily cache edilen yeni iki meşe için yaklaşık 9.3 MiB ham RGBA rüzgâr/örtü texture üst maliyeti (GPU veya süreç belleği ölçümü değil), ayrıca yeniden boyutlu cache oluşabilir. Mobil bütçede ayrıca doğrulanmalı.
- **Koru R2: kabul, dar.** R1 aşırı pürüzsüz kamuflaj görünümüne yol açtığı için elendi. R2 mevcut örnek ormanda native 65.906 pikseli temizleyip çim, eğrelti, yosun ve kuru yol aşınması gibi desenleri ayrı kümeler kurarak ekliyor. Dört tile, dış kapsam 0 piksel, 468 dikiş çifti birebir. RGB materyal sınıfı, guide, geometri korunuyor. Yol yatay değişim %13.679 → %11.847. Diğer biyomlara taşınmadı. Bazı yeşil geniş lekeler hâlâ kamuflaj hissi veriyor, mevcut mavi dikey saplar bütünüyle kalkmadı. Yeni canlı biyom veya foto-gerçekçi ışık iddiası yok.
- **Kök Labirenti R3: kabul.** 3 oda 640×352 kaynak, tekrar remap olmadan 2× doğal piksel. 13.948/13.635/42.306 yerel renk pikselinde pilaster, kök, duvar tabanı temas gölgesi, merkez taş derzleri ve bronz mühür yenilendi. Boyut/alfa sınırı aynı. R1/R2 reddedildi; son R3 boss mührü sıcak bronz ve daha sakin derz. Görsel yerleşim mevcut kapı, kolon, torch ve duvarlarla aynı; yeni collider yok. Boss modeli ve saldırı animasyonu değişmedi, hâlâ küçük görünüyor. Bu ayrı çalışma konusu.
- **Bağımsız görsel denetim:** ayrı görsel denetçi gerçek motor 1152×648 normal kamera gündüz/gece/savaş ve üç zindan karesini karşılaştırdı; üç grup kapsam içinde kabul. Aktif boss normal/rage/reduced/release, 16:9/20:9 toplam 12 eşleşmiş çift: turuncu uyarılar bronz mühür/düşük kontrast taşın üstünde ayırt ediliyor, yeni görsel gerileme yok. Önceden var olan sağ HUD altındaki uyarı noktaları ve yakın kahraman/boss çakışması (özellikle 16:9) hâlâ açık. Bu erişilebilirlik veya telefon sertifikası değil.
- **Kapsam koruması:** final OFF 38/38 (iki oran 19'ar) eski V24 ON karelere RGBA birebir. ON'da diğer şehir ve zindan kapsamı ayrıntılı 78/78 kare (7 şehir × 3 durum + 6 zindan × 3 oda × iki oran) V24 ile RGBA birebir. 
- **Kaynak:** yalnız Painter.gd, Land.gd, Frontier.gd, World.gd ve export metadata değişti; önceki 4075 yolun 4070'i byte-identical, eski resim/guide/collision değiştirilmedi. 9 yeni PNG, import tanımları ve QA. Sürüm metadata 0.25.0-pilot/31, paket kimliği aynı; APK yok. Bütün testleri ayrı XDG dizininde koştuk, gerçek kullanıcı kayıtları kullanılmadı.
- **Kaynakların oluşumu:** önceki lisans ve sanat yönü kontrolü, FreeGameAssets ilk araştırma; bu özel özgün iyileştirme için dış asset kullanılmadı. Elle konumlanan piksel kümeleri Python/Pillow/NumPy kaynak tarifleriyle uygulandı. Pixelorama/LibreSprite görsel editör kurulu değil, kullanıldığını iddia etmiyoruz. Hiçbir referans asset/palet kopyalanmadı.

## Gerçek motor ölçümleri (1152×648, sabit kamera ve durum)
Tam ekran (HUD, kompozisyon ve alfa dahil), kaynak crop metrikleriyle karıştırılmamalıdır. GRID_TEST gerçek çizim kontrolü 0 hata; tüm RGB 2×2 eşitliği kompozisyon nedeniyle %100 olmak zorunda değil. 20:9 ve ayrıntılı kapsam ölçümleri frame_metrics.json.

| Sahne | Değişen ekran pikseli | Benzersiz RGB | Yerel yatay değişim % | Tam kare 2×2 % | Ortalama luma | Doygunluk |
|---|---:|---:|---:|---:|---:|---:|
| Koru gündüz | 67,173 | 19365 → 19465 | 46.732 → 46.605 | 86.801 → 86.804 | 96.636 → 97.271 | 0.3948 → 0.3948 |
| Koru gece | 67,075 | 17214 → 17215 | 45.279 → 45.158 | 86.867 → 86.866 | 63.941 → 64.284 | 0.3709 → 0.3704 |
| Koru 2 | 71,382 | 19314 → 19427 | 47.169 → 47.104 | 86.798 → 86.798 | 96.457 → 97.117 | 0.3956 → 0.3955 |
| Mahzen | 43,012 | 12228 → 12772 | 22.655 → 23.352 | 89.518 → 89.518 | 66.373 → 66.368 | 0.2776 → 0.2775 |
| Geçit | 39,670 | 12730 → 13170 | 23.89 → 24.366 | 89.487 → 89.488 | 62.086 → 62.264 | 0.2787 → 0.2785 |
| Mühür salonu | 142,217 | 12126 → 12626 | 21.544 → 23.753 | 89.102 → 89.101 | 63.254 → 62.947 | 0.2742 → 0.2749 |


## Test çıktıları
Dört A/B çekim süreci 27/27, iki bağımsız kapsam koşumu 106/106. Sözleşme 20/20 OFF ve 40/40 ON; 12 rüzgâr fazı OFF/ON 14/14; V24 OFF 12 kare ilk referans ile aynı. Aktif boss uyarısı iki oran OFF/ON 54/54'er; köprü 82/82 her oran, orman 35/35 her oran, han 48/48 her oran. Normal otomatik 21 oda ve tekil 7 ödül geçti. Bunlar insan oynayışı veya FPS değildir. 

### Çekirdek 11/11
| Test | Çıkış | SCRIPT ERROR | ERROR: | Süre sn |
|---|---:|---:|---:|---:|
| test | 0 | 0 | 0 | 12.9 |
| pathtest | 0 | 0 | 0 | 4.4 |
| storytest | 0 | 0 | 0 | 19.5 |
| progressiontest | 0 | 0 | 0 | 22.0 |
| roadtest | 0 | 0 | 0 | 17.4 |
| realmtest | 0 | 0 | 0 | 18.4 |
| travel | 0 | 0 | 0 | 15.6 |
| origin-test | 0 | 0 | 0 | 7.6 |
| uitest | 0 | 0 | 0 | 26.2 |
| oath-test | 0 | 0 | 0 | 7.7 |
| survey | 0 | 0 | 0 | 55.3 |

### Odak 13/13
| Test | Çıkış | SCRIPT ERROR | ERROR: | Süre sn |
|---|---:|---:|---:|---:|
| inn16 | 0 | 0 | 0 | 7.0 |
| bridge16 | 0 | 0 | 0 | 14.3 |
| forest16 | 0 | 0 | 0 | 10.8 |
| root_warning16 | 0 | 0 | 0 | 4.2 |
| vault_collision16 | 0 | 0 | 0 | 4.8 |
| bridge20 | 0 | 0 | 0 | 11.8 |
| forest20 | 0 | 0 | 0 | 10.0 |
| inn20 | 0 | 0 | 0 | 18.3 |
| vault_collision20 | 0 | 0 | 0 | 3.9 |
| root_warning20 | 0 | 0 | 0 | 13.1 |
| vault_route | 0 | 0 | 0 | 11.7 |
| road16 | 0 | 0 | 0 | 20.1 |
| collision | 0 | 0 | 0 | 24.9 |

Ham test logları, öncesi/sonrası sayısal tablo, kaynak tarifleri ve diff QA/V25_Pilot'ta.

## ENV13 (sıralı, kapsam içi)
| Aşama | Durum | Gerçek gözlem veya yöntem; sınır |
|--|--|--|
| 1 Procedural modelling | PASS | Aynı native tile ve oda geometrisi; 21 oda rotası, scope, bridge/forest regression. |
| 2 Hydraulic erosion | N/A | Su/topografya V25'te değiştirilmedi; V24 köprü geçişi aynı testle geçti. |
| 3 Instanced foliage | PASS (görsel) | Meşe örtü/rüzgâr 40/40 seçim, 12 poz; kök ve kümeler okunur. Fiziksel draw/bellek grafiği yok. |
| 4 PBR | N/A (2D) | 2D materyal rampası; gerçek 3B PBR iddiası yok. |
| 5 Surface imperfections | PASS | Koru yol/çim, zindan derzi ve taban ayrıntıları actual A/B. Koru bazı lekeler düz kalıyor. |
| 6 Golden hour | DEFERRED | Mevcut gün/gece korunuyor, day/night kareler doğrulandı; aynı dusk örneği çekilmedi. |
| 7 GI | N/A (2D) | Mevcut authored torch ve 2D gölge/ışık; gerçek GI yok. |
| 8 AO | PASS (2D) | Zindan duvar dibi, yaprak/kök gölgeleri actual A/B; collider aynı. |
| 9 SSS | N/A (2D) | Meşe yerel ışık renkleri, gerçek SSS değil. |
| 10 Fresnel | N/A | V24 su korunuyor, V25 yeni yansıma yok. |
| 11 Volumetrics | N/A | 2D torch, ekran geneli fog/glow eklenmedi. |
| 12 Wind | PASS (software fixture) | 12 ayrı poz actual motor; 9 normal/örtü key, source alpha; fiziksel hareket/sürekli kare süresi açık. |
| 13 Aerial perspective | PASS (2D görsel) | Mevcut kamera/ışık/katman; gündüz/gece, yedi harici şehir aynı. Yeni uzak sis yok. |

**AÇIK / TEST EDİLMEDİ**: Honor 200 Pro üzerinde FPS, ısınma, bellek, gerçek dokunma, insan oynayışı ve APK. Xaliora sanat kalitesi eşitliği kanıtlanmadı; beta/final etiketi yok. Sonraki önemli işler: ortak perspektifte yeni boss/karakter sanatı (kendi mekaniğini koruyarak), orman kalan düz lekeler ve dikey sapların daha anlamlı çeşitliliği, dokunmatik HUD'un telegraph örtmesi. Diğer altı bölgeye yayılmadı.
