# Çanardı • Yedi Diyar

## V20 • B / Ekonomi, savaş, ses ve ayarlar

Boran atölye, Rıza ekipman, kervan ücret; Macera ve Zorlu risk seçenekleri, yeni oyuncu için isteğe bağlı hareket/saldırı/atılma/kuşanma ipuçları. Savaş özel temas efektleri ve ağır/son vuruş 60 ms. 35 özgün ses dosyası; duraklatma Ayarlar ile ses, titreşim, efekt, zorluk ve ayrı manuel yedek. Mevcut A paket kimliği, kayıt sürümü ve eski kaynaklar korunur. APK oluşturulmadı. QA/V20B/REPORT.md test ve sınırlar.

## V20 • A / Kritik dayanıklılık

Godot 4.8 GL Compatibility, source-only. Kayıt V20 ayrı, .bak ve uyarı; eski V18/V19 korunur. Can durumu V20 kaydında korunur, Android geri duraklatır, çıkışta kaydeder. Ana görev yaratıkları ve mermiler gerçek katı ayak izlerine çarpar; su mermiyi durdurmaz. 20:9 expand ve kenara/safe area uyumlu HUD; 16:9 eşdeğer. Yeni paket kimliği com.muhammed.canardi, V20 APK oluşturulmadı; eski APK verileri otomatik taşınmaz. Ayrıntı, kanıt ve sınırlar QA/V20/REPORT.md.

Godot 4.8 Compatibility ile çalışan tek oyunculu 2D keşif ve savaş prototipi.

## V19 • Can barı ve canlı menüler

Karakterin başındaki Aras adı kaldırıldı; can barı oyuncunun üzerinde 44×8 mantıksal piksel, ortak 2×2 yoğunlukla çizilir. Can tamken yeşil, yarıdan itibaren sarı, dörtte bir ve altında kırmızı. Sol üst can bilgisi korunur. Menü başlıkları, açılış çerçeve geçişleri, hareketli ince ışık çizgileri, seçili heybe hücresi, sınıf yetenek aurası, portre animasyonu, harita işareti, günlüğün etkin satırı ve diyalog portresi hareketli. Menü animasyonu zaman çizgisi savaş/saat/NPC hareketini ilerletmez; butonların konumu değişmez. Başarımlar içindeki Ek görsel efektler seçeneği yeni menü süslerini kapatır. V18 kayıtları aynı kullanıcı veri dizinindeyse aktarılır. V18 dosyası korunur.

Sadece Godot kaynak devri; Android APK oluşturulmadı. Test kanıtı QA/V19/REPORT.md.

## V18 • Yedi zindanın odaları

GPT'nin V17 kaynak devridir. Üç kalıcı sınıf, ustalar/yeminler, yedi şehir, kervan ve mevcut dünya korunur. Her yedi zindan Giriş mahzeni → Nöbet galerisi → Mühür salonu olarak üç ayrı oda içerir. Oda düşmanları temizlenince kuzey geçidine yürü ve İlerle düğmesine dokun. Güney geçidi çıkıştır. Ara çıkış ve yeniden açılış eski tasarım gibi dünya girişinde, sıfır oda ilerlemesiyle başlatır. Son ödül tek seferdir. Yedi muhafızın %75/%100 adak can oranı korunmuş, canları güçlendirilmiş, öfke uyarıları, savaş konumları ve sütun engelleri eklenmiştir. Eski V17 kayıtları aynı uygulama veri dizinindeyse aktarılır, V17 değişmez. Android paketi ayrı uygulama kimliğindedir; eski APK kaydı kendiliğinden taşınmaz.

Yedi bölgeye ayrı palet ve yüzey motifleri, üç oda tipi, 42 özgün yerel çizim. Ortak 2×2 piksel ızgarası. Hazır çizimler art dizininde; QA/V18/draw_vaults.py yeniden üretim betiğidir. Denetim: QA/V18/REPORT.md. Kaynakta kullanıcıya ait gerçek kayıt veya imzalama anahtarı yok. Android dışa aktarmak için kendi imzalama ayarını gir.

## V17 • Ustaların yemini

Godot 4.8 ile project.godot dosyasını açıp F5 ile başlat. Aynı kullanıcı dizinindeki V16 karakterinle devam edebilirsin. V17 ayrı dosyaya kaydeder.

**Günlük → Sınıf sınavı → Ustayı işaretle** yolunu izle. Çanardı çeşmesinin güneyinde, iki ev arasındaki renkli kilimde kendi sınıfının ustası seni bekler. Yaklaş, Usta düğmesine dokun ve sınava başla. İlerlemeyi üstteki göstergeden veya günlükten kontrol edebilirsin. Sınavlar temel saldırıyla yapılır. Oyun, düşmana bir kez isabet eden saldırıyı aynı sınav için iki kez saymaz.

