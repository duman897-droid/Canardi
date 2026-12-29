# Çanardı V21.2 — 7 şehirde taş yollar ve erişilebilir meydanlar

**Kaynak:** V21.1 (ana paket SHA256 2605693ab39f9cbc03c57f5fe165d7a5e86c73ff84fd3ef0a1f163dd863b4ec4; World.gd SHA256 8f27bd9ed554e9dcf2f4b7c2c2ee37362bdb30012dde1f15bb25f23362546169). İzole yol/sanat yaması. Bina, görev, portal, köprü, engel, kayıt, NPC yolu, atlas ve hareket mantığında **bu alt yamada** değişiklik yok. Ayrı yol işçisi yeni guide/dirt dolanımlarını entegre eder.

## Düzenleme
- Eski 7 sert geometrik taş/tahta haç plakası yerine bütünü koruyarak **7 ayrı özgün doğal zemin kaplaması**. Her şehirde mevcut malzeme karakteri: Şafak kireçtaşı; Yeşilhisar yosunlu taş; Buz Tacı açık mavi buz taşı; Sazliman ıslak toprak/taş bağlantı + ahşap meydan; Kehribar sıcak terracotta; Güneşhan kumtaşı; Külkemer füme bazalt. Küçük yıpranmış motifler mevcut kimliği destekler; dış oyun varlığı kopyalanmadı.
- 10–12×8–10 doğal piksel hücreleri (20–24×16–20 dünya pikseli; değişken ve kırık taş kenarı, 5 malzeme tonu, üst-sol kenar aydınlığı, alt-sağ gölge, dar toprak derzi, geçişte seyrek küçük çakıl). Çanardı eski büyük organik taş dokusunun ölçeği korunur. Sazliman ahşap merkez, taş çevre.
- 7 şehirde **56 güzergâh**: 4 ana yön (20 gerçek dış guide bağlantısı/8 dış çıkış olmayan yönde gerçek ev önü) +4 mevcut bina/pazar önüne yaklaşım. Guide G≥80 dış sınır bileşeni örnekleri ve dışa devamlılık kullanıldı; olmayan yönde çime giden sahte kapı çizilmedi. Şafak kuzey taş kolu yeni cut9 dirt dolanımına varmadan doğal seyrelir; eski kesilmiş bölümün üzerine taş çizilmez. Çanardı'da değirmen doğusundaki cut11 yeni koordinatlarını takip eden dar kuzey ve usta arkasındaki seyrek güney taşı-toprak geçişi. Mevcut fountain/market/mentor ve tüm diğer anchors aynı.
- İlk denemede kuzey Şafak eski dirt çıkmazına taş boyanmıştı; gerçek karede yakalandı ve dış bağlantı bileşenlerine göre rota uçları düzeltildi. Taş hücreleri ayrıca görsel kontrolden sonra %15–20 küçültüldü. Eski merkezdeki kısa dirt çıkmazı bu yalnız taş yamasında silinmedi; normal ev çevresi yerel dirt cephe geçişi kalabilir. Yeni dolanım ve toprak boyası diğer worker kapsamı.
- World.gd yalnız render: eski cityPlaza çağrısı yerine kamera görünümüne bağlı draw_city_roads(); 7 şehir +2 starter patch. Biome değişirken görünür meydanın aniden yok olması engellendi. Native 2×2 örnekleme, 7 kaplama 680×500, starter iki küçük kaplama; tek seferli önbelleğe alınan texture, runtime A*/mask üretimi yok. Kaynak PNG maliyeti yaklaşık 1,4 MB, açılmış 9,64 MB RGBA kabaca; cihaz gerçek belleği/FPS ölçülmedi.
- Eski **1202 PNG** bire bir korunur; **9 yeni PNG** (1211 toplam), SHA ve dim 9/9. Frontier.gd, Land.gd, Painter.gd, WorldCombat.gd, WorldHUD.gd, SaveStore.gd, GameAudio.gd, project.godot, export ve World.tscn byte-identical. Geometry dumper, üretici, gerçek route/alpha probe ve kaynak geometry/detour kayıtları QA/V212_CityRoads altındadır.
- FreeGameAssets birinci kaynak kontrolü https://www.freegameassets.com/pixel-fantasy-textures (taş, kum, ahşap katalogları). Tekrarlanan dış hazır texture yerine oyun kamerası/fiili rota/renk ve mevcut özgün piksel sanatına göre native paver geometrisi yerelde üretildi. Dış asset indirilmedi veya kullanmadı.

## Kanıt
- **58/58 gerçek hareket rotası**, 11.326 merkez/ara kesit collision sample, 0 hata, 8.254 normal World.game() adım, 25.862,97 dünya birimi hareket. Her rota başlangıcından sonra teleport yok, 7 şehirde 56 rota ve Çanardı iki yaklaşım. QA/final_route.log. Yalnız bu izole source (entegre guide işleri ayrıca test).
- **10.306/10.306 gerçek görünür paver sample** (valid ve cell güncellemeleri; 5 native piksel aralıkla), **0 katı/su çakışması**, 9 overlay. Kaynak üretim de tüm alpha>0 pikselleri gerçek dump collider +4 margin ve istasyon slab'ına karşı sıfır çakışma şartıyla üretir.
- 15 eşleşen açı ve konum her 16:9 +20:9; 30 actual final Godot yazılımsal kare, tüm **GRID_TEST 0**. Baseline 20:9 daha önceki tam exact audit ve 16:9 yeni exact baseline. Test logunda SCRIPT ERROR yok. 7 şehir karşılaştırması + 5 bağlantı yaklaşımı ve yakın 16:9 detay karşılaştırma sheet'leri.
- Üretici yeni taşların geometrisi/açıklığına göre mevcut guide/dünya koordinatlarını okur; diğer biome'ların tamamı sanatça yenilenmedi, yalnız onaylanan taş yollar. Telefon performansı, grafik GPU/bellek, gün/gece/hava animasyonu özel test edilmedi. Gerçek Android cihaz testi yok.

## ENV13 sıralı (yol kapsamı)
1. Modelleme: PASS (2D özgün zemin, gerçek 58/58 rota ve 10.306 maske noktası; yeni fizik/model değil).
2. Hydraulic erosion: N/A (2D taş yol; su kesimlerinde renderer maskesinde 0 çakışma).
3. Instanced foliage: DEFERRED (mevcut bitki değişmedi; GPU/biome hareket analizi bu dar görevde yok).
4. PBR: N/A (2D native renk kümeleri).
5. Surface imperfections: PASS (irregular cobbles, 5 materyal tonu, küçük seyrek uçlar, 30 eşlenmiş gerçek kare).
6. Golden hour: DEFERRED (sabit gündüz test fixture, ek gece performans testi yok).
7. GI: N/A (2D oyun; gerçek GI yok).
8. AO: DEFERRED (var olan bina gölge katmanı korunur; yeni fiziksel AO yok).
9. SSS: N/A (taş/ahşap 2D).
10. Fresnel: N/A (paver üzerinde yansıma yok; mevcut su efekti değiştirilmedi).
11. Volumetric light: N/A (yeni ışık/sky değişikliği yapılmadı).
12. Wind: DEFERRED (bitki hareketi değişmedi; özel hareket testi yok).
13. Aerial perspective: DEFERRED (2D yerel harita, gerçek cihaz görüntüsü ve atmosfer derinlik ölçümü yapılmadı).
