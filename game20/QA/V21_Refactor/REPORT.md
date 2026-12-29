# V21 – World teknik ayrıştırma (izole V20-C referansı)

Tam kaynak referansı: Canardi_V20_C_Godot.zip, SHA-256 bb62266f684b2d6281ad4ab115807e0225d2cf2f873ae6bfd9251c3c61364e2b. Bu rapor yalnız yapısal değişiklik hakkında; V21'in görsel, kayıt ve performans değişiklikleri birleşik kaynak üzerinde ayrıca çalıştırılmalı.

## Mimari
- World.gd: 6797→3487 satır. Tek otoriter oyun durumu, düğüm ömrü, dünya yapısı, kayıt, girdi ve yönlendirme burada kalır.
- WorldHUD.gd: 1046 satır; 35 HUD, menü, konuşma, harita, envanter ve gösterge çizim fonksiyonu. View component world üzerinden mevcut gerçek durumu kullanır.
- WorldCombat.gd: 837 satır; 36 savaş davranış fonksiyonu. Hasar, savunma, temel ve özel saldırılar, hedef, düşman/mermi hareketi, skill VFX, ganimet ve zindan dalgaları; aynı state ve parametreler.
- QA/WorldQA.gd: 1880 satır; 48 test/film metodu, CLI yaşam döngüsü ve grid kontrolü dahil. QA/* mevcut export exclusion içinde. Önceden test-only olarak kullanılan change_class/trained_fixture gövdeleri de QA'ya taşındı. Kaynak ağacında mevcut QA çağrıları aynı public wrapper üzerinden çalışır; release'de dosya yoksa güvenli şekilde yüklenmez. Üretim World/HUD/Combat/Painter içinde assert veya frame.save_jpg/png yok.
- Painter.gd: mevcut çizim pipeline'ı korunur; yalnız QA-only grid assert ve CLI film/test flag başlangıcı taşındı. Yazılımsal karşılaştırma çizim yolu hâlâ kaynakta ortak Painter davranışına bağlıdır; bu bir ekran kaydetme/film komutu değildir.
- 35 + 36 fonksiyon gerçek ayrı RefCounted bileşenlerinde. Döngüsel script bağımlılığı yok; açık World sahibi. Aynı public metod arayüzü ve tek state korunur; bir miktar forwarding/dinamik dispatch maliyeti olabilir, cihazda ölçülmedi. Bu tam ECS/durum servisleri reformu değildir.
- split_world.py birleşik kaynak üzerinde mevcut yöntem gövdelerini alır; V20-C'deki eski gövdeyi ezmez. Modül listesi, owner alanları, üst sınıf işlevleri ve gerekli QA yaşam döngüsü ankrajları doğrulanır. Baseline yeniden üretimi beş çıktı için cmp=0. Aynı scripti bir kez entegre V21 World.gd üzerinde uygulayın; sonra Godot import, parser ve tüm testleri yeniden çalıştırın.

## Gerçek doğrulama
- 11/11 V20-C yerleşik CLI test grubu exit 0, 0 SCRIPT ERROR, 0 ERROR. İlk denemede owner mini ImageTexture ile Godot builtin mini() ismi çakıştı; düzeltildi, eski hata çıktıları failed_initial/ ve regression/ içinde muhafaza edildi. Son testler final_regression/, FINAL_SUMMARY.txt içine ayrıldı. Son küçük düzenleme, QA configure'ı prepare() önüne koyarak önceki offline çizim başlangıç sırasını koruyor; final_order_test.log yeniden ana görevi aynı 220 TP/162 altın/46 vuruş ile doğruladı.
- 21 gerçek savaş odası, 7 tekil zindan ödülü (V18 normal input traverse probe) başarıyla geçti; vault_traverse.log.
- V20-C ile aynı kamera/zaman/konum: 16:9 4/4 ve 20:9 4/4 görüntü PNG ve çözümlenmiş RGBA byte olarak birebir. frame_compare.log, world16.log, world20.log. Bu gerçek Godot yazılımsal çizimi, fiziksel telefon/GPU testi değil. Grid sapması bu çekimlerde sıfır.
- Android preset PCK (APK değildir) export exit0, 40,006,976 byte SHA c58d0f5ba9863824b5fa6d19a6093e72e657a8771d637bef9b83b7b7952599eb, export manifest/log QA/ altında 0 file, QA/WorldQA.gdc ve remap yok; WorldHUD.gdc ve WorldCombat.gdc var. pack_entries.log. Normal --main-pack --quit-after 10 exit0; bir çıkışta ObjectDB 8/resource4 uyarısı görüldü, ilk paket boot temizdi; kaynağı ayrıca raporlanır. Bu süreç native Android başlatma, APK imzası, performans veya fiziksel dokunmatik kanıtı değildir.
- Fiziksel Honor 200 Pro FPS/ısınma/ses/GL GPU ölçümü yapılmadı. Nihai entegre APK'da dosya listesi ve işlev kontrolü yeniden yapılmalı.

### Çıkış uyarısı karşılaştırması
3 izole, normal kısa boot/quit tekrarında önceki V20-C kaynak 2/3 ve ayrıştırılmış PCK 2/3 aynı 8 ObjectDB/4 kaynak uyarısını verdi; kalan birer tekrar temiz. Verbose kayıtları her iki tarafta da music_town.ogg / amb_valley.ogg AudioStreamPlaybackOggVorbis, OggPacketSequencePlayback ve kaynaklarını gösteriyor; yeni HUD/Combat/QA nesneleri değil. Her çıkış 0 ve SCRIPT ERROR yok. Mevcut ses backend'inin kısa zorunlu çıkış yarışı; bu refactor bunu düzeltmiş veya yeni yaratmış olarak gösterilemez. shutdown_repeat.log. Gerçek Android normal kapatma/çıkış ölçülmedi.