| Usta | Sınav | Yemin meydanı | Ödül |
|---|---|---|---|
| Turgan | Üç ayrı kombonun üçüncü darbesini isabet ettir. | Şafak Hisarı | Kor Yüreği |
| Suna | Ok hedefe vardığında arada en az 150 oyun birimi olsun. Beş isabet gerekir. | Yeşilhisar | Rüzgâr Gözü |
| İlya | İki saniye içinde aynı düşmana tekrar Buz Oku isabet ettir. Dört takip isabeti gerekir. | Buz Tacı | Kış Mührü |

Sınav bitince günlükten meydanı işaretle. Ustanın yanına savaş dışında dön ve yemin kartlarından birini seç. Meydandaki muhafızla çatışmaya girersen önce dövüşü bitir. İlk seçimde 85 TP ve en az epik, satışa kilitli bir tılsım kazanırsın. Tılsımı heybenden kuşanabilirsin. Yemin gücü tılsımdan bağımsızdır. Aynı meydanda ücretsiz değiştirilebilir. Eski karma kayıtlarda temel saldırı sınıfının yemini çalışır ve her sınıfın ilerlemesi ayrı tutulur.

- **Can özü** üçüncü vuruşta bir kere 8 can verir. **Çelik adım** atılmadan sonra 1,4 saniye alınan hasarı yarıya indirir.
- **İkiz ok** üçüncü temel atışa daha zayıf bir ok ekler. **Delici kiriş** temel atışları delici yapar ve ilk hedefin arkasındakilere okun hasarının %25'ini ekler.
- **Kırağı bağı** art arda isabette hedefi kısa süre dondurur. Aynı hedefte 3 saniyede bir çalışır. **Buz akışı** isabet eden temel atış başına özel yeteneğin bekleme süresini 0,4 saniye azaltır.

QA/V17 altında test günlükleri ve yeni piksel çizimlerini yeniden üretmek için mentors.cjs bulunur. Hazır görseller art dizinindedir. Betik gerekiyorsa proje kökünden Node.js ve @napi-rs/canvas ile çalıştırılır.

Test komutu `godot --headless -- --oath-test --grid-check`. Saldırı testi sabit uzaklıkta tutulan yüksek canlı bir hedef kullanır. Bu denetim güç dengesini ölçmez. Tanıtım videosu hazırlanmış ilerleme ve kamera konumlarıyla kaydedilmiştir.

## V16 • Karakter seçimi

Godot 4.8 ile project.godot dosyasını açıp F5 ile başlat. Bu sürüm tek kahraman ve tek kayıt kullanıyor. Yeni bir karakter için ilk ekranda bir karta dokun, ardından **Sınıfı seç ve başla** ile onayla. Klavyede 1, 2, 3 veya yön tuşlarıyla kartı seçip Enter ile başla. Seçim Aras'ın o kayıttaki kalıcı sınıfıdır. Aşağıdaki eski sürüm notlarında anlatılan karma yollar mevcut karakterlerde korunur.

| Sınıf | Başlangıç seti | Temel, özel ve nihai beceri | 2 / 3 nadir veya üzeri parça |
|---|---|---|---|
| Savaşçı | Kor Kılıcı, Çelik Zırh, Aslan Mührü | Üçlü Kesik, Kor Çemberi, Yer Kıran | +10 / +20 can |
| Okçu | Koru Yayı, İzci Derisi, Şahin Gözü | Hızlı Atış, Beşli Yaylım, Ok Yağmuru | Atış aralığı %4 / %8 kısalır |
| Büyücü | Ayaz Asası, Buz Cübbesi, Ay Taşı | Buz Oku, Ayaz Halkası, Yıldız Düşüşü | Özel ve nihai hasar +5 / +10 |

- Portre veya C sınıf ağacını açar. Sınıf kökü ilk puanı kullanır. 6 pasif düğümün ardından ileri ustalıkta 4, 4 ve 5 rütbeli üç dal bulunur. Zirve açılınca bu dallar 8, 10 ve 12. seviyelerde kullanılabilir. 20. seviyede bütün rütbeler alınabilir.
- Önce Mina'nın koru görevini tamamla ve seviye 2'ye ulaş. Özel becerinin **Öğren** düğmesini kullan. Nihai beceri için Boran'da özü işleyip seviye 3'e ulaş. Ustalık ekranında her saldırı için iki seçenek vardır.
- Köyde savaş dışındayken puanları geri alabilirsin. Sınıf ve öğrenilen beceriler korunur. Yeni ganimetler sınıfına uyar. Zırhın nadirliği kıyafetin renk vurgusunu değiştirir.
- V16, aynı kullanıcı dizinindeki V15 kaydını okuyabilir. Önceden yol seçmiş karakter eski ağaçla devam eder. Henüz yol seçmemiş kayıtta sınıf ekranı gelir. Dolu ekipman yuvalarının başlangıç eşyaları heybeye eklenir. V15 dosyası korunur.
- QA/V16 içinde test sonuçları ve eşya simgelerini üreten Node.js betiği bulunur. Çizimler hazırdır. Yeniden üretmek gerekirse proje kökünden @napi-rs/canvas ile çalıştırılır.
- Denetim komutu `godot --headless -- --origin-test --grid-check`. Sınıfları, ilk saldırıyı, ekipmanı, seti, sınıf kısıtını, beceri kilitlerini ve puan sıfırlamayı sınar. Video gelişmiş ağacı ve ganimeti göstermek için hazırlanmış kayıt durumları kullanır.

