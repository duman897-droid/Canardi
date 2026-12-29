# Çanardı V20 — A aşaması (P0)
29 Aralık 2026. V19 kaynak SHA256 b5dd11b4c5deea9012cac38c3b0e22f082b82caa0934f54fab72c7fed7fba3be. Ayrı kaynak. V19 ve V18 arşivleri değişmedi. 995 PNG byte düzeyinde aynı; hiçbir asset değişmedi.
 
## Bulgular, değişiklikler ve kanıt
| P0 | V19 önce | V20 sonra | Kanıt |
|---|---|---|---|
| 1 | Okunamayan V19 varsa iyi V18'e dönmüyor, yeni karakter ekranı | V20 şema, .tmp doğrulama, .bak, eski sürümlere geri dönüş, uyarı; geçerli kaynak yoksa kayıt yazılmaz | QA/V20_Save; V19 bozuk ekranı, V20 uyarı ekranı; gerçek Godot süreçleri ve SHA |
| 2 | Hasarlı can 190/226 iken yeniden açılış 226/226 | Yeni V20 kayıtlarında can 172/226, iksir 3; tekrar açılış aynı | QA/V20_Save; integrated save_integrated.log; V19'da iksir cooldown mekanizması yok, yeni denge eklenmedi |
| 3 | Varsayılan geri tuşu uygulamadan çıkabilir | Geri menüyü kapatır; sahada duraklatır; devam/çıkış, uygulama pause kaydı | Gönderilen Node bildirimleri; 20:9 bağımsız normal giriş |
| 4 | Ana görev kurdu gerçek portal ve ağaç ayak izini aşıyor | Mevcut güvenli hareketi 4 birimlik alt adımlarla kullanır; gerçek iki engelde durur | QA/V20_Collision, aynı test önce 6/20, son 20/20 |
| 5 | Açık dünya ok ve mermisi engelden geçiyor; uzun adım zindan sütunu da aşabilir | Segment-katı ayak izi kesişimi, su geçişi korunur, zindan sınırı/sütunu korunur | Açık isabet, su, ev, portal, ağaç, zindan ve süpürülmüş segment testi |
| 6 | Embedded Window 1440×648, keep → 1152×648 mantıksal | expand → 1440×648, kenar grupları güvenli alana sabit, ortalanmış menü/girdi dönüşümü, artı dünyayı gösterir | QA/V20_Aspect; integrated 52/52 + 53/53; 16:9 önceyle 0 farklı piksel; 38 grid kontrolü sıfır hata |
| 7 | com.muhammed.canardi.v18 / 0.19 | com.muhammed.canardi / 0.20 code20, ARM64, signed preset | package_identity.log, ANDROID_IDENTITY.md; önceki APK ve yerel QA anahtar sertifikası eşleşiyor. V20 imzası yok, APK istenmedi. |

- Değişen üretim dosyaları World.gd, Frontier.gd, Land.gd, Painter.gd, project.godot, export_presets.cfg; yeni SaveStore.gd. README, yeni QA belgeleri ve testler. Her iş ayrı kaynak kopyasında geliştirildi; kök birleştirme World.gd içinde yalnız lifecycle_tap -> UI koordinat dönüşümü sırasını ve status/radar UI anchor'ını bağladı. 
- **Birleştirilmiş V20:** 11 mevcut suite (test, storytest, progressiontest, pathtest, roadtest, realmtest, survey, travel, uitest, origin-test, oath-test) exit0/SCRIPT ERROR0 (regression/SUMMARY.txt). Collision 20/20, 16:9 52 ve 20:9 53 test. Bağımsız reviewer normal giriş, intro, pause/back/menu ve hasarlı HP kaydı gerçek 1440×648 Software SubViewport. Ayrı collision adayı V18'in normal input 21 oda 7 ödül tekrar testi 29 satır aynı; entegre oda davranış testleri realmtest geçti. 
- V18 ve V19 ayrı sentetik göçte gerçek motor süreçleri, eski dosya SHA sabit. Kayıt eski sürümde HP tutmadığından ilk V20 açılış azami can; V20 sonraki açılış canı korur. V19'da bulunmayan iksir cooldown eklenmedi, iksir stoğu korundu. Eski APK verileri ayrı paket kimliğinden otomatik taşınmaz. 
- Teknik görseller Godot yazılım çizimi, hazırlanmış veya normal sentetik oyun durumları; gerçek fiziksel telefon, yerel GPU, OS safe-area, gerçek Android tuşu, disk fsync/güç kesintisi veya insan oyun saati doğrulanmadı. Source preset APK üretimi değildir. 60 FPS doğrulanmadı. Cloud headless survey hücre güncelleme zirvesi 379782 µs, travel 216142 µs: fiziksel kare süresi değil; ileride profil çıkarılmalı. 
- Diğer aşamalar B ve C başlanmadan bu kaynak sabitlenir. Görsel kalite ve insan dengesi onayı değil.

## ENV13 (A yalnız P0, yeni art yok)
1. Modelling: N/A; mevcut geometri değişmedi, wider viewport dört arazi kamera örneği örtülü.
2. Erosion: N/A; yeni arazi yok; su üstü iki yön mermi geçişi geçti.
3. Foliage: N/A; mevcut gövde katı footprint, gerçek ağaçta kurt ve iki mermi engel testi geçti.
4. PBR: N/A 2D, doku değişmedi.
5. Surface: N/A 2D, 995 PNG eşit.
6. Golden Hour: DEFERRED fiziksel, mevcut ışık artı kadraja yayılıyor.
7. GI: N/A gerçek GI yok, önceki çizim yaklaşımı.
8. AO: N/A mevcut piksel gölgeleri aynı; 16:9 tam kare byte pixel eşit.
9. SSS: N/A 2D sprite.
10. Fresnel: N/A fiziksel shader yok; su artı aynı.
11. Volumetric: N/A yeni atmosfer yok.
12. Wind: N/A mevcut efektler geniş kadraja yayılıyor; hareket beden/menü değişmedi; fiziksel test açık.
13. Aerial: PASS scoped; 1440×648 gerçek logical viewport software frame, 19/19 grid sıfır ve opak zemin/oda/intro. Fiziksel görüntü açık.
