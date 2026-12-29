# Çanardı V13 – Doğal uzmanlaşma (izole aday)

## Değişen davranışlar
- Aras tek kahramandır. Yeni oyun temel kesik, atılma ve iksirle başlar; özel ve nihai yetenekler korunur fakat kilitlidir. Mina'nın av görevini kabul etmeden hiçbir yol satın alınamaz.
- Köyde birinci yol seçildiğinde yalnız o yolun temel saldırısı öğrenilir. Kılıç, Avcı ve Ayaz'ın diğer iki becerisi o andan itibaren sadece önizlemedir. Koruda dört zorunlu yaratığın yenilmesi ve 2. seviye ile özel; Boran'a taşları teslim edip özü işlemek ve 3. seviye ile nihai beceri ayrı ayrı seçilip öğrenilir. Öğrenme savaş dışında.
- İkinci yolun kökü 4. seviyede, üçüncüsü 7. seviyede açılabilir; eğitim köyde başlar. İsteyen tek yola odaklanır, isteyen ileride dokuz beceriyi karma kuşanır. Özgün üç tını artık gerçekten öğrenilmiş farklı becerileri gerektirir. Kilitli dokunmatik/klavye girişleri ne nişan/kuyruk ne bekleme süresi üretir; HUD, yol ağacı ve ustalık nedenini açıklar.
- Öyküdeki görevler, kahraman görseli, eşyalar, ödüller, düşman verileri ve güç formüllerine dokunulmadı. Puan iadesi yalnız köyde, savaş dışında; mihenk taşları kalıcı, beceriler yeniden seçilir.
- Ayrı `canardi_13.save` dosyasına geçiş, önce `canardi_12.save` ve sonra daha eski V11…V5 fallback. Eski sürümde zaten kuşanılmış olan beceriler kaybolmaz. Yeni kayıt aşama/öğrenme durumunu saklar, yeniden seferde görev aşamaları geriye gitse de eğitim kaybolmaz.
- Entegre dengede diğer uzman tarafından sağlanan `migrate_level_curve()` çağrısı, `init_training(loaded_progress)` öncesine eklenmelidir. Bu çağrı bu izole pilotta tanımlı değildir.

## QA
- Godot 4.8 headless: `--progressiontest` yeni temiz, offline oyun başlangıcı. Açılışı dokunmatik atla, kilitli beceriler, normal harita hareketi + Mina, ilk yol, dört zorunlu düşman yalnız temel saldırıyla, özel beceri ayrı öğrenilir, gerçek Boran/öz, 2. seviye nihai kilidi, gerçek boss+temel/özel savaş, 3. seviye nihai öğrenim ve etkinleştirme. İki PASS satırı.
- `--pathtest`: önce eski yol ağacı sentetik fikstürünün açık aşama başlangıcı, 3/4. ve 6/7. seviye kök kilitleri, 27 gerçek fonksiyon yük dizilimi, zirve/puan iadesi/çapraz yollara ilişkin orijinal kapsama. Kullanıcıya açık normal yol kodunda test bypass yok. Fikstür değişiklikleri, becerilerin kademeli açılması nedeniyle gerekli; V12 orijinal dosya ve eski loglar saklıdır.
- Native GPU, gerçek telefon, insan oynama süresi test edilmedi.
- İlk iki test ithalat tamamlanmadan açıldı ve doku bulunmadı; başarısız loglar ayrı sıkıştırılmış dosyalarda saklı. Geçerli testler değişmemiş V12 Godot import önbelleği ile çalıştı; gerçek entegre temiz import ayrıca yapılmalı.