## V15 • Yedi şehir

Godot 4.8'de project.godot dosyasını içe aktar ve F5 ile başlat. Bu paket kaynak projedir. Önceki sürümün Android kurulum notları V14'e aittir.

Mini haritaya dokun. Sol üstte **Keşif yerleri** düğmesiyle katman değiştir. Bir simgeyi seçince hedef oku ve kalan mesafe görünür. **Kervanlar** ile ticaret haritasına dön.

| Bölge | Şehir | Meydan |
|---|---|---|
| Çanardı Vadisi | Şafak Hisarı | Sancak meydanı |
| Gölgeli Koru | Yeşilhisar | Okçular korusu |
| Ayaz Tepeleri | Buz Tacı | Kristal avlusu |
| Sazlıklar | Sazliman | Kayıkçı çarşısı |
| Kehribar Ormanı | Kehribar | Hasat pazarı |
| Kızıl Kum | Güneşhan | Tüccar divanı |
| Kül Boğazı | Külkemer | Demir ocakları |

Her bölgede kulenin dibinden mezarlığı işaretle. Adak ateşini yakarsan zindanın son muhafızı yaklaşık dörtte bir daha az canla başlar. Doğrudan zindana gitmek de mümkün. Her zindan tek salonda iki, üç ve son olarak bir seçkin düşman çıkarır. Son dalgada altın, deneyim ve eşya kazanırsın. Ödül her zindanda bir kez verilir. Erken çıkışta dalga ilerlemesi sıfırlanır. Oyunu içeride kapatırsan girişte devam edersin. Şehir binaları dış mekân dekorudur. Kule ve mezarlık etkileşimleri açık alanda gerçekleşir.

Kalıcı kayıt aynı kullanıcı dizininde mevcut V14 dosyasını okuyabilir. Yeni yapılara veya suya denk gelen geçersiz konumlarda karakter köye taşınır. Eski dosya korunur.

### Doğrulama

QA/V15 dizini Godot test günlüklerini ve yeni ortam çizimlerinin üretim kodunu içerir. Hazır çizimler art altındadır. Üretim kodları Node.js, sharp ve @napi-rs/canvas ile proje kökünden çalıştırılır. Normal oyun için bunlar gerekmez.

- godot --headless -- --realmtest --grid-check ile şehir, hedef, adak, dalga ve ödül kontrollerini tekrarla. Dalga testinde düşmanlar doğrudan yüksek hasar alır. Bu test zorluk ölçmez.
- --travel ve --roadtest ile arazi ve kervanları denetle.
- V15 görüntüleri otomatik kamera ve hazırlanmış karakter durumlarıyla oyun motorunda çekildi. Portre puanları, av ilerlemesi ve şehirler arası geçişler normal bir başlangıç kaydını temsil etmez.

## V14 • Kervan Yolları

Çırak'ın V13.1 kaynak projesinden devam eder. Godot 4.8 ile project.godot dosyasını içe aktar. APK arm64-v8a için ayrı kurulur. İmzalar farklı olduğundan telefondaki V13.1 verisini otomatik kullanmaz. Eski uygulamayı silme. Masaüstünde aynı kullanıcı dizininde bir önceki kayıt varsa V14 kopya üzerinden devam eder. Kayıt geçici dosyaya yazılarak mevcut dosyanın yerini alır.

