# Çanardı V20-C → V21 kayıt kurtarma (P0)

Temel: V20-C kaynak ZIP `bb62266f684b2d6281ad4ab115807e0225d2cf2f873ae6bfd9251c3c61364e2b`. Yalnız `SaveStore.gd`, `World.gd` değişti. V21 APK sürümü ile kayıt şeması farklı kavram: V18/V19 göç yolunu ve V20 kaydını korumak için güncel kayıt adı `canardi_20.save`, şema 20 olarak kaldı. Yeni kayıt biçimi yok.

## Hata ve düzeltme
- **V20-C tekrar üretildi**: beş sentetik kayıt (20 ana, .bak, manuel, 19, 18) okunamazken uyarıdan Kayıtsız Devam → sınıf seçimi → sahne atlama → gerçek hareket → Mina etkileşimi → ilk görev alımı. Bellekte görev 1 olmasına rağmen save false; bozuk beş dosya aynı baytlar, arşiv yok. (21 kontrol).
- Yeni **Yeni kayıtla başla** düğmesi mevcut; ilk dokunuş yalnız onay ekranını açar. İptal yazmayı açmaz. İkinci açık onay sırasında bütün bilinen okunamayan kayıtlar benzersiz `user://canardi_recovery_...` dizinine kopyalanır; her dosya SHA256 ile doğrulanır. Mevcut geçerli kayıt sonradan bulunursa yeni kayıt açılmaz. Kopyalama/denetim hatasında mevcut dosyalar korunur ve kayıt engeli devam eder. Eski V18/V19 ve manuel yedek orijinalleri değişmez; ilk seçimin ardından güncel ana ve otomatik yedek yeni doğrulanmış durum alabilir, bozuk önceki baytlar arşivde kalır. Bozuk .tmp evreleme dosyaları varsa onlar da arşive alınır.
- Okunamayan V20 ana/otomatik yedek üstüne yazılmadan önce ek ayrı `.unreadable` kopyaları doğrulanır. Yeni çalışır kaydın ilk yazımında okunur otomatik yedek de üretilir. Var olan geçerli primary/backup dönüşümü korunur.
- Kayıtsız Devam hâlâ mümkündür. Böyle başlamış oyuncu daha sonra Duraklat ekranından aynı iki aşamalı akışla mevcut oturum ilerlemesini kaydedilebilir yapabilir. Sınıf seçilmediyse henüz kayıt yazılmaz; seçildikten sonra normal yazım çalışır.
- Ekonomi korumasına dokunulmadı; başarıyla kayıt başlatıldıktan sonra `save_unavailable=false`, `save_warning=false` ve normal kayıt döndüğü için mevcut mağaza kaydı engeli kalkar. Altın, fiyat, ödül veya diğer oyun kuralları değiştirilmedi.

## Kanıt
Tüm testler ayrı sentetik XDG veri dizinlerinde Godot 4.8 GL Compatibility **headless yazılım çizimi**. Gerçek kullanıcı kaydı yok. QA gerçek dokunmatik giriş yolu, sınıf seçme/intro/Mina görev düğmesi ve normal hareket/görev kaydı ile çalıştı. Fiziksel telefon veya insan oynanışı değildir.

| Senaryo | Sonuç |
|---|---|
| V20-C hata tekrar | 21/21: bozuk dosyalar, görev ilerlemesi bellekte, save false |
| V21 uyarı/onay/iptal/onay + gerçek oynama/çıkış 16:9 | 58/58 |
| Ayrı süreç açılış 16:9 | 15/15: sınıf/görev 1/konum/ana/yedek ve tüm arşiv baytları korunmuş |
| Kayıtsız devam | 19/19, dosyalar ve izin değiştirilmedi |
| Kayıtsız oturumdan duraklat/onay/çıkış | 38/38, mevcut alınmış görev kaydedildi |
| Geçerli .bak dönme | 4/4, yeni-run arşivi açılmadan asıl kayıt kurtarıldı |
| Geçerli legacy fallback, bozuk güncel/19 | 5/5, normal kayıt ve otomatik yedek tekrar oluştu |
| 20:9 onay + normal oynama/çıkış | 58/58 |
| Ayrı süreç 20:9 | 15/15 |
| Arşiv hatası (primary yolunda sentetik dizin) | PASS: açık onay sonrasında arşiv tamamlanamayınca kayıt güvenli şekilde kapalı kaldı; işaret dosyası ve legacy aynı, yedek üretilmedi |
| V18/V19 ayrı gerçek eski kaynak QA fikstürleri | İki süreç exit 0, orijinal dosya SHA256 aynı; eski 8. seviye/ödüller/eşya/yemin ve göç HP226/226 doğrulandı |

Toplam aday odak kontrolü 212 (58+15+19+38+4+5+58+15), ayrı arşiv hata ve iki gerçek eski kaynak göçü PASS. Her yakalanan motor PNG'sinde GRID 0; gerçek cihaz dosya sistemi güç kesintisi, depolama hatası (sentetik yol blokajı dışında), Android geri tuşu/fiziksel yeniden açma ve donanım performansı denenmedi. İlk V20 eski QA blocked denemesi test-only CANARDI_TEST ortamı verilmediği için origin ekranında save no-op assertion ile sonuçlandı; `before_blocked.log` saklandı. Düzeltilmiş gerçek kullanıcı yolu 21/21 tekrar üretti; değişen test beklentisinin üzeri örtülmedi. Aday testlerde bu assertion geçişi değiştirilmedi.

Görsel `Recovery_Once_Sonra.png` aynı 16:9 kamera/konumda V20 uyarı ile V21 uyarı, V21 açık onayı ve yeniden açılmış görev durumunu gerçek motor karelerinden, başlık dışında işlenmeden karşılaştırır. Ayrıca 20:9 dört ham kare dosya olarak saklandı.

Kanıt logları `logs/`; çalışma betiği `recovery_probe.gd`, hata yolunun testi `archive_failure_probe.gd`. Sentetik kayıtların kendisi proje paketine dahil edilmez. Eski dosyalara yazılmaz, kullanıcı mevcut verileri testte kullanılmaz.
