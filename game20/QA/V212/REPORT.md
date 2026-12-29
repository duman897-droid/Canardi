# Çanardı V21.2 — yol ağı, yerleşim taş dokusu, bağımsız hata denetimi
29 Aralık 2026 · Godot 4.8 · GL Compatibility · Android yatay · hedef Honor 200 Pro
## Kapsam
V21.1 kaynak ve APK korunmuştur. Bu sürüm sadece onaylı yol/yerleşim erişim düzenlemesi ve doğrulanmış hataları kapsar. Diğer bölgelerde binaların/karakterlerin özgün varlıkları yeniden tasarlanmamış, sınıflar, ustalar/yeminler, 7 şehir, kervan bağlantıları, 7 zindan, mevcut görev ve ödül kuralları korunmuştur. Gerçek kullanıcı kaydı kullanılmadı.
## Yol ve şehir
- Eski 72.776 örnekte yürünebilir boyalı ana yol 7 bağlantısız bileşendi. Son uzman motor taramasında 72.718 örnek, 71.434 geçilebilir örnek, tek 8-komşuluk bileşeni. 11 kritik kesim fiziksel engeli silmeden yeni güzergâha çıkarıldı. 182 merkez çizgisi katı engel örneği ve 288 su kenarı örneği dahil 1.284 geçersiz geniş yol maskesi örneği kaldı: bunlar sıfır örtüşme iddiası değildir. Yol ağı bağlantılıdır; bütün süs/kenar/örtüşme noktaları çözülmüş değildir.
- 5 zindan kapısı/yan kristalleri için silüet etrafında genişletilmiş rota, 3 balıkçılık yaklaşımı gerçek etkileşim menzilinde, 7 şehirde özgün yerel paletli, küçültülmüş doğal taş/plank aralıkları ve 56 bağlantı + 2 Çanardı yaklaşımı. 58/58 fiziksel hareket, 8.254 oyun adımı, 11.326 merkez ve segment kontrolü, 10.306/10.306 paver örneğinde 0 su/katı çakışması (uzman motor testleri).
- 21 landmark ve 29 kervan durağı geçerli; altı köprü korunmuştur. Dünya jenerasyonu özgün guide ile sabit tutuldu. 3.323 den ID/tür korunup tek ağaç içi doğma noktası düzeltilmiştir; uzak yüklenmiş sektörlerde katı ayak izi engeli genişletilmiştir.
## Bağımsız denetimde düzeltilen hatalar
- Mermi temas sırası geometrik mesafeye göre; dizilimden bağımsız ilk düşman, delici atış sırası korunur. Normal kılıç darbesi katı engelden geçmez. Su ve köprü geçişi, XP/altın ve beceri kazanımı korunur.
- Altı mühür şehri kendi muhafızı yenildikten sonra güvenli; eski mühür savaşı korunur. Şehrin dışında tehlike geri gelir, sınırdan içeri taşınan düşman atışı hasar vermez. HUD güvenliği gösterir.
- Birincil kayıt geçerliyse önce o açılır. Bozuk birincilde geçerli en yeni otomatik/manuel yedek seçilir; yeni opsiyonel nesil sayacı ve eski dosya zamanı uyumluluğu, arşiv kuralı aynıdır. V18/19 verisi korunur. Aynı görev etabındaki sabit şifa otu yeniden alınamaz, sonraki etap/av turlarında ikmal ve eski işaretlenmemiş kayıtlar korunur.
- Ana ve keşif haritası şehir isimleri okunur; raid, şehir ve zindan dokunma noktaları değişmez. Heybe kenar dokunuşu mini haritaya gitmez, gerçek harita tuşları korunur.
- 36 gereksiz pilot ağaç tam-saydam varyantı başlatma sırasında çıkarıldı; gerektiğinde eski baytlarla üretilir. 9 MiB nominal doku tasarrufu; 261+7 korunan doku/maskeler, 36 gecikmeli varyant ve 9/9 eş motor görüntüsü birebir.
## Kalan işler ve riskler
- Pilot bölge sınırında 52→36 px karakter ölçeği geçişi gözlemlendi. V21 talimatı diğer 6 bölgenin art ölçeğini koruduğu için tüm oyuna 52 px dayatılmadı; bütün dünya ölçeğinin tek standarda geçirilmesi ayrı görsel reformda önerilir. Köprüdeki önceki V21.1 52 px düzeltmesi korunur.
- Soğuk sektör üretimi Linux ölçümünde 39,7 ms CPU, aynı hareket adımı ~41,7 ms (diğer adımlar 0,2–5,9 ms). Sektör ön hazırlığı / bütçeli streaming sıradaki performans işi; bu sürümde kapsamı büyütülmedi.
- 182 merkez çizgisi katı invalid örneği, geniş yol omuzları ve bazı diğer dekor örtüşmeleri görsel sonraki denetim gerektirir. Hiçbir test gerçek Honor 200 Pro FPS, ısınma veya kullanıcı görsel kabulü değildir.
## ENV13 — kapsamlı kalite kontrol sırası
| Sıra | Durum | Kapsam / kanıt / risk |
|---|---|---|
|1 Prosedürel modelleme|PASS (kapsamlı motor)|Yeni yollar, 11 kesim, 58 şehir bağlantısı, deneysel harita maskesi; 182 merkez örneği açık, tam görsel kabul değil.|
|2 Hidrolik erozyon|PASS (2D yol/su sınırı)|Orijinal su ve altı köprü, 3 göl yaklaşımı; su omuzları ayrıca raporlandı.|
|3 Yapraklandırma|PASS (2D eşdeğer)|Dünya üretimi eski guide ile sabit, yeni yol üzeri dekor temizliği; 9 MiB doku azaltımı; fiziksel GPU maliyeti belirsiz.|
|4 PBR|N/A|2D orijinal piksel materyal renk rampaları; gerçek 3D PBR yok.|
|5 Yüzey kusurları|PASS (motor örnekler)|Bölgesel renk, küçültülmüş taş kümeleri ve kırık/taper geçişler.|
|6 Golden hour|DEFERRED|Yeni ışık değişikliği yok; gün ışığı sabit motor karşılaştırma, gün/gece fiziksel doğrulama açık.|
|7 GI|N/A|2D gölge/renk kontrastı, gerçek GI yok.|
|8 AO|DEFERRED|Mevcut gölge ve temas çizimleri korunur; tüm biyomlar fiziksel cihazda incelenmedi.|
|9 SSS|N/A|2D piksel sprite, gerçek SSS yok.|
|10 Fresnel|DEFERRED|Su/refleksiyon mevcut, yeni Fresnel efekti yok; gerçek telefon testi yok.|
|11 Volumetrik|N/A|Bu yol revizyonu gerçek volumetrik gerektirmez, mevcut atmosfer değiştirilmedi.|
|12 Rüzgâr|PASS (eş motor örnekler)|9/9 eş gerçek Godot raster karesi ve aynen üretilen 36 varyant; telefon süre/ısınma testi açık.|
|13 Aerial perspective|DEFERRED|Mevcut kamera/katmanlar korunur, gerçek telefon görünümü açık.|