- Köyde çeşmenin kuzeyindeki tarlada Biç'e dokun. Üç demetle değirmende Öğüt seçeneğini kullanarak bir iksir al. Altı parsel yeni oyun gününde yenilenir.
- Günlük → Keşif defteri veya N ile kervan haritası listesini, dokuz türün av sayısını ve altı başarımın durumunu incele. Ek doğa efektlerini Başarımlar sekmesinden kapatabilirsin. Av istatistikleri V14 ile başlar.
- Çanardı'nın doğusunda, köprüden önceki çizgili tezgâh ilk duraktır. Kampta lideri yenip sandığı açınca pazar kurulur. Altı muhafızın mührü ve Şafak Hisarı ziyareti de durak açar. Köyle birlikte toplam 29 durak var.
- Durağı seçip Hedefi izle ile yön al. Açık bir pazarın yanındayken savaş dışında başka bir açık durağa gidebilirsin. Yolculuk saati sekiz saniye ilerletir. Köy pazarından açtığın numaralı durağa bir kez yük götür. Teslimat sırasında hızlı yolculuk kapanır. Hedef pazarda Teslim et ile altın ve iksir al. Vazgeçmek için köyde yükü bırak.
- Kayıtlar ve kontroller QA/V14 altındadır. Otomatik yol testi açık duraklarla başlar. Kamp testi muhafızları doğrudan test hasarıyla yener. 24 saniyelik sessiz görüntüde ilerleme ve av verileri önceden ayarlanmış, bölgeler arasına kesmeler konmuştur. Bunlar fiziksel Android performans ölçümü değildir. Önceki sürümlerin denetim notları tarihsel bilgi için korunmuştur.

## V13.1 • Bağımsız denetim düzeltmeleri

Ölüm ve yeniden yüklemeden sonra ilk avdaki daha önce öldürülen yaratıklar yeniden ödül üretmez. Eski öğrenilmiş hibrit yollar/beceriler respec sonrasında yeniden kazanılabilir, yeni oyuncu kapıları korunur. Seviye bildirimi üst orta alana taşındı. Ayrıntılar QA/V13_1_AUDIT.md.

## V13 • Aras'ın eğitimi ve savaş reformu

- Yeni oyun tek Aras ile başlar; kılıç kesik, atılma, şifa iksiri. İlk yol için Mina'nın av görevini üstlen. Köyde portreden Kılıç, Avcı veya Ayaz'ı seç; yalnız temel beceri öğrenilir. Koru avı ve seviye 2 özel beceri, Boran'ın öz işlemesi ve seviye 3 nihai beceri hakkı verir. Hak geldiğinde Yol Ağacı'ndan ayrı öğren.
- İkinci ve üçüncü yol kökleri seviye 4 ve 7'de açılır. Savaş dışında karma beceri dizilimi kur. Başarılı saldırı aktivasyonları kullanılan okulun yetkinliğini yükseltir; aynı çoklu saldırı bir kazanım sayılır. Boş saldırı ve beşten fazla düşük seviyeli hedef işleme puanı sağlamaz. Rank 1–5 eşikleri 0/10/35/75/130. Kılıç +1 hasar/rank, Avcı temel saldırı aralığı -%2/rank, Ayaz normal dondurma +0,1 sn/rank. Derin dallar yetkinlik ister. Kazanılan eski yollar korunur; eğitimi sıfırlamak yetkinliği silmez.
- Seviye 20 XP eşiği 5725 yerine 8785; ilk iki geçiş 100 TP kalır. Eski kayıt seviyeleri ve seviye içi ilerleyiş oranı korunur. Düşman saldırı/kovalama ve grup hareketi yeniden dengelendi; normal koşu 292, yürüme 188 birim/sn, atılma mesafesi aynı.
- Heybe: sadece gerçek üç kuşanım yuvası, 12 eşyalı sayfalı ızgara, nadirlik çerçeveleri, özelliği ve mevcut eşyaya farkını gösteren karşılaştırma, kilitli eşya satış koruması ve iki aşamalı satış.
- 42 özgün piksel ikon; aktif/kilitli durumlar ayrılmış. Sis ve tam ekran ışık katmanları azaltıldı, kahramanın sürekli parıltısı kaldırıldı, fenerlerin kaynakları korunarak zemin ışığı eklendi; nearest filtre. Dünya, hikâye, ödüller ve mevcut ikon dışı görseller korunur.
- Android test APK'sı ayrı kurulumdur. V12 sürümünün telefondaki uygulama verisi otomatik kopyalanmaz; masaüstü/source aynı kullanıcı klasöründeki V12 kaydını ayrı V13 dosyasına dönüştürebilir. Gerçek cihaz testi yapılmadı.

## V12 • Aras'ın yolları

Godot 4.8 ile project.godot dosyasını aç ve F5 ile başlat. Yeni oyun doğrudan Efe ve Lale'nin kaybolduğu geceye girer. Aras'ın görünümü, hikâyesi, eşyaları ve seviyesi seçtiğin yoldan bağımsızdır. İlk puanı harcayana kadar başlangıç kılıç becerilerini kullanabilirsin.

