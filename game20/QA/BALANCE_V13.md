# Çanardı V13 — savaş zorluğu, hız ve XP (ayrı pilot)

Temel: Canardi_V12_Godot.zip, Godot 4.8 GL Compatibility. Yalnız World.gd oyun dengesi ve test senaryosu. Patch `balance.patch`, öncesi/sonrası probe `probe.gd`. Gerçek kullanıcı kaydı kullanılmadı. GPU/Android test edilmedi; aşağıdaki süreler 60 Hz sentetik oyun adımı, fiziksel oyuncu/FPS değildir.

## Seviye ve ödüller
- Lv1→2 ve Lv2→3 = 100 TP (açılış eğitiminde değişiklik yok). Sonraki gereksinim artışı 25→45 TP/seviye. Lv3→4 125→145, Lv10→11 300→460, Lv20 toplam eşiği 5725→8785.
- Alan avı oyuncudan en az üç seviye düşükse TP yaklaşık %45, beş düşükse %16 (minimum 3/4). Görev, kamp, muhafız ve sandık ödülleri değişmedi. Kayda bir defalık `level_curve=13` işareti yazmak için entegrasyonda `migrate_level_curve()` normal eski kayıt okumasından hemen sonra, yol bütçesi/hp kurulmadan önce çağrılmalı. Eski seviyeyi ve aynı seviye çubuğu oranını koruyarak TP'yi yeni eşiğe çevirir; lvl20 üzerindeki TP korunur.
- 20 seviye × 5 oran = 100 migration örneği, seviye aynı ve TP oranı farkı <0,51 yüzde puan, ikinci çağrı idempotent. Bu helper testidir; birleşik kaydet/yükle entegrasyonu ana ekipte doğrulanmalı.

## Canavarlar
- Alan düşmanı lv1 HP70→76 ve taban yakın 14→17; lv10 HP153→170/yakın 32→43; lv20 HP246→275/yakın 52→72. Örnek 80 tabanlı lider lv10 HP333→408/yakın42→64, lv20 HP533→660/yakın69→107. Artış saldırı riskine odaklanır, sadece can süngeri değildir.
- Normal menzilli saldırı küçük yayılımlı üç mermi, lider/mühür muhafızı fazına göre 5/8 radyal mermi; okunabilir telegraph, düşük can evresinde daha kısa bekleme. Yüksek seviye uyarı devam ederken aynı anda üç takip eden düşman sınırı artık aktif uyarıyı yarıda kesmez.
- Ana görev düşmanları seviyeleri görünür (ilk av Sv1, boss Sv2). Alan dışı ilk düşman uyanış mesafesi 315→430, vurulunca 540; köprünün güvenli köy sınırı korunur. Boss uzak oyuncuya mermi ile yanıt verir; 520 HP aynı. Mermi hızı185→204, yakın taban32→34, seviye2 katkısı mevcut hasar formülünde +2, uyarı süresi korunur.
- İlk kamp actual raid spawn + basic-only normal saldırı: V12 54 can kaybı, V13 101 can kaybı, 130 maksimum; ikisi tamamladı. V13 üç kaçınma ile 0 kayıp ve dört düşman devirdi. Aynı Lv3 oyuncu Lv20 kampta hiç kaçınmazsa V12 272 adımda/1 öldürme ile öldü, V13 124 adımda/0 öldürme ile öldü. Ölümde ev dönüşü HP doldurduğundan son ölüm darbesi toplam HP kaybı ölçümüne dahil değil.
- Lv2, 360 birim uzakta duran okçu boss testi: V12 boss hiç hareket etmedi, hiç saldırmadı, can kaybı 0. V13 boss 304,5 birime kadar yürüdü, 5 saldırı hazırlığı, oyuncu 81 can kaybetti ama kazandı. V13 kaçınmalı test 4 saldırı hazırlığına rağmen 0 can kaybıyla kazandı. İki koşulda normal `game` / `action` / mermi isabeti çağrıları; doğrudan hasar enjeksiyonu yoktur.

## Hareket
- Gerçek köprü doğrultusunda 60 adım: yürüyüş 187,998 (aynı), sprint 334,995→292,002 (%12,8 daha kontrollü), atılma85,499 (aynı). Sprint adım ritmi gerçek gidilen yola bağlı; dövüş/nişanda koşu ritmi yanlış kullanılmaz.
- Ayrık gerçek harita koridorunda 12 fight adımı: hızlı kurt 116,997→139,995; yarasa70,005→87,993; bandit87,993→109,995; zırhlı92,007; büyü/magma87,993 aynı. Eski yoğun üç düşman ayrışma hızı233,994; yeni110, gerçek hız üst sınırı. Hareket yoksa (test stun) gait değişmez ve hareket bayrağı kapalı. Muhafız üsse teleport değil kademeli yürüyüşle döner.
- Alan hareketi karakter sprite animasyonunda mesafeye bağlı gait seçimi; yeni çizim değil; gerçek GPU/telefon sahne görüntüleri yok. ENV13 diğer ortam özellikleri değiştirilmedi; bu görsel kabul ana ekipte açık.

## Test
`CANARDI_TEST=yes godot --headless --path <project> --script res://balance_probe.gd` (probe.gd kopyalanır), ayrı XDG, gerçek kullanıcı kayıt yok. V12 ve V13 tam çıktı `logs/{base,game}_probe.log`.
`CANARDI_TEST=yes godot --headless --path <project> -- --test`: quest, boss, geri dönüş/ödül tekilliği; final q5, TP220, coin162, ore0, pot2, blade2, 25 vuruş; önce 26. `logs/game_test_final.log`.
`godot --headless --path <project> -- --pathtest`, `--storytest`, `--survey`, `--travel`: son sonuçlar `logs/game_*_final.log`. İlk storytest çağrısında yanlış CANARDI_TEST=yes env intro atlatıp beklenen assertion düşürdü; negatif kanıt `logs/game_storytest_wrong_env_retained.log`, doğru env ile geçti. Eski kaynak değiştirilmedi.
