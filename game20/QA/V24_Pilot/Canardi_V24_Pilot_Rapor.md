# Çanardı V24-Pilot — özgün piksel sanat revizyonu

**Kapsam:** V23-Pilot üzerine geri alınabilir, dar sanat adımı. Çanardı (han, meydan, köprü) ve Gölgeli Koru; Kök Labirenti yeniden çizilmedi. Diğer şehir ve zindanların çevre sanatına, harita/çarpışma/kayıt/ödül/ritim sistemlerine dokunulmadı. APK üretilmedi. V23 tam kaynak geri dönüş olarak korunuyor.

## Yapılan ve elenenler

1. **Han R2: kabul.** 110×110 yerel piksel / 220×220 çizim boyutunda özgün kiremit kümeleri, çatı penceresi yan yüzü, baca, alınlık, giriş derinliği ve taşıyıcı çizgileri yeniden işlendi. 9007 görünür pikselin alfa maskesi birebir; 3229 RGB piksel değişti. 33→31 renk, yatay yerel piksel değişimi %67.26→%62.85. Orijinal V23 çatı ve zemin collider'ı korunuyor. Harita üzerindeki art scope ve boyut kısıtı dışında kullanmaz. Fade mevcut alpha maskesini korur. V23 renk ailesinde özgün geliştirme.
2. **Meşe R2b: RED.** Gerçek motor karelerinde yaprak kümeleri düzleşti, yeşil tacın hacmi ve kontrastı kayboldu. İlk ve ikinci adayların görüntüleri tutuldu, hiçbir üretim meşe PNG/maskesi veya Land.gd değişmedi. Önceki kaliteli hacmi korumak için bu iş yeniden çizim sırasına bırakıldı.
3. **Patika / Gökçay R2: kabul.** 8 yerel tile içinde 12.847 yerel RGB değişimi, kapsam dışı ve koruma bandı dışında 0 değişim. Ortak tonlardan su akıntı kümeleri, kıyı/taş, yosun motifleri; kaba R1 koyu çizgileri 411→99 piksele düşürüldü. Akıntı alanı maksimum değişen piksel doygunluğu 0.467836. Var olan şerit/road guide, atlas ve çarpışma dosyaları değişmedi. 101 kıyı örneğinde farklılık 2→2, 468 orman sınır çifti aynı. Değişiklik büyük yeni terrain değil, küçük malzeme temizliği.
4. **Kök Labirenti:** V23'teki üç oda ve sprite aynen korundu. Yeni muhafız tasarımı yok. Zindan rotası regresyon testinde.
5. **Bütünlük:** V24 anahtarı V23 üzerinde açık; `--art-v24-off` ile yalnız V24 kapanır, `--art-v23-off` ikisini kapatır. 19/19 16:9 OFF kareler önceki teslim V23 ile RGBA birebir. V24 ON ve OFF her iki oranda yedi harici şehir ve üç Kök Labirenti karesi birebir, ayrıca ayrı kapsam denetiminde 7 şehir × 3 ve 6 zindan × 3 oda, her iki oran toplam 78/78 kare V23 ile RGBA birebir. 
6. **Kaynak:** yalnız `Painter.gd`, `Frontier.gd` ve ihracat metadata'sı `export_presets.cfg` değişti. 4016 eski yolun tümü mevcut; 4013 birebir. 9 yeni PNG + Godot import tanımları, QA/rapor. Yeni APK oluşturulmadan sürüm metadata'sı 0.24.0-pilot/30; paket kimliği aynı. Eski sanat dosyalarının üstüne yazılmadı. 

## Gerçek motor ölçümü (1152×648, aynı kamera ve saat)
Tüm kareye (HUD, ışık, alfa kompozisyonu dahil) hesaplanan RGB istatistiğidir. Önceki asset crop/yalnız sanat grid ölçümüyle karıştırılmamalıdır. GRID_TEST motor kontrolünde tüm çekimlerde 0 hizalama hatası; bu tam karede UI ve karışımlar dahil bütün RGB 2×2 eşitliği %100 anlamına gelmez. Tam 20:9 verisi frame_metrics.json'da.

| Sahne | Değişen ekran pikseli | Benzersiz RGB | Yerel yatay değişim % | Tam kare 2×2 % | Ortalama luma | Doygunluk |
|---|---:|---:|---:|---:|---:|---:|
| Han | 12,828 | 26072 → 26072 | 50.783 → 50.578 | 86.816 → 86.816 | 109.102 → 108.934 | 0.4189 → 0.4185 |
| Köprü | 5,718 | 29979 → 30018 | 50.917 → 51.662 | 84.6 → 84.6 | 104.404 → 104.574 | 0.4203 → 0.4202 |
| Orman gündüz | 5,530 | 19330 → 19365 | 46.167 → 46.732 | 86.802 → 86.801 | 96.662 → 96.636 | 0.3948 → 0.3948 |
| Orman gece | 5,526 | 17195 → 17214 | 44.702 → 45.279 | 86.867 → 86.867 | 63.955 → 63.941 | 0.3708 → 0.3709 |
| Kök Labirenti | 0 | 12228 → 12228 | 22.655 → 22.655 | 89.518 → 89.518 | 66.373 → 66.373 | 0.2776 → 0.2776 |