1. Sol üstte Aras'ın portresine dokun veya C'ye bas. Her seviye bir puan verir. İlk puan başlangıçta hazırdır. Üst sınır 20 puandır.
2. Kılıç, Avcı veya Ayaz simgesini seçip Aç düğmesine dokun. İlk yol üç yuvayı doldurur. Diğer yolları açtığında sağdaki becerilerden istediğini kuşan. Bunun için savaşın bitmiş olması gerekir.
3. Her yolun iki yan kolu var. İki koldan herhangi birini ilerleterek zirveye ulaşabilirsin. Sarsılmaz, Pusu ve Kırılgan Güç arasından yalnızca biri etkin olabilir. Pasifler o yolun becerilerini kullanmadığında da çalışır.
4. İki yol arasındaki özel bağlantıları açabilirsin. Akın atılma sonrasında hasarını artırır. Kar avcısı sersemlemiş düşmana vurdukça can verir. Üç tını için üç yol da açık olmalı ve her yuvada ayrı bir yolun becerisi bulunmalı.
5. Köy çeşmesi civarında savaş dışında bir düğümü seçip puanını geri al. Sonraki düğüm ona bağlıysa önce onu kaldır. Kullanılan bir yolu kaldırmak için önce becerilerini değiştir. Tüm ağacı temizlemek için Puanları geri al düğmesine iki kez dokun. Ustalık tercihleri korunur.

Örnek rota — Kılıç ile başla, ikinci seviyede Ayaz'ı açarak Ayaz Halkası'nı kuşan. Üçüncü seviyede Avcı'yı açıp Ok Yağmuru'nu tak. Dördüncü puanla Üç tını'yı açarak her vuruşa 8 hasar ekle.

Eski kayıtta seçilmiş sınıf ilk yoluna dönüşür ve bir puan sayılır. Diğer seviyelerinin puanlarını yeniden dağıtabilirsin.

## V11 • Mobil arayüz

Godot 4.8 ile project.godot dosyasını içe aktar. F5 ile başlat.

- Sol üstte kırmızı can, altında on parçalı turkuaz tecrübe çubuğu bulunur. Kesin tecrübe değerini Heybe'de görebilirsin. Düşük canda gösterge yanıp söner. Yeteneğin dolmasını halka ve kalan saniyeler gösterir.
- Günlük düğmesi veya görev satırı ana görevi açar. Portre yol ağacına, sağ üstteki simgeler ustalığa, heybeye ve haritaya götürür.
- NPC yakınında kısa konuşmalar görünür. Konuş düğmesiyle açılan diyalogda üst balonu oku ve alttaki iki yanıttan birini seç. Sağ üstteki çarpı konuşmayı kapatır. Klavyede 1, 2 ve Esc kullanılabilir.
- Heybede eşyayı seçip Kilitle'ye dokun. Kilit, kuşanmayı engellemeden satışı önler. Güce göre düğmesi eşyaları sayısal bonus değerine göre sıralar. Satış iki dokunuşla onaylanır.
- V11 ve V10 kayıtları aynı kullanıcı dizininden alınır. Yeni kayıt ayrı dosyaya yazılır.

## V10 • Yedi Mührün Sessizliği

Godot 4.8 ile project.godot dosyasını içe aktar ve F5 ile çalıştır. Kayıt uyumluluğu için uygulamanın dahili adı korundu.

Köy çanı sustuğunda Efe ile Lale'nin peşinden doğu köprüsüne uzanan 15 saniyelik açılış başlar. İleri veya Enter ile sıradaki sahneye, Atla veya Esc ile doğrudan şafağa geç. Çeşmenin solundaki Mina ile konuş. Sol çubukla yürü, Konuş düğmesini kullan veya yakındaki kişiye dokun.

Günlük düğmesi, görev satırı veya G ile beş aşamayı ve yan görevi görebilirsin. Ana görevi izle, özel harita işaretini kaldırarak ana yönü gösterir. İpuçları kapatılabilir. Köy çeşmesi yakınında çatışma dışındayken Öyküyü izle açılışı tekrar oynatır. Eski kayıtlar bu bölümü otomatik atlar.

Koru avından sonra Boran'ın silahını işlemesini sağla. Alageyik'ten tunç dili alıp Mina'ya dön. Çanı onarınca 80 altın kazanırsın ve çocuklar köyde dolaşır. Yeni sefer aynı avı tekrarlar. Altı dış mühür keşfe açıktır. İkinci hikâye bölümü, yaratık ansiklopedisi ve başarım sistemi bu sürümde yoktur.

## V9 • Yaşayan Çanardı

Bir oyun günü 12 aktif dakika sürer. Menülerde saat durur. Saat ve mektup durumu kayıtla korunur. Akşam sokak ışıkları güçlenir, gece uygun bölgelerde ateşböcekleri görünür. Sabah kelebekler yeniden çiçeklere döner.

