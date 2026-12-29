# Çanardı — B / Ses ve ayarlar
## Kapsam ve kaynak
- V20 A kaynak arşivi SHA256 1ba21b90b040d491bcad8433d0154d43dfde60f81c7f39a9b0db44649df69b7d. Ayrı çalışma kopyası. Godot 4.8.stable GL Compatibility.
- A'da tek kullanımlık PCM sinüs bip'i her `sound(hz)` çağrısında üretiliyor, tek player saklanıyordu. Müzik/ortam, dört ayrı ses ayarı, titreşim, oyun içi açık manuel yedek düğmesi yoktu. A'da `reduced_fx` zaten defterde var; korunup Ayarlar'a taşınan erişim, eski seçimle kayıtsal uyum.
- V20 B: GameAudio.gd, World.gd, SaveStore.gd, export_presets.cfg. 4 SFX sesi + 2 uzun katman, kaynak önbelleği, düşük öncelikli adım sesinin ağır darbeyi ezmemesi; aynı kısa sesin grup spam'inin sınırı. Uzun katmanlar arası fade-out / fade-in, tek kaynak/katman. Dünya veya zindan müziği, boss tehdidi ve yedi dünya biyomu + zindan ortamı. Temel saldırı sınıfa göre, gerçek hasar/ölüm/ganimet ve gerçek adım mesafesi olaylarına bağlı. A'nın hareket, hasar, ödül, seviye değerleri bu çalışma kolunda değiştirilmedi.
- `game_audio` ve bağımsız cihaz tercih dosyası `user://canardi_audio.cfg`. Master/müzik/ortam/efekt ayrı 0–100; ses seviyesinin doğrulanmış sessizliği, titreşim, reduced_fx, zorluk seçim satırı (bütünleşik ekonomi kolundaki zorluk etkileri; bağımsız ses kolu savaş dengesini değiştirmez). Zorluk yalnız savaş dışında değişir. Fiziksel Android titreşim için export presetinde VIBRATE izni.
- Uygulama arka plan/pause odak olaylarında loop'lar duraklar, SFX kesilir. Normal dönünce aynı loop sürer. Ayar dokunuşunda yalnız kısa UI önizlemesi, efektler kapalıysa o da sessiz. Oyun çıkışında ses kaynakları kapatılır.
- Manuel yedek düğmesi yalnız geçerli oynanabilir kayıt sırasında gelir; otomatik .bak işleyişi korunur. SaveStore önce doğrulanmış CURRENT, sonra otomatik BACKUP, sonra manuel ve eski sürüm kayıtlarını değerlendirir. Manuel dosya ayrı `canardi_20.manual.bak`, doğrulanmış temp üzerinden değiştirilir; eski sürüm kayıtları ve mevcut otomatik kayıt şeması değişmedi. Manuel yedek yalnız geçerli oyun içi tıklama ile yazılır; bozuk kayıt uyarısı/kayıtsız başlangıçta yazılmaz.

## Özgün ses, boyut ve teknik doğrulama
- 35 özgün ses dosyası, 3 eser: kasaba (40.32s), doğa (36.8s), boss (17.28s); 8 adet 18s ortam loop'u; 24 WAV kısa ses (kılıç, yay, buz, yetenek, hafif/ağır darbe, hasar, ölümler, ganimet, şifa, dash, UI, onay ve 5 yüzeyin 2 adım çeşitliliği).
- Harici örnekler, hak korumalı müzik veya hazır melodiler yok; Python/NumPy ve FFmpeg ile özgün sentez. `synth_audio.py`, `audio/PROVENANCE.json`: tüm kaynak dosyası hash, süre, peak, byte. 22.05 kHz, müzik ve ortam stereo OGG, kısa cue WAV mono. Toplam ses yükü ~1.4MB. Sound plugin yok; yerleşik prosedürel akışın devamı.
- FFmpeg gerçekten decode edilen kaynak peak kontrolü (`decode.log`): max music .2361, max ambient .1263, max SFX .47. Full master ve her kanal %100 ile 4 efekt * .24 headroom + iki uzun katman konservatif toplam .8136 (<1), 1.79 dB sınır. Öngörülmüş bound, gerçek fiziksel cihaz ölçümü değil. Döngü kaynak uç farkları decode edildi, OGG loop flag Godot'da açık.
- Gerçek Godot 4.8 Dummy audio mixer capture: 421888 stereo frame, 44.1 kHz, 9.5666s, peak .1635824, kayıp frame 0, varsayılan tercih. FFmpeg mean -31.1 dBFS, peak -15.7 dBFS, -29.43 LUFS / true peak -15.72 dBTP. `audio_mix_capture.gd` gerçek mixer'da normal GameAudio player ve cue'larla sentetik zaman çizelgesi; insan oynayışı değil. `evidence/Canardi_B_Engine_Mix.ogg` aynı yakalamanın 97.5kB dinlenebilir kopyası. Seviyeler temkinli; telefon hoparlöründe duyulabilirlik ve akustik kalite ayrı test bekliyor; kullanıcı tüm seviyeleri artırabilir. Fiziksel/sesli insan dinleme raporu iddia edilmez.

