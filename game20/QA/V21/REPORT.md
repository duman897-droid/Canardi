# ÇANARDI V20-C → V21 | Teknik ve görsel teslim

**Hedef:** Godot 4.8 GL Compatibility, 2D piksel, Android yatay, Honor 200 Pro 60 FPS hedefi. Fiziksel hedef ölçülmedi. V21 özel deneme sürümü, beta/final veya mağaza yayını değildir. Kaynak V20-C arşivi SHA256 bb62266f684b2d6281ad4ab115807e0225d2cf2f873ae6bfd9251c3c61364e2b, önceki paketler yerinde.

## 1. Kayıt kurtarma
V20-C'de tüm kaynaklar okunamaz olduğunda uyarı sonrası ilerleme başlıyor ancak kalıcı yazma kapalı kalıyordu. V21'de uyarı ekranında veya kayıtsız devam eden oyuncunun duraklatma menüsünde **Yeni kayıtla başla**. İlk dokunuş ikinci onayı açar. Onaydan sonra mevcut okunamayan dosyalar ve staging kayıtları ayrı zaman damgalı arşive kopyalanıp SHA256 doğrulanır. Herhangi bir kopya/ doğrulama hatasında yazma kilidi açılmaz. Onaydan hemen önce geçerli yedek tekrar aranır, varsa yeni kayıt açılmaz. Eski sürümler ve arşivler korunur; doğrulanmış yeni kayıt mevcut canardi_20.save ve .bak şemasında kalır; önceki geçerli fallback değişmez. Oyuncu kayıtsız devam etmeyi veya iptali seçebilir.
- Baseline gerçek normal giriş 21 kontrol hatayı üretti.
- Uzmanın 212 odaklı kontrolü, V18/V19 önceki bağımsız QA dosyalarının V21'e göçü (seviye 8, HP226, kaynak SHA aynı), arşiv kopyası hatasında fail-closed. Gerçek kullanıcı kaydı kullanılmadı. Bağımsız 58+15 kontrol geçti.
- Birleşik V21 gerçek motor normal giriş ve yeniden açma: iki oran ayrı süreçler 58+15, 58+15. Aynı kazanılmış ilk görev, sınıf, konum, iksir ve geçerli otomatik yedek.
- Tam imzalı APK'dan çıkarılan **aynı derlenmiş kaynakların Linux Godot'ta** gerçek dokunma / geri bildirim / kayıt senaryosu: reset/restart çıkış 0, SCRIPT ERROR yok; 5/5 saklanan örnek dosya baytları aynı, QA sürücüsü yok. Fiziksel Android dosya sistemi/power loss testi değildir.
- Ayrıntı QA/V21_Recovery ve QA/V21/Logs.

## 2. Android ve ölçüm
APK: Canardi_V21_Android.apk, 67.366.810 bayt, SHA256 f3ff0de6c097ea5757dcebb5b4b52999cd5d64df87ed83e878e20dc24517d0d5.
Paket com.muhammed.canardi, versionCode21/name0.21, yalnız arm64-v8a; minSDK24, targetSDK36. apksigner v2/v3 true, 1 imzacı. Sertifika SHA256 **69378a49b8abffbd5589bc3ca2997ce52b96634c49b052e4a665c1afec9d4e59** önceki V18 test APK'sıyla aynı; CRC temiz. Bağımsız denetim aynı sonucu elde etti. İmza anahtarı kaynak/QA/ZIP içinde yok. AAPT2 Godot şablonu themed-icon kaynağı uyarısı ve bağlı Android cihaz/ADB yok; paket oluşturma, CRC ve imza başarılı, gerçek cihazda yükleme/launcher testi yapılmadı.
- Ayarlar → Kontroller → **Performans göstergesi**: FPS, son 0,5 saniye ortalama kare aralığı (ms) ve işlem belleği (Android/Linux RSS varsa, yoksa pozitif Godot statik bellek veya N/A). Varsayılan kapalı, tercih cihazda saklanır. Sayacın headless yazılımsal ölçümü telefon garantisi değildir, ekran görüntüsünde özellikle etiketlendi. APK derlenmiş kaynaklarda Linux RSS ölçümü görüldü; kullanıcı telefonunda gerçek sıcaklık/FPS ayrı.
- Ayrı package ID eskiden com.muhammed.canardi.v18 idi; eski uygulamanın private kayıt alanı yeni kimliğe kendiliğinden aktarılmaz. Önceki uygulamayı kaldırmayın. Aynı dizinde gerçek test kayıt göçü doğrulanmış, fiziksel cihazlar arasında içe/dışa aktarım aracı bu görevde yapılmadı. SIGNING.md güvenli saklama.

