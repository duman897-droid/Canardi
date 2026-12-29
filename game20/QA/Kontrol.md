# Sürüm 12

Godot 4.8 ile godot --headless -- --pathtest komutu düğüm önkoşullarını, zirve sınırını, puan iadesini, savaşta değiştirme yasağını ve 27 beceri diziliminde yuva seçimlerini sınar. Temel vuruşun başlatılması, özel beceri türü, bekleme süresi ve nihai beceri yarıçapı kontrol edilir. Kombinasyonların her birinin tüm boss savaşları oynanmadı. Denge değerlendirmesi için ayrıca oyuncu testi gerekir.

migration12.log izole bir V11 Büyücü kaydının Ayaz'a aktarımını, eski dosyanın korunmasını ve karma dizilimin iki ayrı süreç arasında geri yüklenmesini gösterir. Otomatik önizleme 6. seviyeden başlar ve çatışma için doğu korusuna geçer. Görüntü Godot'ta yazılımsal ve sessiz kaydedildi. Cihaz performansı ölçülmedi.

# Sürüm 11

Godot 4.8 ile temiz içe aktarımdan sonra yazılabilir bir klasörü FILM ortam değişkenine ata ve godot --headless --fixed-fps 60 -- --uitest çalıştır. ui.log konuşma, görev alma, günlük, ustalık, heybe, satış kilidi, sıralama ve yetenek sayaçlarını sınar. Testte beş örnek eşya verilir ve karakter savaş için koruya taşınır. Oyun kayıtları bu görüntüleme modunda yazılmaz. Video otomatik girdilerle yazılımsal kaydedilmiştir, sessizdir ve telefon performansını ölçmez.

migration11.log V10 kaydının aktarıldığını, eski dosyanın özetinin korunduğunu ve ayrı bir V11 kaydında eşya kilidinin yeniden yüklendiğini gösterir. Test verileri izole kullanıcı klasöründedir. storytest.log, test.log, survey.log ve travel.log V11 için yeniden alınmıştır.

# Sürüm 10 kontrolleri

story.log için godot --headless -- --storytest kullanıldı. Yeni karakter, prolog, ipucu tercihi, günlük, yeniden izleme, atlama, saati geri yükleme ve sınıf değiştirme kontrol edildi. test.log ayrıca çocukların köye dönüşünü sınar. migration.log aynı izole kullanıcı dizininde V9 --save-probe ve V10 --restore-probe ile üretildi. Önceki dosyanın SHA-256 özeti değişmedi.

V10 videosu, Godot yazılımsal kare kaydıyla ve otomatik oyuncu girdileriyle oluşturuldu. Ses kanalı yoktur. Android performansı ölçülmedi.

## Önceki sürümlerden gelen kontroller


Geliştirme dizinindeki proje, Godot 4.8 stable. Godot --headless --import sonrasında --test, --travel ve --survey kullanıcı argümanları ayrı çalıştırıldı. Örnek komut: godot --headless -- --travel

- test.log ana görev, silah, boss evresi, mermi, ödül tekilliği, kaçış ve ölümden dönüşü gösterir.
- travel.log 384 parça merkezinde hücre kurulumunu ve altı köprüde ayrı ayrı 460 birimlik yatay hareketi doğrular. Bütün haritadaki her piksel denenmedi.
- survey.log yapay dokunma olaylarıyla iki parmak kullanımını, iksiri, haritayı, koşuyu, çantayı ve konum örneklerini, doğrudan test hasarıyla altı mührün verilmesini ve bir balık yakalamayı sınar. Tüm muhafızlar gerçek savaşla test edilmedi.
- save-probe.log ve restore-probe.log temiz, izole kayıt dizininde iki farklı süreçte demirciye ayrılan cevherleri, Büyücü seçimini ve konumu sınar.
- living.log üç ayrı otomatik --living çekimine aittir. 450 kare, 20 kare/sn, sessiz. Godot Image çizimi kullanır. Normal oyunun Sprite2D ve Camera2D çizimi grafik ekranında doğrulanmadı. Yazılımsal video cihaz FPS ölçümü değildir.
- 384 konumun 380 tanesinde karakter merkezli 1152 × 648 alanın içinde en az bir düşman vardı. Toplam 2076 düşman konumu sayıldı. Örnekler su, yapı, ağaç ve HUD örtüşmesini hesaba katmaz. Hücre kurma süresi travel.log içinde. Bu değer tüm kare süresini içermez. Android ve GPU performansı açık. 60 FPS garantisi yok.
- survey.log dokuz ayrı hasar kontrolünü, aynı anda iki kez tetikleme engelini, sersemletme ve dondurmayı sınar. Bu testin başlangıç tecrübesine muhafız ödülleri dahildir. Karsilastirma.jpg aynı kadrajda V8 ile V9 köy ve nehir görüntülerini, ardından V9 gün batımını ve gecesini gösterir.
- Ustalık testinde 18 seçim, seviye kilidi, çatışma kısıtı, kalkan ve saldırı parametreleri sınandı. Tüm kombinasyonlar tek tek oynanmadı. 

