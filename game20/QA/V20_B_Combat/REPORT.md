# Çanardı V20 B — savaş teması ve can yenileme denetimi

**Temel:** V20 A arşivi SHA256 1ba21b90b040d491bcad8433d0154d43dfde60f81c7f39a9b0db44649df69b7d. Yalnız izole kaynak kopyası, World.gd üretim değişikliği, 995 özgün art PNG birebir. V18–V20 kayıtları veya paket kimliği değiştirilmedi. Yeni müzik/asset yok, savaş sesi başka çalışma kolu.

## Bulgular
- A'da zaten 45 ms hitstop, normal düşmanda dokuz birim güvenli geri tepme ve animasyonlu hit/ring/burst/shaft mevcuttu. Boss/elit geri tepme bağışıklığı korunmaktadır. Yeni temas katmanı bunları baştan yazmaz.
- Eski `damage` fx("hit") sınıfı vuran beceriden değil mevcut kahraman rolünden alıyordu. Gerçek eski karma sınıf okçu özel becerisi + kılıç kahramanı fixture'ında A teması `hit0_`, B `hit1_` ve [1,0,false,false]. Normal dokunarak hedef seçimi ve ok salımı; sadece isabet sonrası efekt.
- A'nın büyük üst üste güneş ışığı yaratığın gövdesini örtüyordu. B daha küçük orijinal temas çekirdeği, özgün darbe yönü ve kılıç sıcak çift çizgi + yay eksen parıltısı + buz kristal kıymıkları + alınan hasarda kırmızı küçük iz. Ağır 3. kılıç kesişi ve öldürücü temas daha geniş kıvılcım; öldürücüde kısa altın 4 köşe. Yalın normal hitstop 45 ms; ağır veya öldürücü 60 ms. Aynı karede art arda hit'ler süreyi toplamaz, maksimum kullanılır. Orijinal savurma, pozlar, hasar, ödül, mermi geometrisi ve skill cooldown değişmedi.
- Kılıç yönü gerçek hedef doğrultusu; ok/buz mermisi kendi `b.v` yönü; alan darbesi alan merkezi→hedef. Delici ok, hitstop ve cooldown mantığı korunur. Kırmızı düşman telegraph/aim göstergesine müdahale yok.
- Reduced FX normal eski ayar; yeni temas kıymıkları kaldırılır, küçük temel temas ve hasar izi kalır; mermi/atılma izi kısalır. Hasar ve can davranışı aynı.

## Can çalma ölçümü
Aynı gerçek normal dokunmatik temel saldırı fonksiyonu, Lv5 max160 can, başlangıç40, özel olarak yüksek canlı (900) sabit test hedefleriyle izole değişken ölçümü; gerçek sahne/katı geometri; doğal rakip sıklığı, insan oynayışı veya tam savaş dengesi değil.
| Seçenek | A | B |
|---|---|---|
| Kan Bağı tek düşmana 3'lü kesiş | +3/+3/+3 = +9 | aynı |
| Kan Bağı + Pınar ile 3 hedef | +21/+21/+21 = +63 | aynı |
| Pınar normal ok | +4 | aynı |
| Pınar delici ok, 3 gerçek temas | +12 | aynı |
| Pınar yok, buz teması | 0 | aynı |
Üç düşmanın hayatta kalması için yüksek HP ve hareketsizlik kullanıldığı için +63/160 (%39,4) kontrollü üst sınırdır, doğal çatışma dengesi değildir. Etiketler per-hit, oyuncu bilinçli iki seçim yapar; Pınar'ın Kor karşılığındaki hasar fırsat bedeli var. Şu aşamada açık kural hatası kanıtlanmadığından denge katsayısı değiştirilmedi. Düzeyine uygun doğal kampta 30 karşılaşma / 3 sınıf, net HP/s, ölüm ve iksir kullanımıyla ileride bağımsız denge kararı önerilir.

## Motor kanıtı
- `weapon_probe.gd`: A 58/58 ve B 64/64 (ek azaltılmış efekt + ölçü), A 22 B 24 karede ortak 2x2 grid hatası 0/186624; + 20:9 B 64/64, 24 grid 0/233280; normal saldırı ve +8 altın/+25 XP son vuruş ödülü aynı.
- `phase_probe.gd`: A/B 21/21; A yanlış stil başlangıç, B doğru okul; boş saldırıda temas yok; hissedilir yaşam süresi 0.23 sn, hitstop boyunca donma, sonra çürüme ve temizlenme; her iki kolda 9 grid sıfır. Görüntüler gerçek motor yazılım çıktısı, hazırlanmış oyun durumu. Baseline ilk önce köy fixture'ı kontrol, sonra açık koru seçilmiş; iki nihai aday eşit koru konumu/cihaz dışı sim zamanı. 
- 11 orijinal suite exit 0, SCRIPT ERROR 0. Ayrı normal V18 21 oda/7 tek ödül gerçek simülasyon PASS: 7 muharebe dizisinin son boss min HP ve toplam strike sayıları A ile aynı, aynı 7 tek ödül. Ağır hitstop nedeniyle sim süresi küçük farklı: son boss süreleri 6.60→6.93, 4.63→4.63, 7.62→7.62, 10.27→10.30, 4.82→4.82, 9.15→9.15, 7.78→7.83 sn. 7 zindan toplam adım 10521→10551 (yaklaşık +0.5 sim saniye). FPS veya insan süresi iddiası değil.
- `contact_texture` özgün 40×40 RGBA native pixel + en fazla 80×80 çizim; dört evre, 8 heading, 4 flag kombinasyonu üst sınırı 512 küçük texture, gerçek cache daha küçük. Her isabete bir ekstra texture slotu, önceki yay izi 8→5; düşük efektte 3. Native GPU, cihaz bellek/power/FPS ölçülmedi. Hissiyat, fiziksel telefon ve daha zor dinamik insan deneyimi açık.

## ENV13 (dar kapsamlı sıra)
1 Procedural modelling N/A (2D, fiziksel geometri aynı; yeni özgün algoritmik küçük RGBA temas maskesi).
2 Hydraulic erosion N/A (arazi yok; 995 PNG aynı).
3 Instanced foliage N/A (ağaç/kümelenme aynı).
4 PBR N/A 2D renk; maskede 3 ton.
5 Surface imperfections N/A; art aynı.
6 Golden hour DEFERRED: mevcut ışık altında gerçek yazılım kareleri; yeni ışık değişmedi.
7 Global illumination N/A (yok).
8 Ambient occlusion N/A: mevcut piksel gölge aynı; blanket hit glow kaldırıldı, yeni lokal temas efekti. 
9 Subsurface scattering N/A 2D.
10 Fresnel N/A su shader yok.
11 Volumetric light N/A yeni blur/bloom yok.
12 Wind N/A rüzgar aynı; darbe zaman fazları gerçek yazılımda kanıtlı.
13 Aerial perspective N/A perspektif/kamera aynı; 2x2 grid sıfır hatalı; native GPU/cihaz performansı DEFERRED.

İmzalama veya APK yapılmadı, gerçek kullanıcı kaydı açılmadı. 
