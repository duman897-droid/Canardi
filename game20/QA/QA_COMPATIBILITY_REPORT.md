# V13 bağımsız uyumluluk denetimi

İncelenen kesin V13 World.gd SHA256: `8c5fe4c26ffb2b210c63abc8f57bbe5bb44d3fcc3a9622c24237491bbfa0b29f`. Gerçek kullanıcı dosyası yok; test XDG dizinleri ayrıdır.

## P1 – V12 kazanılmış hibrit kökleri puan sıfırlamasında kayboluyor
V12'nin belgeli geçerli Lv5 hibrit QA kaydı üretildi: [0,14,7,23], loadout [0,2,1]. V13 doğru şekilde Lv5 ve üç kökü yükledi (XP535). Normal portre → iki kez sıfırla → eski Kılıç, Ayaz, Avcı düğümleri, üçüncü düğüm "Yeni yol için Sv. 7 gerekli." uyarısı ile reddedildi. Bu eski kazanımın geri alınabilir puan sıfırlamasında yeniden öğrenilmesini engelliyordu.

## P1 – V12 düşük seviyede edinilmiş özel/nihai beceri sıfırlamada kayboluyor
Gerçek V12 yeni oyun, başlangıç slaytı atlanıp portre/yol kökü normal girişle Avcı alındı (Lv1, XP0, [7], [1,1,1]). V13 üç beceriyi yüklüyor; puan sıfırlayıp Avcı kökünü yeniden seçince önceden kullanılabilen özel Sv2, nihai Sv3 gerekçesiyle kilitleniyordu.

## Yalnız uyumluluk yaması
- `legacy_roots` yalnız yüklenmiş ve aynı anda V13'ün yeni seviye kapasitesini aşan mevcut kök sahipliğini saklar. Normal yeni oyun ve sadece eski respec geçmişi bu istisnayı kazanamaz.
- `known_skills` daha önce öğrenilmiş becerileri saklar. İlgili kök sahibi olmadan bu yetki kullanılamaz.
- Özgün puan, seviye, yetkinlik, savaş ve köy konumu kuralları aynıdır. Yeni ödül/TP verilmez.

## Doğrulama (Godot 4.8 headless)
- `logs/reset5.log`: gerçek V13 geçerli eski profil normal dokunmatik tam sıfırlama, yeni kayıt.
- `logs/relearn5.log`: ayrı süreçte yeniden yükleme, dört eski düğüm ve karma beceriler yeniden seçildi; 1 puan kaldı, yetkinlik sıfır. PASS.
- `logs/low.log`: gerçek V12 seviye1 seçimindeki iki beceri reset sonrası tekrar öğrenilir; sahipsiz diğer okul hâlâ kilitli. PASS.
- `logs/fresh.log`: yeni gerçek açılış/Mina/ilk kök/sıfırlama/ikinci seçim. Önceki kök bilinse de Sv4 kapısı ve koru özel-beceri kilidi korunur. PASS.
- İki V12 kaynak dosyasının SHA256 özeti değişmedi. Yalnız QA test dosyaları ve ayrı V13 kayıtları yazıldı.
- Kaydın mevcut FILE.WRITE kesinti dayanımı doğrulanmadı; arıza enjekte edilmedi. Telefon, GPU ve fiziksel ekran performansı kapsam dışı.
