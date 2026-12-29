# ÇANARDI V21.1 — telefon geri bildirimleri
Temel: V21 exact Canardi_V21_Godot.zip SHA256 cce7251d468d551e4eb1d06c2fc612e6548b3bc742189458ae783e14da4db600. Kullanıcı üç sorun belirtti: koşu animasyonu kötü; karakter köprünün içine giriyor; büyücü köprü yakınında saldırırken küçülüyor. Godot4.8 GL Compatibility, 2×2 native world grid. V21.1 ayrı özel test güncellemesi, önceki kaynak ve APK aynen korunur.

## Hatalar ve düzeltmeler
1. **Koşu/yürüyüş:** V21 aynı mevcut sprite'ları tekrar kullanıyordu; kılıç üç, yay/büyü iki benzersiz yan pose. Ayrı 8 fazlı yürüyüş ve 8 fazlı koşu oluşturuldu: üç sınıf × üç yön (ön/arka/yan, mevcut yan ayna) × iki hız × sekiz kare = **144 yeni PNG**, 72 run/72 walk. Yerel özgün onaylı sprite'ların yüz/saç/giysi/silah katmanları korunarak kalça/diz/ayak çizimleri, yön/poz ve farklı ayak temas fazları yeniden işlendi. Kaynak çizimler ve üretim manifesti QA/V211_Gaits. Yeni gait_phase gerçek alınan mesafeye bağlı (96/78 world px tam döngü, ayak sesi ritmiyle uyumlu). Hareket hızları, saldırı/skill/dash, aynı step_time ve ses zamanlaması değişmedi. Oyuncu engelde yürümüyor görünümü; kamera/physical collider aynı. Tüm sınıflar normal test girişinde 8 ayrı faza döngüsel ulaşıyor.
2. **Köprü:** V21 house3 köprü görselinin alt %49'unu tekrar ön plan korkuluğu çiziyordu (zemin ve tahtalar da içinde). Bu, ayak/bacakları kapatıyordu. Mevcut house3 kaynak pikseliyle birebir eşleşen bir şeffaf maske oluşturuldu; yalnız ön direk/ip kalır, zemin önce çizilir. Ön katman zemin anchor ile aynı pozisyonda, doğru y sıralı; karakter tahta üzerinde açık. Fizik, su, köprü pozisyonları, map assetleri orijinal. Ortak render düzeltmesi altı mevcut köprüde uygulanır, yeni çevre sanatı/yapı yok. QA mask 1320/8040 korunmuş semantik korkuluk pikseli, altı köprü iki yönde gerçek normal dokunma ve route contract.
3. **Büyücü:** Kök neden saldırı kareleri değil, görsel pilot alanları arasındaki boşluk. V21 gerçek y900 yolunda x1620→2162 hareket ölçümünde hedef boyu 52→36→52 (173 hareket adımı); aynı konumda idle/cast aynı 36. Köy/orman arasındaki köprüyü kapsayan Rect2(1570,740,640,320) artık aynı 52 dünya pikseli gövde ölçeğini koruyor. Gölge, health bar ve büyü el orijini aynı c_character_pilot kontrolüyle birlikte. Animasyon saldırı pozu/hasar/zamanı değişmedi. Uzak bölge x6300,500 aynı 36; diğer bölgelerin çevre assetleri etkilenmedi. Ana köprüde normal saldırı/özel büyü/nihai büyü aynı 52 ve ayak pivotu.

## Dosyalar ve kapsam
World.gd (gait phase/key, bridge corridor and rail layering), WorldCombat.gd (yalnız gerçek adım mesafesinden görsel faz), Land.gd (rail mask), art/heroRun*, art/heroWalk*, art/house3Rail.png, Android export sürüm, QA/V211_* + README. Kaydetme, GameAudio, HUD, Frontier, Painter ve project.godot byte-identical. 1057 önceki PNG byte-identical, 145 yeni, silinen yok; yeni kullanıcı isteğiyle karakter hareketi tüm sınıflarda ve haritalarda ortak düzeltme, bridge renderer ortak. Kaynaklar özgün/mevcut projeden türev; dış IP asseti yok. Görseller gerçek Godot software capture veya ayrı belirtilen kaynak çizimi, fiziksel telefon değil. V21 önceki tüm kaynak/media paketi Library'de ayrı duruyor.