## Gerçek motor QA
- 16:9 (1152×648) 92/92 ve 20:9 (1440×648) 92/92; UI dokunma, geriye/duraklatma/yeniden devam, gerçek savaş kılıç/hasar, gerçek yürüyüş adımı, gerçek eşya ödülü SFX isteği; 24 kaynak cache eşitliği, 3 müzik ve 8 loop dosyası.
- Her oranda ayrı 6/6 yeniden açılışta ses tercihleri, sessiz efekt ve titreşim anahtarı, reduced_fx ve manuel kayıt doğrulandı.
- İzole yeni veri dizininde yalnız gerçek manuel backup dosyası kopyalanarak normal loader'ın kurtarma ekranı ile geçerli CURRENT ve BACKUP ürettiği, manuelin değişmeden kaldığı doğrulandı. Mevcut kullanıcı kayıtları yok.
- Eşleşmiş A önce/B sonra pause kareleri, B yeni Ayarlar ekranı gerçek Godot yazılım çizimi; aynı 1152×648 yeni oyun/rutindeki koordinat. Wide ayarlar ve backup ekranları gerçek 1440×648. Grid kontrolleri 0/186624 ve 0/233280. İki önceki olumsuz fixture logu saklı: ilk geniş eşzamanlı ses testinde dört yüksek öncelikli UI/etki sesi düşük adımı engelliyordu; ayrı idle adım testi sonradan aynı normal hareket mekanizması ile doğru ayrıldı. İlk 16:9 çıkış kaynak uyarısı GameAudio shutdown/stream null ile giderildi; son loglar SCRIPT ERROR/ERROR/leak warning içermiyor. Başarısız kontrol çıkış kodu artık finalda da 1.
- Kaydedilmiş CLI loglarını koşum kaynakları ile birlikte `QA/V20B_Audio/logs/` altında.
- APK oluşturulmadı; fiziksel Android, gerçek donanım audio output, titreşim, FPS ve saha kabulü ölçülmedi. V20 A ile bağımsız audio branch birleştikten sonra bütünleşik QA root tarafından çalıştırılmalı.

## ENV13 — bu çalışma yalnız ses/UI
| # | Aşama | Durum | Kapsam ve kanıt |
|---|---|---|---|
| 1 | Procedural Modelling | N/A | Arazi/nesne modelleme değişmedi. |
| 2 | Hydraulic Erosion | N/A | Su topolojisi değişmedi. |
| 3 | Instanced Foliage | N/A | Çevre varlığı değişmedi. |
| 4 | PBR Materials | N/A | 2D UI, yeni materyal yok. |
| 5 | Surface Imperfections | N/A | Doku/asset değişmedi. |
| 6 | Golden Hour Lighting | N/A | Kamera ve ışık bu kapsamda aynı. |
| 7 | Global Illumination | N/A | Yeni ışık/GI yok. |
| 8 | Ambient Occlusion | N/A | Dünya gölgesi değişmedi. |
| 9 | Subsurface Scattering | N/A | 2D UI; mevcut teknik aynı. |
| 10 | Fresnel Reflections | N/A | Yansıma değişmedi. |
| 11 | Volumetric Light | N/A | Atmosfer görseli değişmedi. |
| 12 | Wind Animation | N/A | Yeni rüzgâr görseli yok; ortam sesi ayrıdır. |
| 13 | Aerial Perspective | N/A | Kamera/sahne derinliği değişmedi. |
Sadece ek menü görünümü iki oran ve mevcut 2×2 dünya çizim standardı ile denetlendi; gerçek mobil görsel performans ve fiziksel audio açık.

- Ayrı ses adayı üzerinde 4 mevcut test komutu (uitest, origin-test, storytest, test) exit 0, SCRIPT ERROR yok; normal ana görev XP220, coin162 aynı.