Ada sarı pelerinli ulaktır. Rıza yeşil şapkalı gezgin tüccardır. Ada gündüz çeşme ile doğu yolu arasında dolaşır. Rıza güneydeki evlerin önünden geçer. Gece ikisinin de rotası kısalır. Yaklaş, Konuş düğmesini kullan ve mektubu Rıza'ya götür. Teslimat oyun günü başına bir kez 15 altın ve 25 TP kazandırır. Rıza'dan 6 altına iksir de alabilirsin.

Tilkiler ve tavşanlar uygun habitatlarda yakın çevre hücrelerinde doğar. Oyuncu yaklaşınca kaçarlar. Atılma veya kılıç savurma daha uzaktan ürkütür. Tavşanlar yakındaki tilkilerden de uzaklaşır. Uzak bölgelerdeki hayvanlar sürekli simüle edilmez.

### Piksel düzeni

1152 × 648 oyun kadrajında dünya 576 × 324 mantıksal piksel kullanır. Nesne ölçüleri ve görüntü konumu iki birimlik ızgaraya oturur. Yürüyüş ve çarpışma koordinatları hassas kalır. Kaynak resimler farklı çözünürlüklerini korur. Godot görsel boyutu ve alfa sınırını ortak ölçüye getirerek sonucu önbelleğe alır. Yazılar, harita ve dokunmatik düğmeler tam çözünürlüktedir. Cihazın son ekran ölçeklendirmesi fiziksel piksel oranını değiştirebilir.

## V8 • Kızıl Sancaklar

Köyden doğuya, köprü ve koru boyunca ilerle. İlk doğu kampı 3. seviyede. Daha kolay bir av için haritada köyün batısındaki veya kuzeyindeki 2. seviye sancağı seç. Sayı kamp seviyesini gösterir. Sancak hedefine yürürken suyu köprüden geç. Sarı noktalar dinlenme kampıdır.

- Yedi biyomda zorluk Çanardı'na uzaklık, biyom ve sefer sayısına bağlıdır. Canavarlar kendi doğma noktalarının seviyesini taşır. Her ek seviye temel canı %13,2 artırır, vuruşa 2 hasar ekler ve saldırılar arası beklemeyi kısaltır. Karakterle aradaki fark sol üstte gösterilir.
- İlk iki seviye artışı 100'er TP gerektirir. Sonraki her artışın maliyeti 25 TP yükselir. 20. seviyede güç artışı durur. Önceki kayıttaki toplam TP korunur ve yeni eğriye göre seviye yeniden hesaplanır.
- 21 kampta önce üç muhafızı, ardından lideri yen. Liderin alan saldırısından ve dairesel atışından kaç. Sandığa yaklaş ve Aç düğmesine dokun. Her kamp bir kez ödül verir. Sefer yenilense de temizlenen kamplar temiz kalır.
- Kızıl Pençe silah, Kül Nöbeti zırh, Zehir Ocağı tılsım verir. 10. seviye altındaki sandıklar en az nadir, 10 ve üstü en az epik, son temizlenen kamp efsanevi eşya verir.
- Gezgin yaratıklardan %28 ihtimalle ekipman düşer. Art arda dört boş avdan sonra beşinci gezgin garantilidir. Renkli ışığa yaklaşınca eşyayı alırsın. Senden en az beş seviye aşağıdaki gezginlerin TP ödülü azalır.
- Çantaya dokun veya B'ye bas. Parçayı seçerek mevcut eşyayla karşılaştır. Kuşanınca eski parça çantaya döner. Silah ek hasar, zırh en fazla %55 oranında hasar azaltma, tılsım azami can sağlar. Satış için iki kez onayla. Sekizden fazla eşyada okları kullan.

## V7 • Basılı tut ve bırak

Savaşçıda Yer Kıran, Okçuda Beşli Yaylım ile Ok Yağmuru, Büyücüde Yıldız Düşüşü parmağını kaldırınca çalışır. Kor Çemberi ve Ayaz Halkası tek dokunuşla çalışır.

- Kısa dokunuş menzildeki en yakın düşmanı seçer. Hedef yoksa karakterin baktığı yöne atış yapar.
- Düğmeye basıp sürükle. Alan becerilerinde mesafeyi, yaylımda yönü ayarlarsın. İkinci parmakla hareket edebilirsin.
- Güç 0,9 saniyede yüzde 30 ek hasara ulaşır. Tam dolduğunda da bırakmanı bekler. Hedefi seçerken oyun devam eder.
- Sağ üstteki İptal alanında bırak. Bekleme süresi başlamaz. Atılma ve menüye geçiş de nişanı iptal eder.
- Bilgisayarda düğmeyi fareyle sürükleyebilirsin. R veya Okçu için L basılıyken imleci sahnedeki hedefe götür. Esc ile vazgeç.
- Nişan alma için ayrı ayar gerekmez.

## V6 • Ustalık

