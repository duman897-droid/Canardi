# Çanardı V18 – Yedi Zindanın Odaları

## Kaynak ve sınır
13:44 TRT devir: GPT'nin son doğrulanmış paketi Canardi_V17_Godot.zip (51041134 B). İzole game18 kopyasında Frontier.gd + World.gd ve 42 özgün piksel çizimi değişti. Land, Painter, dünya şehirleri, sınıf ağaçları ve yeminler değiştirilmedi. FreeGameAssets'ın pixel-fantasy-textures ve pixel fantasy model katalogları kontrol edildi; halihazırda bu projeye uygun katmanlı 640×352 oda kiti bulunmadığı için özgün ayrık piksel çizimi seçildi. Kaynak: ART_PROVENANCE.json. 
- 7 zindan × 3 ayrı oda; iki yürünebilir kuzey geçidi ve güney çıkışı. Kapı açılmadan sonraki oda doğmaz. Sütunların zemin ayak izi bir fiziksel engeldir, doğrudan mermi hareketini keser; alan büyülerinin etki alanı korunur.
- Muhafız temel canı 160→280, adak 120→210; oran korunur. Bölgeye bağlı öfke uyarısı, kısa elit buz kilitlenmesi, muhafızın her isabette geri itilmemesi. Normal düşman temel dengesi değiştirilmedi. Mühür ödülü miktarı, nadirlik, XP/altın, bir kez kazanılması değişmedi. Ara ilerleme terk/ölüm veya kapatmada başlangıç girişine dönme V17 davranışıdır.
- V17 ve V18 aynı Batık Mezar, 16:9, oyuncu koordinatı, kamera, sınıf, 14. seviye, 379 can ve iki düşmanla eşleşen Godot yazılım görüntüleme çıktısı. Gerçek fiziksel GPU/Android ekran görüntüsü değil. 7 son oda ve Batık Mezar üç oda gerçek oyun koduyla çalışan Godot yazılım çıkışı. Ortak 2×2 piksel grubu 12 kayıt + eşleşen karşılaştırma 2 yazılım karesinde hatalı grup 0/186624.
- vault_traverse.gd: geçerli önerilen seviye/nadirliği olan ayrı sentetik karakter, bölgeye göre sınıf (Savaşçı/Okçu/Büyücü), normal game() hareketi/saldırı/yetenek/kaçınma/iksir ve gerçek InputEventScreenTouch etkileşimi. Doğrudan damage çağrısı veya ölümsüzlük yok. 21 oda /42 düşman, yedi tam ödül birer kez, çıkış/tekrar giriş kontrolü, merkezi koridor ve sütun merkezleri kontrolü geçti. Gerçek oyuncu değil, sabit adımlı simülasyon. Önceki yeni oda pilotundaki muhafız süreleri 2.23–6.67 saniye, son ayar 4.63–10.27 simüle saniye (aynı fixture/rota; V17 ile doğrudan karşılaştırma değildir). Otomatik oyuncu güçlü beceriler kullanır; oyun süresi/dengesi insan testi değildir.
- V17'den aktarıma ayrı normal engine kaydıyla 3 süreçte test: örnek Okçu, yemini, başlangıç seti, bitmiş bir zindan ve 222 altın; V18 yeni dosyaya yazdı, zindan yarısında kayıt ve açılış doğru girişte devam etti. V17 SHA değişmedi (404fb5c7d0cd356d31e33774f12f2773e8ecc159acfcc35905015292e85f6948).
- 10 mevcut suite exit 0: oath-test, origin-test, storytest, progressiontest, pathtest, roadtest, realmtest, travel, survey, test. Eski realmtestte görülen 3 dalga koşulu aynı; yalnız yeni tasarımın gerçek kapı geçişi eklendi. Tarihsel V17 logları korunmuş. Final kaynak ve APK'dan çıkarılmış 2008 exact resource dosyalarıyla 21 oda testi aynı savaş sonuçlarını verdi. APK imza v2/v3, 16 KiB zip hizalama, ARM64, API24–36; SHA256 56dd2a9ad73a650295b181bf3bd63b2d57f984a9630d7d2356e0c08c34193b37. Fiziksel yükleme/Android FPS yok, native 20:9 yok. Editör import aşamasında snapshot dizini erişim uyarısı ve bir ilk parse hatası oluştu; parse düzeltilip import/export tamamlandı, son oyun loglarında hata yok.

## ENV13 (sırayla; kapsam zindan)
| # | Aşama | Durum | Kapsam ve kanıt / sınır |
|---|---|---|---|
| 1 | Procedural Modelling | PASS | 21 ayrı oda malzemesi, 7 eşleşen bölge, merkezi 10 birim örneklerle açık geçiş, 21 normal dövüş ve kapılar. Godot yazılım görüntüsü. |
| 2 | Hydraulic Erosion | N/A | Kapalı yapılar; gerçek arazi/su sistemi değişmedi. |
| 3 | Instanced Foliage | N/A | Kapalı taş zindan; kök/yosun sabit doku, yeni yaprak yok. |
| 4 | PBR Materials | PASS (2D eşdeğeri) | Ayrık taş/duvar/yansıma renkleri ve sol üst kenar ışığı, normal map/PBR değil. |
| 5 | Surface Imperfections | PASS | 7 ayrı malzeme motifi, çatlak ve basamaklar; 2x2 piksel grubu hatası 0. |
| 6 | Golden Hour Lighting | N/A | Kapalı yeraltı ortamında güneş açısı uygulanmaz. |
| 7 | Global Illumination | PASS (2D yaklaşım) | Dört yerel, ayrık sıcak ışık dokusu ve küçük hareketli alev; gerçek GI değil. |
| 8 | Ambient Occlusion | PASS (2D) | Sütun tabanı ve gölge; sıralama; eşleşen yazılım karesi. |
| 9 | Subsurface Scattering | N/A | Katı taş/metal, gerçek deri ve yaprak etkisi değişmedi. |
| 10 | Fresnel Reflections | DEFERRED | Batık mezar ıslak taş ve sığ dekor yansıması çizilmiş; kamera açısına tepki yok. Gerçek fresnel iddiası yok. |
| 11 | Volumetric Light | N/A | Küçük yerel ışık; duvarı geçen sahte volumetrik sis uygulanmadı. |
| 12 | Wind Animation | N/A | Kapalı odalarda bitki/bez yok; mevcut alev animasyonu t ile çalışır. |
| 13 | Aerial Perspective | N/A | Tek ekran kapalı oda, uzak hava perspektifi gerekmiyor. |
 
Fiziksel Android/20:9 ve native GPU performansı açık. Oyuncunun görsel kabulü ve insan oynayış dengesi açık. Sonraki içerik: oda planlarını daha fazla asimetrik çeşitlendirme, zindan içi özel olaylar, şehir iç mekânları/NPC görevleri; yalnız APK kullanıcı isteyince.
