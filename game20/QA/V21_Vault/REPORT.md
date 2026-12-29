# Çanardı V21 — Kök Labirenti pilotu / bağımsız iş paketi

**Temel:** V20-C tam kaynak ZIP, SHA-256 bb62266f684b2d6281ad4ab115807e0225d2cf2f873ae6bfd9251c3c61364e2b. Çalışma ayrı kopyada. Pilot yalnız zindan ID 1, 3 odanın mevcut koordinatları ve son odadaki Diken Nöbetçisi.

## Gerçek değişiklik
- Beyaz kaplan görseli yerine özgün, koyu konturlu kök/bark muhafızı: dört yön × beş kare (bekle, iki yürüyüş, iki uyarı), 56×41 gerçek yerel piksel, sahnede **112×82**; mevcut id20, tür, HP, ölçek, ayak merkezi korundu. Yüz/odun maskesi, kök ayaklar, dallı yele ve kehribar öz. Hazırlık pozları fiziksel yaklaşım yönüne göre çevrilir. Hareket hızı ve dünya kapsayıcısı değişmedi.
- İki farklı gerçek saldırı: **Kök Patlaması** (gösterilen merkez kilitli, yarıçap 68 veya öfkede 83, 0,84 sn hazırlık; uyarı halkası ve atak gerçekleşince kök çıkışı), **Diken Yelpazesi** (0,84 sn hazırlık, yere çizilen yönlü yelpaze; normal 5, öfkeli 8 mermi, toplam açılım 1,52 radyan). Atış sayısı uyarı başlarken kilitlenir. Merminin konumu/hızı mevcuttaki gerçek shot sistemi, engel/süpürme kontrolü değişmeden çalışır. Normal durumdaki 5 mermi gerçek testte görüldü; öfkeli 8 kapsamı bu odaklı testte özel olarak tetiklenmedi. Mevcut hasar formülü ve bekleme, XP, altın, ödül ve kayıt akışına müdahale yok. Yeni fiziksel saldırı şekli yalnız hedef muhafızda.
- Üç mevcut oda zemininin tonları: taş/malzeme dokusunda yerel perde gölge, sütun temas gölgesi, ocak sıcaklığı; mühür salonu aşınmış taş fügleri ve az sayıda kök izi. Yeni yürünemez alan yok; 3 oda geometrisi byte düzeyinde eski Frontier.gd.
- Varlık farkı: 1015 → 1055 PNG, yalnız 3 mevcut vaultHall1_0/1/2 değişti, 40 yeni özgün (20 muhafız, 16 diken yönü, 2 uyarı, 2 kök patlaması) eklendi; hiçbir PNG silinmedi. Ölçü/alpha/pivot ve dosya SHA doğrulaması 43/43. Türetim betiği make_root_keeper.py, eski üç salonun özgün baytları baseline_art/ içinde; yeniden üretilebilir. Kaynak görsel: özgün el-piksel poligon, renk kümeleri. Başka oyun asseti kopyalanmadı.
- Sourcing: önce https://www.freegameassets.com/ (2D sprite dizini ve piksel 3D/texture katalogları; mevcut 2D yön/ölçek diliyle uyumlu özgün kök muhafızı bulunmadı); sonra https://itch.io/game-assets/free/tag-cc0/tag-monsters ve https://itch.io/game-assets/free/tag-dungeon/tag-pixel-art/tag-top-down (16–32 px yaratık setleri / voxel Elder Treant gibi farklı ölçek/projeksiyon). Hiçbir dış dosya indirilmedi veya oyuna alınmadı. Kaynak dosya listesi ve SHA: root_keeper_provenance.json.

