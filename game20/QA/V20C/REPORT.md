# ÇANARDI V20 — C / sınırlı sanat ve kontrol pilotu

**Temel**: A ve B teslimlerindeki çalışır V20; B SHA-256 16d629b0dfefe91d0c664d0ed9145fdfb2ccfd850b38d8f445180b03398eba00. Godot 4.8, GL Compatibility Android yatay; fiziksel cihaz hedefi Honor 200 Pro, 60 FPS (ölçülmedi). Kaynak paketidir, APK değildir.

## Değişiklikler
- World.gd + Land.gd: sadece Çanardı köyü (285,465–1690,1300; biyom 0) ve Gölgeli Koru (2050,400–4950,1900; biyom 1) içindeki taş/zemin/ot/çalı/çatı ve ağaç paleti seçenekleri, hedefin görünürlüğü için ağaç örtüsü azaltma; geçiş/kapı geometrisi, kervan ve görevler aynı. 10 pilot karo, 2 çatı, 2 taç, 3 ot sprite'ı.
- World.gd + Painter.gd: pilot kahraman 36→52 dünya pikseli (saldırı kareleri 38→54), insan NPC ≥48, usta 52; küçük düşman silüeti ×1,23, zemin temas gölgesi, can barı/efekt hizası ve kontur. Mevcut animasyon ve vuruş değerleri aynen.
- Frontier.gd + World.gd: yalnız Kök Labirenti (vault ID 1). 3 farklı oda yerleşimi; taş, kök, sütun, giriş ve meşale; boss odasının inlay'i. Diğer 6 zindan ve 6 şehrin pilot dışındaki görüntüsü değişmedi.
- World.gd + GameAudio.gd: pilotta varsayılan kompakt ve %82 saydam kontroller, ayarlar alt menüsünde %80/90/100 boyut, %65/80/100 saydamlık, solak modu, kullanıcı ayarları saklanır. Otomatik mod diğer 6 bölgede eski görünümü korur; kullanıcı açıkça tercih yaparsa kişisel kontrol seçimi küresel çalışır. Heybe etiketi pilotta biraz ayrıldı.
- Varlıklar: 995→1015 PNG; 989 önceki PNG aynı, 6 ID1 zindan PNG'si değişti ve 20 eklendi, silinen yok. Yeni dış varlık alınmadı; özgün/önceki proje kaynaklarından türetilen varlıklar, provenance ve üretim betikleri QA/V20C_* altında. Harici kopyalama yapılmadı. Önceki varlıkların lisansları baştan sertifikalandırılmamıştır.
- Eski kayıt şeması ve A/B sürümleri korunur. C'de kayıt formatına, ekonomiye, savaş hasarına ve ana hikâyeye yeni değişiklik yok.

## Kanıt / testler
- Evidence: gerçek Godot 4.8 yazılımsal oyun çizimi; aynı yer, gün/gece, çözünürlük ve kamera; etiketler dışında montajda oyun içeriği yoktur. 16:9 1152×648, 20:9 1440×648. Grid testi çekimlerde 0 sapma.
- regression/SUMMARY.txt: V19'un 11 mevcut testi C birleşik kaynakta çıkış 0, SCRIPT ERROR yok. Focused/SUMMARY.txt: 15 bağımsız çalışma çıkış 0, SCRIPT ERROR yok. World 8/8; 18.096 rota örneği aynı; 50 sektör ve 7 uzak örnek aynı; 875/875 zindan geometri/savaş sınırı; 21 normal savaş odası ve 7 tek seferlik ödül. Kontroller her iki oranda 21/21, gerçek motor dokunma olayları ve ayar yeniden yükleme; A 20/20 çarpışma, geniş ekran; B 64/64 savaş ve 92/92 ses/ayar. 3 sınıf test sahnesi gerçek girdilerle hareket/saldırı; normal hız ve saldırı başlangıcı korunmuş.
- Bağımsız kaynak/çıktı denetimi (Independent/): pilot dışı 4/4 farklı gün/gece motor görüntüsü piksel düzeyinde birebir; 995→1015 asset envanteri ve scoped değişiklikler doğrulandı. A/B'deki kayıt taşıma raporları QA/V20 ve QA/V20B altında; C aşaması kayıt şemasında değişiklik yapmamıştır.
- Dünya/karakter/zindan alt raporları kendi QA klasörlerinde. 
- Eksik: referans kalitesine eşit olduğuna dair kanıt yok; taş yol geçişleri hâlâ yer yer geometrik, çatı/evlerin çoğu mevcut modeller, ormanda benzer ağaç silüetleri, zindan mimarisi yer yer düz. Tam özgün karakter çizimi veya yeni animasyon üretimi yok. Telefon FPS/ısı/bellek, fiziksel dokunmatik, gerçek GPU, müzik/ses hoparlör deneyimi, insan oynanışı ve hedef estetik kabul ölçülmedi. Yeni ikinci bölüm, 7 şehir NPC görevleri, tüm zindan muhafızları için ayrı sprite ve iki saldırı, detaylı eşya çeşitlendirme ve diğer 6 bölgenin sanat reformu açık kalır. Bu final/beta değildir. Pilot diğer 6 bölgeye yayılmadı.

## ENV13 — 13 aşama, yalnız bu pilot
| # | Kontrol | Durum | Kanıt / uygulama, risk ve sonraki iş |
|---|---|---|---|
|1|Procedural modelling|PASS sınırlı|Modüler 2D karolar ve üç ayrı zindan odası gerçek motor çizimi; 875 geometri kontrolü. Komple model yenileme değil.|
|2|Hydraulic erosion|N/A|Sabit 2D elle-kümelenmiş yer karoları; hidrolik 3D erozyon yok. Yol/verge birleşimleri geometrik, görsel iyileştirme açık.|
|3|Instanced foliage|PASS sınırlı|2D mevcut sektör yerleşimi, yeni ot/taç renkleri ve hedef sönümü gerçek görüntüler; 18.096 rota örneği aynı. GPU instance/perf ölçülmedi.|
|4|PBR materials|N/A|Piksel sprite 2D pipeline, gerçek PBR yok; taş, yosun, çatı renk kümeleri 2D malzeme karşılığı.|
|5|Surface imperfections|PASS sınırlı|Taş kenarları, yosun, yıpranmış zindan taşları görüntüde görünür. Daha doğal sınırlar açık.|
|6|Golden hour|DEFERRED|10:05 ve 22:00 karşılaştırıldı, gün batımı pozlandırması özel olarak ölçülmedi.|
|7|Global illumination|N/A|3D GI yok; 2D yerel meşale ve mevcut gün/gece ışığı karşılığı.|
|8|Ambient occlusion|PASS sınırlı|2D temas gölgesi ve sütun/oyuncu gövde ilişkisi motor görüntülerinde. Gerçek SSAO değildir.|
|9|Subsurface scattering|N/A|2D sprite; fizik tabanlı deri/yaprak ışık geçişi yok.|
|10|Fresnel reflections|DEFERRED|Bu aşamada su yansıması değişmedi; çeşme görüntüsü var, hareket/yansıma bağımsız doğrulaması yok.|
|11|Volumetric light|N/A|3D hacimsel ışık yok; meşale yerel renk/ışık efekti, hacimsel ışık iddiası yok.|
|12|Wind animation|DEFERRED|Mevcut ot/ağaç hareket mantığı korunmuştur; bu paket özel video/hareket analizi veya fiziksel cihaz testi içermez.|
|13|Aerial perspective|DEFERRED|16:9 ve 20:9 görünüm karşılaştırıldı ancak atmosferik mesafe/katman hareketi ve telefon performansı kabulü yok.|
