# Çanardı V19 — Oyuncu canı ve menü hareketi
- V18 kaynak izolasyonu. Değişen işlevsel dosyalar: World.gd, Painter.gd; sürüm kaynak ayarı ve README; yeni QA. 995 varlık PNG'sinin byte'ları ve Frontier/Land değişmedi. APK oluşturulmadı.
- Oyuncunun dünyadaki isim etiketi kaldırıldı. 44×8 can göstergesi 2×2 grid, 40 piksel dolum, tam/orta/düşük/boş için yeşil/sarı/kırmızı/koyu. HUD kimliği ve HP metni aynen kaldı; NPC isimleri değişmedi. Sinematikte oyuncu göstergesi yok.
- Aynı 1152×648 dünyada önce/sonra aynı oyuncu koordinatı, saat, sınıf, 286/286 HP, kamera ve HUD. Yalnız 629 piksel değişti, sınır x552–599 y284–300, dışında sıfır değişiklik. Godot yazılım görüntüsü; fiziksel cihaz değil.
- HP piksel testi %100/%50/%10/%0: doğru dolum ve renk, her 2×2 piksel grubu aynı. Normal hurt(80) + mevcut iyileştirme aksiyonu ile 100→20→80 HP, sayaç/gösterge doğrulandı.
- Ayrı UI saati; oyun zamanı/oyuncu konumu/HP/altın menü açıkken değişmez. Hareketli çerçeve, seçili hücre çizgisi, portre, sınıf aurası, harita işaretçisi, günlük satırı ve diyalog. Hitbox ve yazı koordinatları sabit. Yeni efektler ayarlardaki Ek görsel efektler kapalıyken statik; mevcut ana sınıf seçiminin eski hareketi korunur.
- 8 menü (heybe, ustalık, sınıf, günlük, harita, yemin, keşif defteri, Mina diyaloğu) üç farklı animasyon karesi, sabit oyun durumu, normal dokunma ve azaltılmış efektle eşit kare kontrolleri geçti. Video 64 gerçek Godot yazılım kare/10 fps, 6.4 saniye sessiz. 118 grid kontrolünde 0 hatalı grup. 10 eski suite + origin-test çıkışı 0 (oath, story, progression, path, road, realm, travel, survey, test, uitest, origin). Q/A ilk test yazımında PackedByteArray.sha256_text çağrısı desteklenmiyordu; test karması hash ile düzeltildi ve tüm gerçek test tekrarlandı, eski olumsuz loglar var.
- V18 örnek ayrı kayıt → V19: 3 ayrı süreç geçti; büyücü, Sv.8, 347 altın, yemin, sınav, tamamlanmış 2 zindan, ekipman ve azaltılmış efekt tercihi korunuyor. V18 dosya SHA d60ea24086a2f3218b6bc0b28869684b23fed5ce8a5f16fe95db2365e0e06caa üç süreçte eşit. Gerçek kullanıcı kaydı yok.
- Fiziksel Honor 200 Pro, native GPU/20:9 ve FPS test edilmedi.

## ENV13 sıralı dar kapsamlı denetim
UI ve oyuncu üstü gösterge değişimi, dünya/grafik pipeline aynı.
| Aşama | Durum | Kanıt |
|---|---|---|
| 1 Procedural Modelling | N/A | Yeni arazi/model yok; önce/sonra dünya tam eşit, 11 regresyon. |
| 2 Hydraulic Erosion | N/A | Arazi/su yok; aynı kaynak. |
| 3 Instanced Foliage | N/A | Bitki ve dağılım değişmedi. |
| 4 PBR Materials | N/A | 2D UI, materyal değişikliği yok. |
| 5 Surface Imperfections | N/A | 2D UI; doku değişikliği yok. |
| 6 Golden Hour Lighting | N/A | Oyun saati menüde donuyor, mevcut aydınlatma aynı. |
| 7 Global Illumination | N/A | Efekt yalnız menüde; GI değişmedi. |
| 8 Ambient Occlusion | N/A | Dünya gölgesi aynı; eşleşen 629 piksel yalnız oyuncu etiketi. |
| 9 Subsurface Scattering | N/A | Değişmedi. |
| 10 Fresnel Reflections | N/A | Değişmedi. |
| 11 Volumetric Light | N/A | Yeni dünya ışığı/sis yok. |
| 12 Wind Animation | N/A | Doğa animasyonu değişmedi. Menü hareketi için ayrı 8 menü testi. |
| 13 Aerial Perspective | N/A | Kamera ve dünya derinliği değişmedi. |
UI çizgileri az sayıda sabit renkli dikdörtgen, yeni render hedefi/blur yok. Fiziksel mobil performans açık.