## Kanıt (Godot 4.8 headless, yazılımsal oyun çizimi)
- Aynı konum/kamera/zaman: 3 oda ×2 ekran oranı V20-C ve V21; 16:9 1152×648, 20:9 1440×648. Grid fault 0 her kare. Vault_V21_Once_Sonra_16x9.png ve _wide.png (repo dışı kanıt; ana entegrasyon aynı fixture'ları tekrar alır).
- keeper_focus.gd iki oranda **34/34**: e.hp/species/h, ilk işaretli root halkası, gerçek hasar (295→236), release çizimi, kilitli alan, ikinci saldırıda 5 gerçek mermi ve 5 ayrı gerçek açı, uyarının hedefi takip etmemesi ve 4 yön anahtarı. 6 gerçek kare / oran, 0 grid hatası, fan hareketi gerçek oyun tickleri. Vault_V21_Saldirilar.png ve attack_refined/{16x9,wide}.
- V18/vault_traverse.gd tüm **21 oda / 7 tekil ganimet** normal oyun simülasyonu başarı. 29 davranış satırı V20-C entegre normal simülasyonla byte-byte aynı (ID1 boss 4,6333 sim.sn, minHP219, 1252 tick, 31 vuruş; insan süresi değildir). Diğer 6 zindanın boss odaları eşlenmiş 16:9+20:9 RGBA **12/12 birebir aynı**; 24 gerçek karede 0 grid hatası.
- V20C_Vault/vault_c_collision.gd **875/875** mevcut geçit/sütun/alan/mermi örnekleri; id1 oda geometrisi değişmedi.
- Source: yalnız World.gd root_keeper, root_warning, root_sprite, root_fan_angle yardımcıları; fight() hedef saldırı seçimi/gerçek mermi, display() hedef sprite, uyarı ve mermi çizimi; 3 salon +40 yeni art. SaveStore.gd, Frontier.gd, project.godot ve diğer varlıklar değişmedi. Bileşik V21 testleri entegrasyon sorumluluğunda.
- **Açık:** fiziksel Honor 200 Pro test/FPS/ısı/gerçek GPU ve insan oynanışı yok. Xaliora grafik eşdeğerliği iddia edilmez. Oda geometrisi ve zindan arayüzü korunmuş, tam 3D mimari veya yeni NPC hikâyesi yapılmadı. Yeni muhafızın ölümü mevcut ölüm efektini kullanır, özel ölüm/walk videosu ölçülmedi. Öfkeli 8 mermi kod yolu ayrıca odaklı testte tetiklenmedi.

## ENV13 sırayla — sınırlı pilot
| # | Kontrol | Durum | Kanıt / risk |
|---|---|---|---|
|1|Procedural modelling|PASS sınırlı|Yerel 2D sprite / kaydırılmış yerel pikseller, 3 farklı mevcut oda + 875 geometri örneği. 3D modelleme yok.|
|2|Hydraulic erosion|N/A|Zindan 2D karo; su erozyonu tasarımı değil.|
|3|Instanced foliage|N/A|Açık alan bitki örtüsü yok; mevcut root kanal motifi statik.|
|4|PBR materials|N/A|2D bark/taş pigment ve bevel; fizik tabanlı material değil.|
|5|Surface imperfections|PASS sınırlı|Mevcut taş ve altın inlay üzerinde yerel aşınma, koyu mortar, altı eşlenmiş motor kare.|
|6|Golden Hour Lighting|N/A|Kapalı yeraltı, meşaleli.|
|7|Global Illumination|N/A|Baked 2D çoklu meşale havuzu; 3D GI yok.|
|8|Ambient Occlusion|PASS sınırlı|Sütun altı yerel temas gölgesi; oyun kareleri, gerçek SSAO değil.|
|9|Subsurface Scattering|N/A|2D ahşap ve taş; fizik doğrulaması yok, gerekli değil.|
|10|Fresnel Reflections|DEFERRED|Eski zindan su kanalları korunmuş; yansıma özel hareket testi yok.|
|11|Volumetric Light|N/A|Baked 2D sıcak havuz; hacimli ışık iddiası yok.|
|12|Wind Animation|N/A|Yeraltı ortamı, ışıklı meşale mevcut; muhafız uyarı/bayon hareketi gerçek oyun karelerinde. Özel rüzgâr değişikliği yok.|
|13|Aerial Perspective|DEFERRED|2D oda zemin/duvar derinliği görsel eşlenmiş; hava perspektifi özel GPU ve cihaz ölçülmedi.|