Çantanın solundaki Ustalık simgesine dokun veya U tuşuna bas. Her satır bir yeteneği değiştirir. Bir seçenek etkinleştirdiğinde diğerini değiştirirsin. Değişiklik ücretsizdir ve savaş dışında her bölgede yapılır. Seçimler her beceri için ayrı saklanır.

- Seviye 1 • Temel saldırı. Okçu hedefleri delen ok veya hızlı atış seçebilir.
- Seviye 2 • 100 TP. Büyücü bir saniye daha uzun dondurma veya iki saniyeliğine yarı hasar seçebilir.
- Seviye 3 • 200 TP. Savaşçı ikinci bir darbe veya daha güçlü tek vuruş seçebilir.

Aşağıdaki değerler geliştirmeler öncesi temel yeteneklerdir.

## Yol becerileri

Tablodaki değerler pasif, seviye ve ekipman bonusları eklenmeden önceki değerlerdir.

| Yol | Büyük saldırı düğmesi • J | Ortadaki yetenek • L | Üstteki yetenek • R |
| --- | --- | --- | --- |
| Kılıç | Üçlü Kesik, 19 taban hasar, üçüncü vuruş ×1,85 | Kor Çemberi, 54 alan hasarı, 5 sn | Yer Kıran, 78 hasar ve 1,1 sn sersemletme |
| Avcı | Hızlı Atış, 17 hasar | Beşli Yaylım, ok başına 35 hasar, 4 sn | Ok Yağmuru, üç dalgada 34'er hasar |
| Ayaz | Buz Oku, 28 hasar | Ayaz Halkası, 42 hasar ve 1,8 sn dondurma, 6 sn | Yıldız Düşüşü, 0,78 sn sonra 112 hasar |

Üst yeteneğin bekleme süresi 10 saniye. Muhafız ve bölüm sonu düşmanlarında kontrol etkisi 0,45 saniyeyle sınırlı. Hedef menzildeki en yakın düşmandır. Gecikmeli saldırılar işaretli konuma düşer. Menzilli saldırılarda hasar, mermi hedefe değince hesaplanır. Atılma ve iksir tüm yollarda ortaktır.


## Başlangıç

ZIP arşivini tamamen çıkar. Godot proje yöneticisinden game9/project.godot dosyasını içe aktar. İlk doku aktarımı tamamlandığında F5 ile başlat. Dünya çalışma anında kurulur. Editördeki boş sahne beklenen davranıştır.

Mina, çeşmenin batısındaki yeşil çatılı dükkânın önünde gezer. Görevi alıp doğudaki köprüden geç. İki kurt ve iki yarasadan sonra Boran'a dön. Kor özü hasarı artırır, Pınar özü vuruşta can verir. Alageyiğin ikinci evresinde mermilerin arasından atıl. Son ödülü Mina verir.

Dünyayı keşfetmek için ilk görev zorunlu değil. M ile haritayı aç ve üzerine tıklayarak hedef işaretle. Haritadaki ok yön gösterir. Engelleri elle dolaş. Turkuaz nokta seni, sarı noktalar kampları, mavi halkalar balık kıyılarını gösterir. Haritanın alt açıklamasına tıklamak seçimi siler.

| Girdi | İşlev |
| --- | --- |
| WASD veya zemine tıklama | Hareket |
| Shift | Koşu aç veya kapat |
| J veya boşluk | Basılı tutarak temel saldırı |
| K / L / H | Atılma / özel beceri / iksir |
| E | Konuşma, kamp, toplama, maden veya balık |
| M / B | Dünya haritası / heybe |
| 1 / 2 / Esc | Seçim veya kapatma |

Sol alttaki kolu sürükle. Yanındaki çizme koşuyu açar. Sağda büyük saldırı düğmesini basılı tutarak saldır. Kanatlı çizme atılmayı, iki beceri simgesi yetenekleri, kırmızı şişe iyileşmeyi sağlar. Eylem düğmesi yakındaki nesneye göre değişir. Sağ üstteki mini haritaya dokunarak yedi merkezi gör ve hedef seç. Kırmızı noktalar düşmanları gösterir. Çanta simgesi heybeyi açar.

## Yolculuklar

| Hedef | Çanardı'ndan rota | Ortam |
| --- | --- | --- |
| Şafak Hisarı | Kuzeybatı | Güvenli kamp ve altın kartal |
| Güz Kulesi | Güneybatı | Kehribar yaprakları ve gözetleme kulesi |
| Saz Gözcüsü | Batı | Söğütler, göl ve sazlar |
| Yaban Otağı | Gökçay'ı geç, korunun doğusuna ilerle | Çam ormanı ve avcı kampı |
| Buz Tacı | Kuzey | Karda ayak izleri, donmuş çamlar ve kristal |
| Kül Kemeri | Doğu | Köz, obsidyen ve harabe |
| Güneş Hanı | Güneydoğu | Kumda izler, akasya ve kervansaray |