## Birleşik kaynak ve APK kabulü
- Bağımsız final dokunmatik/joystick 35/35 her oran, 70/70 toplam; 2 px hareket örneği 4.498/4.498 geçerli ve boyalı yol çekirdeğinde. Harita 28/28; 3 göl yaklaşımı her oran. Yedi şehir merkezi, 6 köprü, 12 yaklaşım ve diğer yerler dahil 36 gerçek Godot raster karesi, bütün kareler GRID_TEST=0. Tam dünya 72.718 örnek birleşik motor taraması aynı tek bağlı bileşeni doğruladı.
- Birleşik kaynak orijinal 11 regresyon komutu 11/11 (test/story/progression/path/road/realm/survey/travel/UI/origin/oath), 12 odaklı test 12/12 (iki oranlı mermi, güvenli şehir, atlas, köprü, UI kontrol ve çarpışma/weapon); tamamı exit0, SCRIPT ERROR 0, ERROR 0. Kesin APK derleme kaynaklarının açılış→köprü→büyü→kayıt→yeniden giriş Linux testi 13+3/13+3, Android donanımı değil.
- APK paket com.muhammed.canardi, 23 / 0.21.2, ARM64, 71.936.491 B; önceki özel test sertifikası aynı 69378a49b8abffbd5589bc3ca2997ce52b96634c49b052e4a665c1afec9d4e59. SHA-256 e449b8c01bff64c8c0eeee0cb14c5d3e5890260b909883de160fa76f03ec982b. CRC, imza, QA ve anahtar dışlama geçti. Önceki şablon themed_icon kaynak uyarısı mevcut. Mevcut aynı kimlikli sürümü kaldırmadan üstüne yükle; gerçek telefon kontrolü gerekli.

- Bağımsız birleşik kayıt testleri: manuel yedek 11/11 + yeniden giriş 7/7; görev otu 15/15 + yeniden giriş 9/9; bozuk kayıt 55+14 her ekran oranı; V18/V19 eski dosya SHA değişmeden HP226/226. Ham test harness'inde 3 süreç çıkışında önceki ObjectDB/resource kullanım uyarısı görüldü (işlev testleri başarılı). Test harness'inin ses sonlanması/World disposal'ı açıkça tamamlanınca ayrı tekrarlar temiz; ham günlükler saklandı. Fiziksel Android lifecycle/audio kaynak temizliği ayrıca doğrulanmalı.
- Eski V21.1 tam kaynak ve APK korunuyor. Bu yeni ZIP yalnız önceki standalone QA/Karsilastirma.jpg kopyasını ve yeni ham ekran görüntülerini dışarıda bırakır; güncel kaynak, tüm art/audio, yeni QA kodu/rapor/loglar ve ayrı Library ekran kanıtları korunur.
