# Çanardı V20 A — P0.4 ve P0.5

## Doğrulanmış kök neden (tam V19, SHA256 b5dd11b4c5deea9012cac38c3b0e22f082b82caa0934f54fab72c7fed7fba3be)

- `World.gd fight(dt)`: `field_enemy` için `move_field` varken, ana görev yaratıkları `e.p += velocity*dt` ile hareket ediyordu. Ana görev canavarları katı portal/ağaç ayak izi içine giriyordu. V19 taş portal sınırı (2309,665,162,53): kurt x2279'dan x2450.736'ya geçti. İnce gerçek ağaç gövdesinde x1975'ten x2064.602'ye geçti. Beş özgün görev doğma noktası başlangıçta geçerli; spawn koordinatına müdahale gerekmedi.
- `World.gd fight(dt)` düşman mermileri, `update_fx(dt)` oyuncu ok/büyü mermileri yalnız zindanda hareket sonu `valid` kontrolü yapıyordu. Açık dünyadaki katı ayak izini geçebiliyor; yüksek hızlı mermi ince zindan sütununu da bir karede aşabiliyordu. Ayak izinin dışında ve su üstünde vurmak zaten çalışıyordu.

## Değişiklik

- `World.gd` ana görev ve diğer yaratıklar ortak `move_field` / `move_safe` ile hareket ediyor. 4 birim alt adım, mevcut yanal kayma ve yürüyüş ölçümünü koruyor. Görev doğmaları, takip hızı, saldırı ve ödül değerleri değişmedi.
- `Frontier.gd` `projectile_rect_entry` / `projectile_barrier`: mevcut açık dünya katı ayak izlerinde kesin segment-dikdörtgen ilk giriş kesri; yüklü dış sütunlardaki ağaç ayak izleri dahil. Su testi özellikle yok. Zindan çevresi ve sütunları korunuyor. Hedef ile temas noktası arasında katı ayak izi varsa hasar yok. Katı engel arkasındaki mermi ve hedef açılmıyor. Düşman mermisinin önceki açık yol uç nokta isabet hesabı değişmedi. Oklar/büyü önceden kullandığı swept hit kontrolünü sürdürür.
- 2 kaynak dosyası değişti. Asset, bölge, görev, ekonomi, kayıt, beceri hasar katsayısı değişmedi. Yeni pathfinding yok; engellere çarpan düşmanlar gerektiğinde durur veya mevcut kayma ile yana ilerler.

## Aynı odak testi (normal oyun fonksiyonları, bağımsız sentetik yerleşimler)

Godot 4.8 headless, gerçek World sahnesi, hazırlanmış oyun durumu, birebir aynı fixture. V19 6/20, V20 20/20. V19 geçerli olan altı kontrol (açık ok/düşman isabeti, su üstünde ok/düşman isabeti, normal zindan sütunu ve oda sınırı) V20'de de geçti.

- Portal peşinde kurt x2450.736 -> x2308.867; hiçbir kare katı ayak izi içine girmedi.
- Ağaç peşinde kurt x2064.602 -> x2004.867; hiçbir kare katı ayak izi içine girmedi.
- Normal saldırı aksiyonu ile ok, uyarı/ateş döngüsü ile yarasa mermisi; portal kapağı hasarı engelledi. Gerçek köy evi ve ağaç gövdesi iki yönde de koruma sağladı.
- Uzun tek karede ok, büyü, düşman mermisi; katı engelin iki ucunu aşamıyor. Zindan sütunu da swept testten geçti.
- Segment hesaplama sınırları 7/7; ayrı testte beş özgün görev yaratığının doğma noktası geçerli.
- `collision_probe.gd`: CANARDI_TEST=yes FILM=<varsa çıktı klasörü> EXPECT_FIX=yes godot --headless --path <proj> --script <mutlak QA/V20/collision_probe.gd yolu> -- --grid-check. V19 için EXPECT_FIX=no, aynı dosya. Ayrı XDG_DATA_HOME/config/cache kullan. `collision_geometry_probe.gd` ve `collision_spawn_probe.gd` ayrı odak testleri.
- V20 odak testi ayrıca 9 dünya grid kontrolünde 0/186624 bozuk piksel kümesi verdi. V19/V20 gerçek Godot yazılım görüntüleri eşleşen konumlarda `captures/before` ve `captures/after` (dış teslim klasörü). quest_end, tree_chase ve bow_cover somut kanıt. Görüntüler insan oynayışı veya fiziksel Android görüntüsü değil.

## Geriye dönük testler

11 özgün test çıkışı 0, SCRIPT ERROR yok: test, storytest, progressiontest, pathtest, roadtest, realmtest, survey, travel, uitest, origin-test, oath-test.
- Ana görev tam rota: CHILDREN_RETURN_OK, 220 XP, 162 altın ve bir kez ödül; QUEST_BOSS_REWARDS_RESPAWN_OK.
- V18'deki `vault_traverse.gd` bağımsız normal input/aksiyon testini tekrar çalıştırdık: 21 oda / 42 düşman / 7 bir kez ödül; mevcut kayıtlı V18 final simülasyonundaki 21 savaşın süre/minHP/uyarı sayısı ve 7 ödülün tick/strike sayıları byte-byte aynı (29 satır). Bu insan oyun dengesi ölçümü değildir.
- ilk odak testinde görüntü sonrası ok engel nedeniyle 9. karede silinmişti; yanlış launch assert'i 6. karede gerçek launch anına alındı (koruma beklentisi aynen). İlk storytest CANARDI_TEST=yes nedeniyle açılışını atladı; gerçek test ortamı olmadan tekrar geçti. İlk UI komutu FILM verilmediğinden ekran çıktı hatası; ayrı var olan FILM klasörü ile tekrar exit0, 0 ERROR. İlk olumsuz loglar korunur; kaynak/özgün test beklentileri değiştirilmedi.

## Kapsam / sınırlamalar

Oyun alanının yüklü çarpışma ayak izleri kontrol edilir; dışarıdaki atıl mermiler için ayrı dünya navigasyonu eklenmemiştir. Kapalı alan ayrı geometrisi korundu. Mobil gerçek FPS, 20:9 native GPU, insan oynayışı ve performans karşılaştırması bu P0 çalışma kolunda yapılmadı. APK oluşturulmadı. Diğer P0 maddeleri ana entegrasyon kapsamıdır.