| Sıra | Grafik kontrolü | Sonuç | Gözlem ve açık konu |
| --- | --- | --- | --- |
| 1 | Prosedürel modelleme | PASS | 384 bölümlük zemin ve tohumlu çevre. Önceki dünya testi ve eğitim sahnesinde zemin kesilmedi. |
| 2 | Hidrolik erozyon | N/A | Yükseklik haritası yok. Kıyı kenarları düzensiz 2D maskelerle çizildi. |
| 3 | Bitki örnekleme | PASS | Yakın hücrelerde ayrı sprite nesneleri. Orman geçişinde ağaçlar görünür. Mobil bütçe açık. |
| 4 | PBR | N/A | Çatı, metal ve kar gölgeleri sprite içine işli. |
| 5 | Yüzey kusurları | PASS | Kar, kum ve külde farklı yüzey ayrıntıları. Bölge görüntülerinde kontrol edildi. |
| 6 | Altın saat | PASS | Gün doğumu, akşam ve gece renk geçişi ile yerel ışık katmanları. |
| 7 | Dolaylı ışık | DEFERRED | Ocak ve fener yakınında 2D ışık var. Gerçek ışık aktarımı yok. |
| 8 | Temas gölgeleri | PASS | Ayak ve bina altlarında yumuşak gölgeler. Siluet izdüşümü uygulanmadı. |
| 9 | Yüzey altı saçılma | N/A | Opak piksel sanatı. |
| 10 | Su yansımaları | DEFERRED | Gökçay ve göllerde hareketli parıltı var. Ayna yansıması yok. |
| 11 | Hacimsel ışık | N/A | Işık huzmeleri için fiziksel ortam hesaplanmıyor. |
| 12 | Rüzgâr | PASS | Önceki dünya testi ve eğitim sahnesinde hareketli ağaç tepeleri ve yapraklar. Gövdeler zemine sabit. |
| 13 | Hava perspektifi | DEFERRED | Koruda sis, karda yağış, külde köz katmanı var. Fiziksel derinlik sisi yok. |

PASS yalnızca yazılımsal karelerin ve belirtilen kontrollerin kapsamıdır. Canlı GPU, telefon ve çevrim içi çok oyunculu doğrulaması yoktur.

V8 survey.log içinde dört nişan becerisi için sentetik çoklu dokunma, hareket, tam güç, elle hedefleme, bekleme süresi ve iptal sınandı. Video otomatik oynanış kaydıdır. Cihaz testi yapılmadı.

21 kampın doğma noktaları, harita seçimi, lider geçişi ve tek ödül koşulu doğrudan test hasarıyla doğrulandı. Önceki V8 çekiminde bir kamp normal hasarla oynandı. Seviye eşikleri, eşya toplama, kuşanma, hasar azaltma ve satış kontrol edildi. Uzun dönem denge testi yapılmadı.

## Yeni kontroller

Godot 4.8 ile --survey --grid-check komutu 17 sahnenin her birinde etiket ve HUD çizilmeden önce 186624 piksel grubunu kontrol etti. Her gruptaki dört RGBA değeri eşit çıktı. Bu ölçüm yazılımsal kayıt yoluna aittir. Dünya varlıkları baştan elle çizilmedi.

DAY_PATH_LETTER_FLEE_OK iki yeni NPC için bir gün boyunca 0,1 saniye aralıklı çarpışma kontrolleri, teslim ödülünün tekilliği, gün değişiminde görev yenilenmesi ve hayvan kaçışını sınar. Eski V9 videosunda üç bölüm vardır. İlk bölüm köy yürüyüşü, ikinci bölüm hızlandırılmış gün batımı, son bölüm köprü geçişidir. Son bölümde hayvanlar kaçış davranışını göstermek için önceden yerleştirilmiştir. Gerçek cihaz performansı ölçülmedi.