## 3. Üç görsel pilot
- Çanardı: önceki V20-C düz kare taş şerit yerine 3 taş materyal ailesi (granit, aşınmış kumtaşı, çakmaktaşı), kırık paver kenarı, yosun derzi, toprak ara geçişleri ve asimetrik, kıvrımlı değişken genişlikte yol/avlu. Fiziksel dört mevcut yaklaşım ve kapı/çarpışma yerleri korunur; tamamen yeni sokak topolojisi değildir.
- Gölgeli Koru: 4 farklı silüet (45 çam, 38 geniş meşe, 25 eski geniş taç, 24 huş; örnek taranan mevcut sektörler), doğal büyüme cebi/açıklıklar. Gerçek oyuncu/düşman örtüşmesi kontrolünde sadece örtüşen yaprak tacı kısmen soldurulur, alt gövde/kök/ayak izi yerinde opak. 36 rüzgâr pozu maskesi ve 43/43 dünya kontratı, 18.096 önceki walkability örneği aynı.
- Kahraman/düşman: orijinal sınıf/silah/giysi ve animasyon korunarak zemine karşı 2 px koyu kenar, seçici değer yükseltme; ayak teması/vuruş hizası değişmez. 52 mantıksal gövde → 54 dış kontur yüksekliği, her iki oranda 116 kare, 37.362 asıl gövde hücresi / 12.248 bitişik kontur pikseli; 3 sınıf aynı dokunma hareketi ve saldırı başlangıcı. Yeni fiziksel hitbox yok.
- Kök Labirenti ID1: özgün Diken Nöbetçisi (4 yön ×5 poz; 20 kare), kilitli dairesel kök patlaması + yönlü beş diken yelpazesi (öfkede 8, implementasyon var fakat öfkeli sekiz mermi bireysel tetiklenmedi). Farklı uyarı, gerçek hasar ve mermiler, kapak/engel davranışı ve eski HP/ödül sözleşmesi. 3 oda zemin derinliği, kökler, sütun/gölge, meşale ve ışık kontrastı. 34/34 odaklı her oran; 875/875 çarpışma; normal 21 oda/7 tekil ödül. 
- Pilot otomatik kontrol boyutu .90→.80, görünür alan yaklaşık %21 daha küçük (.8/.9)^2; saydamlık .82→.65. Eylem kümesi kenarlara doğru kaydırıldı. Kullanıcı kişisel ayarları/solak modu ve dokunma hedefleri korunur. Pilot dışı otomatik ayar 1.0/1.0 ve eski konum.
- Dış alan bağımsız kapsam kanıtı: 7 şehir koordinatı örnekleri 7/7, başka iki bölge day/night 4/4, diğer 6 zindan boss odası iki oran 12/12 piksel düzeyinde aynı. PNG envanteri 1015→1057, yalnız 6 mevcut pilot PNG değişti (3 köy karo, 3 ID1 hall) ve 42 yeni özgün/önceki varlıktan türev, silinen yok. FreeGameAssets ve itch öncelikli arandı, uyuşmayan assetler kullanılmadı. Herhangi bir referans oyun varlığı kopyalanmadı; eski kaynak art lisansları ayrıca yeniden sertifikalanmadı. 
- Bu, Xaliora kalitesine eşit olduğunun kanıtı değildir. Ormanın eski fiziksel yerleşimleri ve dört ana yaklaşım korunur; bazı yapılar eski görsel kimlikte. Yeni muhafız karanlık palette ve diken uyarısı zemindeki altın çizgilerle yakın renkte, gerçek telefon okunabilirliği açık.