Altı muhafızın her biri ilk yenilgisinde bir mühür, 65 TP, 35 altın ve bir iksir verir. Altısını tamamlayınca 300 altın daha kazanırsın. Mühürler kayıt boyunca kalır. Her muhafızın ayrı bir can değeri var. Üç yaratık türü bölgelere göre paylaşılır.

Kamplarda dinlenebilir, iki otla iksir üretebilir ve üç cevheri 18 altına satabilirsin. Demirci görevine gereken iki taşı satamazsın. Gölün güney kıyısındaki işarette E ile oltayı at, Yakala mesajında yeniden E kullan. Beş başarılı ot veya maden toplamasından sonra ilgili verim ikiye çıkar. Kaynaklar kayıt başına tek kullanımlık. 48 küçük kamp ve Şafak Hisarı var. Yaban düşmanları en az 60 oyun saniyesi sonra, oyuncu doğma noktasından 300 birim uzaklaşınca yenilenir. Yeniden açılışta bu süre sıfırlanır. Goblin, örümcek ve zırhlı iskelet dahil altı tür devriye gezer. Ana köydeki iki NPC'nin dışındaki ateşler menüyle çalışır.

## Kayıt ve mimari

user://canardi_17.save ilerleme ve konumu tutar. Aynı kullanıcı dizininde V16, V15, V14, V13.1, V13, V12, V11, V10, V9, V8, V6 veya V5 kaydı varsa ilk açılışta içeri alınır. Önceki dosya korunur. Çatışma ortasında kapatınca yaratık canları sıfırlanır. HTML kayıtları aktarılmaz.

28.800 × 19.200 dünya birimi, 24 × 16 zemin parçası. Kamera payıyla karakter merkezinin dolaşım sınırı 27.600 × 18.420 birimdir. Göller, yapılar ve benzeri engeller bu alanın bir kısmını kaplar. Camera2D 1152 × 648 kadraj kullanır. Karakter yüksekliği 36 piksel. Harita ölçeği 32 birim/metre olarak seçildi.

Zeminin 384 parçası 600 × 600 piksel olarak üretildi. Oyuncu etrafındaki en fazla 9 zemin parçası önbellekte tutulur. Tek World.tscn sahnesinde 5 × 3 çevre hücresi tutulur. Her hücre 600 × 600 birimdir. Sınırda eski hücreler çıkarılıp yeni bitkiler, kaynaklar ve çarpışmalar sabit tohumla kurulur. Yürürken sahne geçişi veya yükleme ekranı yoktur. Köye dön seçimi ve yenilgi doğrudan konum değiştirir. İlk açılışta bekleme ve cihazda kare süresi dalgalanması mümkün.

Özgün PNG varlıklar bu proje için üretilen piksel çizimlerinden ayrıldı. Prosedürel zemin, küçük doku detayları, yazı atlası ve GDScript ses efektleri eklendi. Xaliora malzemeleri kullanılmadı. Kamera, köy yapısı ve hava için incelenen referanslar aşağıda.

- https://www.instagram.com/reel/DhZqKLBsFuA/
- https://xalionis.com/kick/xaliora
- https://xalionis.com/kick/xaliora/yama-notlari#2026-12-23-beta-8

## V21 – özel Android deneme sürümü (29 Aralık 2026)
Kayıt kurtarma, performans sayacı, Çanardı/Gölgeli Koru/Kök Labirenti sanat pilotu, özgün muhafız ve HUD/savaş/QA ayrımı. Ayrıntılar, değişen dosyalar, gerçek Godot yazılımsal önce/sonra görüntüleri, 10 dakikalık telefon testi ve yükleme/imza açıklamaları: `QA/V21/REPORT.md`, `QA/V21/Telefon_10_Dakika.md`, `QA/V21/SIGNING.md`. Eski kayıt şeması 20 ve önceki dosyalar korunuyor. APK 0.21, kalıcı kimlik com.muhammed.canardi. Fiziksel telefon performansı veya referans sanat kalitesi doğrulanmış final değildir.

## V21.1 – telefon geri bildirim düzeltmesi (29 Aralık 2026)
Koşu/yürüyüş her üç sınıfta ayrı çizilmiş 8 fazlı döngü; yönler ileri/geri/yan. Köprüde tahtanın oyuncunun üstüne basılması ve Çanardı/Gölgeli Koru bağlantısında 52→36 kahraman ölçeği hataları düzeltildi. V21 kayıt formatı/savaş/ödül/rota kuralları aynı. Android package ve imza aynı, versionCode22/0.21.1. Ayrıntı: QA/V211/REPORT.md. Telefon görüntüsü/FPS henüz yeniden test edilmedi.