## Testler
- Birleşik 11/11 ana regression exit0, SCRIPT ERROR ve ERROR yok.
- Birleşik 22 odaklı test çalıştırması exit0 ve hata yok (dünya, önceki karakterler, 6 köprüler, zindan, kontroller, combat, audio, economy).
- Ölçek odaklı gerçek normal akış V21 ve V21.1 iki oranda 27/27; 173 sample önce min36 max52, sonra min=max52; yol aynı x1620→2162.061. Gerçek motor kamera sabit x1780, 16:9 ve 20:9 idle/cast screenshot; zemin üstünde duran büyücü.
- Bridge uzmanı baseline82/82, candidate90/90 her ekran oranı; 13 traversal each, tüm 6 köprü center ve +12 y, hareket yolu SHA aynı 8607a39f...; 20/20 çarpışma, road29/fee758 ve pathtest geçer. Birleşik iki oran tekrar geçti.
- Gait: 18 hareket döngüsü her oran (3×3×2), her döngünün sekiz gerçek kare anahtarı, normal hareket/saldırı touch. 288 gerçek 36/52 logical raster varyantı; tüm 8 ayrı kare. Kaynak/gövde eski. 
- Bağımsız exact V21 baseline 353/353; final 356/356 her oran (712/712), gerçek dokunmatik + oyun adımları. Yürüme/koşu mesafeleri baseline ile birebir üç sınıfta; 8 yeni anahtar sırayla döngüde. Gerçek öğrenilmiş büyü loadout, üç saldırı biçiminde h52. QA/V211/Independent.
- Tam Android APK'daki **aynı derlenmiş kaynaklar**, dış test harness ile Linux Godot 4.8'de normal açılış, sınıf seçim, intro, koşu, joystick ile 1100→1776→2156, gerçek saldırı, kayıt ve ayrı süreç restart; 13/13 +3/3, exit0/Script Error yok. Android cihaz testi değil. 
- Erken birleşik probe'da QA ses çıkışındaki eski OGG teardown uyarısı kaydedildi; ses kapatma/drain sonrasında exact package iki süreç temiz. Her iki gerçek Android hardware/ısı/FPS, uzun insan deneyimi, telefon touch ve nihai oyuncu görsel kabulü YAPILMADI.

## Android
Canardi_V21_1_Android.apk 70.550.017 B SHA256 24dcc63f15828e7f53db71369d044f59415d33016234dc43eeed48156e582cb6. com.muhammed.canardi, versionCode22, name0.21.1, only ARM64, min24/target36, landscape. apksigner v2/v3 true, V21/V18 aynı SHA256 signer 69378a49b8abffbd5589bc3ca2997ce52b96634c49b052e4a665c1afec9d4e59; bağımsız imza/manifest/CRC ve 145 yeni görsel kaynak denetimi başarılı; QA/anahtar yok. AAPT2 inherited themed_icon warning; fiziksel yükleme henüz yok. V21'den aynı package ve imza ile yükseltme hazırlanmıştır, kaldırmaya gerek yok. Daha eski farklı package ID varsa onun verisini Android otomatik taşımaz. Anahtar yalnız güvenli ayrı saklama, ZIP'te yok.

## ENV13
1 Procedural modelling PASS scoped: 144 frame & rail mask, physical route unchanged.
2 Hydraulic erosion N/A: 2D sprite and river geometry unchanged.
3 Instanced foliage N/A changed: no foliage edits, baseline world test repeated.
4 PBR material N/A: sprite art native pixel.
5 Surface imperfections PASS scoped: bridge original texture retains source pixels; no new material.
6 Golden hour DEFERRED: day matched bridge and gait scene; dawn/night differential reviewed separately not measured.
7 Global illumination N/A: existing 2D lighting retained.
8 Ambient occlusion PASS scoped: exact rail z-layer, contact feet and shadow actual engine; baked 2D.
9 Subsurface scattering N/A 2D.
10 Fresnel reflections DEFERRED: river drawing unchanged; no water rendering motion acceptance test.
11 Volumetric light N/A 2D.
12 Wind animation PASS scoped locomotion (phase sequence), foliage unchanged; mobile/physical limits open.
13 Aerial perspective DEFERRED: no camera or atmosphere reform; phone performance and art acceptance open.

Son animasyon uzmanı 4 önce/sonra çalıştırmada toplam 180 gerçek motor karesi, 576 gerçek mesafe tabanlı faz örneği, 180 grid sıfır, tümü exit0 ve SCRIPT ERROR yok. 144 yeni PNG 3.201.608 bayt. GIF gerçek yakalanan örnek kareler yavaşlatılmış döngü; kesintisiz telefon kaydı değil. Önceki V21 görsel kanıt dosyaları ayrı önceki ZIP'te muhafaza edildi; V21.1 ZIP'i yeni görselleri, bütün güncel üretim kaynakları ve test raporlarını içerir.