## Regresyon
Dört A/B yakalama işlemi 27/27 (16:9/20:9, OFF/ON), iki ek kapsam işlemi 106/106. Bütün koşumlar izole XDG test dizininde. Gerçek kullanıcı kayıtları kullanılmadı; eski sürüm kayıtlarının yeni migrasyonu bu salt görsel adımda ayrıca fiziksel cihazda denenmedi.

### Çekirdek 11/11
| Test | Çıkış | SCRIPT ERROR | ERROR: | Süre sn |
|---|---:|---:|---:|---:|
| test | 0 | 0 | 0 | 7.7 |
| pathtest | 0 | 0 | 0 | 4.5 |
| progressiontest | 0 | 0 | 0 | 18.2 |
| storytest | 0 | 0 | 0 | 32.4 |
| roadtest | 0 | 0 | 0 | 29.8 |
| realmtest | 0 | 0 | 0 | 28.3 |
| travel | 0 | 0 | 0 | 20.5 |
| uitest | 0 | 0 | 0 | 23.6 |
| origin-test | 0 | 0 | 0 | 18.4 |
| survey | 0 | 0 | 0 | 59.9 |
| oath-test | 0 | 0 | 0 | 36.1 |

### Odak 13/13
| Test | Çıkış | SCRIPT ERROR | ERROR: | Süre sn |
|---|---:|---:|---:|---:|
| bridge16 | 0 | 0 | 0 | 14.0 |
| inn16 | 0 | 0 | 0 | 21.1 |
| root_warning16 | 0 | 0 | 0 | 21.9 |
| forest16 | 0 | 0 | 0 | 30.9 |
| vault_collision16 | 0 | 0 | 0 | 5.7 |
| bridge20 | 0 | 0 | 0 | 17.6 |
| inn20 | 0 | 0 | 0 | 19.5 |
| root_warning20 | 0 | 0 | 0 | 6.3 |
| vault_collision20 | 0 | 0 | 0 | 4.1 |
| vault_route | 0 | 0 | 0 | 6.7 |
| forest20 | 0 | 0 | 0 | 23.8 |
| collision | 0 | 0 | 0 | 8.8 |
| road16 | 0 | 0 | 0 | 22.3 |

Test süreleri bulut/yazılım koşum süreleri; FPS değildir. Test kaynaklarının beklentileri değiştirilmedi. Tam ham stdout QA/V24_Pilot içinde.

## ENV13 kontrolü
1. Sanat hedefi: Xaliora benzeri tutarlılık, özgün Çanardı; referans eşitliği değil.
2. Ortak ölçek: alpha, boyut/pivot korundu. 3. Perspektif: han yüzleri ve kiremit doğrultusu iyileşti; bütün çevre yeniden çizilmedi.
4. Zemin: geçiş, taş, su için dar maskeli özgün motif. 5. Renk: mevcut materyal rampası, değişen zemin S≤.468, han 31 renk.
6. Doku: konfeti azaltıldı; ot dokusunun tamamı ve tüm binalar hâlâ sanat mesaisi istiyor. 7. Bitki: aday RED, eski hareketli ağaç korundu.
8. Işık: V23 gece, gölge ve ışık sistemi korunuyor. 9. Atmosfer: su akıntı görünümü; mevcut su dalgası değişmedi.
10. VFX: aynı etki hattı, yeni VFX yok. 11. Okunurluk: han ve yol; 16:9/20:9 gerçek ekran görüntüsü.
12. Performans: Godot gerçek motor yazılım çizimi, yeni han offline PNG, 8 yeni terrain dosyası yalnız uygun anahtarda yüklenir. Fiziksel FPS/bellek/GPU termal ölçüm YOK.
13. Doğrulama: dört A/B ve uzak kapsam, 11 çekirdek + 13 odak; APK yok, Honor 200 Pro AÇIK / TEST EDİLMEDİ.

## Açıklar / sonraki sıradaki iş
- Meşe, çit, diğer çatı/cepheler, köprü tahtası ve hanın tamamının daha güçlü, ortak kamera/piksel kümeleriyle çizilmesi. Öncelik meşe hacmi ve yaprak kütlesi. Reddedilen meşe kullanılamaz.
- Gölgeli Koru zeminini daha anlamlı bitki kümeleri ve doğal yol sınırlarıyla yeniden çizmek; bugünkü detay farkı küçük.
- Kök Labirenti oda derinliği, özgün boss animasyonu ve ışık karşıtlığı bir sonraki ayrı pilot konusu. Diğer altı bölgeye yayılım onaysız yapılmayacak.
- Honor 200 Pro gerçek cihaz FPS/ısınma/dokunmatik/Mali–Adreno uyumluluğu ve insan oynayışı **AÇIK / TEST EDİLMEDİ**.
- Yerel özgün PNG üretim ve temizliğinde açık kaynak Pillow kullanıldı, Pixelorama veya LibreSprite masaüstü editörünün burada çalıştığı iddia edilmiyor. FreeGameAssets ilk kaynak kontrol edildi, bu dar yerel özgün art görevi için dış görsel ithal edilmedi. Kaynak üretim tarifleri ile ham ölçümler ekli. Başka oyundan sprite veya palet koparılmadı.

**Karar:** V24 dar ve geri alınabilir sanat adımı kabul; Xaliora eşdeğeri, beta ya da final değildir.