## 4. Teknik
World.gd 6797→3696 satır (yeni V21 özellikleri dahil). WorldHUD.gd 1073, WorldCombat.gd 855, QA/WorldQA.gd 1880. World otoritatif veriyi korur, HUD ve savaş gövdeleri ayrıdır, public çağrılar korunur. Test/film implementasyonları yalnız QA; üretimde dinamik opsiyonel kaynak bulunmaz. APK denetimi QA/WorldQA dahil tüm QA içeriğinin, imzalama anahtarının bulunmadığını gösterdi; HUD/Combat üretim derlenmiş GDC varlıkları bulunur. Source QA uyumluluk girişleri World'de küçük delegasyon köprüleri olarak kalır. Ayrım öncesi saf V20-C refactor baseline 11/11, 8/8 16:9 ve 20:9 eşleşmiş görüntü bayt/RGBA aynı; sonra birleşik V21 11/11 ana regression exit0 ve 0 SCRIPT ERROR.
- Değişen üretim dosyaları: World.gd, WorldHUD.gd (yeni), WorldCombat.gd (yeni), Painter.gd, Frontier.gd, Land.gd, SaveStore.gd, GameAudio.gd, export_presets.cfg. project.godot, World.tscn ve orijinal audio dosyaları değişmedi. QA/WorldQA.gd yeni; QA/V21_* ve QA/V21 denetim/görseller; README güncellendi. Üretim PNG değişiklikleri bağımsız listede QA/V21/Independent/assets_diff.log. 
- Birleşik test 20 grup ilk geçiş: 18 temiz; eski sabit sağ pozisyon assert'i V21 bilinçli yeni tuş yeri nedeniyle bir hata verdi (orijinal test ve çıktı saklandı), yeni test tam yeni sağ pilot koordinatı **ve** uzak bölgenin eski konumu/boyut/opacity doğrular. 16/20 her iki yenilenmiş test exit0/0 SCRIPT ERROR. Eski ses testi 92/92 davranış geçti ancak anlık SceneTree kapanışında 16 ObjectDB/8 kaynak uyarısı; refactor öncesi/sonrası kısa ani kapanış testinde eşleşen OGG oynatma uyarısı (2/3 her ikisinde). V21 test kopyasında normal ses kapanışı sonrası çerçeve/oynatıcı drain + viewport free ile **92/92, 92/92**, sıfır hata. Eski negatif loglar saklandı. Gerçek telefon zorla öldürme/OS lifecycle henüz sınanmadı. Tam APK normal giriş ve normal çık/restart Linux örneğinde hata yok.
- Birleşik ayrıca A çarpışma20/20, B savaş64/64, ekonomi33/33, dünya43/43, karakter 116 varyantı/2 oran, kontrol25/25 her oran, yeni 34/34 boss her oran, 875/875 zindan sınırları, 21 oda/7 ödül. Özgün 11 kullanım ve QA script/engine smoke sonuçları Logs. 
- 60 FPS, fiziksel Honor 200 Pro ısınması, dokunmatik gecikmesi/hardware back, Android gerçek ses seviyesi, Android güç kaybı ve kayıt taşıma, gerçek insan oynanışı test EDİLMEDİ. Test sonrası yalnız özel Android denemesi, yayın değil. 

## ENV13 görsel kalite denetimi, kapsamlı pilot
| # | Aşama | Durum | Uygulama / kanıt / sınır |
|---|---|---|---|
| 1 | Procedural modelling | PASS pilot | 3 organik modüler karo, 4 ağaç silueti, üç room görseli ve 20 guardian poz; gerçek motor kareleri ve geometri. |
| 2 | Hydraulic erosion | N/A | 2D piksel zemin; 3D erozyon yok; köprü/su/rota mevcut. |
| 3 | Instanced foliage | PASS pilot | Yerleşimler/footprints korunmuş, 4 tür yoğunluğu ve 36 yaprak maskesi doğrulandı; mobil draw-call/FPS yok. |
| 4 | PBR materials | N/A | 2D bake taş/kök malzeme ton rampaları; gerçek PBR yok. |
| 5 | Surface imperfections | PASS pilot | Aşınmış yarık taş, kırık kenar, yosun derz, kök dokusu gerçek kareler. |
| 6 | Golden hour lighting | DEFERRED | 10:05 ve 22:00 aynı kamera; gün batımı özel test yok. |
| 7 | Global illumination | N/A | Fiziksel 3D GI yok, mevcut 2D day/night ve yerel meşale rengi. |
| 8 | Ambient occlusion | PASS pilot | Ayak/temas gölgesi, sütun/gövde/taç yakınlığı; 2D baked AO benzeri, SSAO değil. |
| 9 | Subsurface scattering | N/A | SSS yok, 2D sprite renk/kenar kontrastı. |
| 10 | Fresnel reflections | DEFERRED | Mevcut su ve çeşme korunmuş; ayrı yansıma hareketi ölçülmedi. |
| 11 | Volumetric light | N/A | Yerel 2D ışık ve contrast; gerçek hacimsel ışık değil. |
| 12 | Wind animation | PASS sınırlı / DEFERRED fiziksel | 36 rüzgâr maskesi ve kök opacity, hareket pipeline korunuyor. Gerçek telefonda hareket/ısı ölçülmedi. |
| 13 | Aerial perspective | DEFERRED | Gündüz/gece karşılaştırması var, uzaklık/hava hareketi fiziksel görsel kabul yok. |

Görseller gerçek motor yazılımsal çıktı, yalnız çerçeve/etiket, aynı kamera ve kapsam; karakter ayrıntı karşılaştırmaları ilgili uzman izole testinden. C/önce kaynaklar korundu. Telefon kontrol listesi ve güvenli imza saklama ayrı iki MD dosyasında.
