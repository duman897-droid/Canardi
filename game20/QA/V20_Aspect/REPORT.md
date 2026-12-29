# Çanardı V20 — P0.6 en-boy oranı, güvenli alan, dokunma

## Bulguyu doğrulama
V19 `project.godot` canvas_items kullanıyor ve `window/stretch/aspect` ayarı yok; Godot 4.8 Window CONTENT_SCALE_ASPECT_KEEP (1). Painter 1152×648 sabit yazılım kare/cull/2×2 kontrolü kullanıyor; Frontier zemin iki yatay karo ile sınırlı; HUD ve girdi 1152×648 koordinatına doğrudan bağlı.

Godot 4.8 headless **embedded Window** API denemesi (`window_aspect.log`): fiziksel Window 1440×648 iken KEEP (V19) mantıksal görünür rect 1152×648, EXPAND (V20) 1440×648. Bu bir cihaz ekranı değil; gerçek Godot pencere/viewport ölçekleme sözleşmesidir.

## Değişiklikler
- project.godot: canvas_items korunuyor, stretch/aspect=expand.
- Painter.gd: gerçek görünür viewport boyutundan dinamik render rect, 2×2 art örnekleme, kamera/snap, cull, software buffer; ayrı dünya ve arayüz koordinatları. Native Android/iOS safe area fiziksel Window pikselinden mantıksal viewport'a dönüştürülür; merkez modallar güvenli alana sığacak şekilde uniform ölçeklenir. Ekran dışı gerçek genişleme için veil ve full_bar. Headless kök null-display kare dummy Window eski QA'da özel olarak 16:9; bağımsız testte exact SubViewport/embedded Window boyutu okunur.
- Frontier.gd: geniş görünen alanın son karosuna kadar döngü, yeryüzü görsel culling genişliğe bağlı.
- Land.gd: yağış/parçacık görünür genişliği ve gerçek HUD'lar üzerinden isim etiketi kaçınması.
- World.gd: status/joystick/koş sola, radar/kitap ve saldırı grubu sağa, görev/uyarı ve tüm menüler ortaya. Gerçek viewport dokunması doğru ters koordinat dönüşümü, aim/joystick drag ve world target dönüşümü; modal boş kanat ve notch dışındaki dokunma yok sayılır. Dünya harita dışına taşmayan kamera; 20:9 dungeonda özgün oda ölçeğinde korunarak dış duvar dışı karanlık arka plan boyanır (OS bant değildir). Açılış ve sınıf seçiminin arka planı tam genişliği kaplar. Eski HUD yazıları, ikonlar, skill koordinatları ve art değişmedi.
- Test betikleri: `aspect_probe.gd`, `safe_fixture.gd` yalnız QA. Asimetrik simüle güvenli alan Rect2(66,12,1332,613) (geniş hedef) ile gerçek yazılım HUD çizimi ve tıklama.

## Gerçek motor kanıtı
`FILM=ABS_DIR WIDE=no|yes godot --headless --path GAME --script ABS_GAME/QA/V20_Aspect/aspect_probe.gd -- --grid-check`
- 16:9: exact SubViewport 1152×648, 52/52 doğrulama başarılı, 19 world GRID_TEST karelerinde 0 / 186624 bozuk grup.
- 20:9: exact SubViewport 1440×648, 53/53 doğrulama başarılı, 19 world GRID_TEST karelerinde 0 / 233280 bozuk grup.
- Aynı V19 baseline gerçek embedded 20:9 Window: `before20.log` KEEP, logical1152×648, software frame 1152×648. V20 gerçek embedded 20:9 Window: `embedded20.log` 54/54 doğrulama, 20 world GRID_TEST karelerinde 0/233280 fault. Aynı fiziksel Window boyutu1440×648; software frame1440×648. x600 kamera konumunda üç yatay karoya yayılan alan tamamen opak. Önce ve 16:9 sonra RGBA piksel eşit.
- 16:9 aynı test fixture, t=4, kamera, karakter ve state: V19 gerçek software `world_full.png` ile V20 `final16/world.png` 746496/746496 piksel eşit; fark 0. 20:9 merkezde aynı kahraman/world metre ölçeği, hero put h=36 ve kamera zoom değişmedi. 100×76 yakın çevre karşılaştırmasında yalnız 32 çevresel piksel farklı (geniş ekrandaki parçacık örnekleme).
- Gerçek InputEventScreenTouch / ScreenDrag kullanılarak heybe aç/öğe seç/kapat, ustalık aç/kapat, sınıf portresi aç/kapat, görev günlüğü/yemin/keşif defteri, harita aç/kapat/işaret seç, NPC dokunma/diyalog kapat, joystick basılı/sürükle/bırak, saldırı basılı/bırak, koş, ultimate aim drag/cancel, world target tıklaması, üç sınıf kartı ve başlangıcı, intro sonraki/atla, wide modal kanatta false skip yok, asimetrik safe-area içi kontroller ve dışı dokunma reddi.
- Opaque render kontrolleri: köy, haritanın sol ve sağ kenarları, kar bölgesi, intro/sınıf seçimi, dungeon (görsel dünya boş alanı kasıtlı karanlık).
- İlk test denemesi headless null kök Window'un 1152×1152 görünür rect vermesi nedeniyle başarısız oldu; log tutuldu, gerçek exact SubViewport ve dummy Window fallback ile düzeltildi. Son iki çalışma SCRIPT ERROR olmadan başarısızlık 0.
- Gerçek phone / native GPU / 60 FPS ölçülmedi. Asimetrik güvenli alan gerçek OS cutout değil, simüle safe-area API sonucu. Android yerleşim ve dokunma cihaz üzerinde doğrulanmalı.

## ENV13 — kapsam P0.6
| Aşama | Durum | Kanıt |
|---|---|---|
| 1 Procedural modelling | PASS (kapsamlı aspect) | V19 16:9 dünya byte-piksel eşit; 20:9 multi-tile viewport, harita uçları opaque. Dünya modeli değişmedi. |
| 2 Hydraulic erosion | N/A | Su/toprak materyali değişmedi; ek alan gerçek geniş çizim. |
| 3 Instanced foliage | PASS (2D) | Eski varlıklar korunarak görünür alan x cull artıyor, 2×2 grid 0 fault. |
| 4 PBR | N/A | 2D mevcut pipeline. |
| 5 Surface imperfections | N/A | Texture ve sprite kaynakları değiştirilmedi. |
| 6 Golden hour | PASS (2D aspect) | Intro tam genişlikte existing dusk; 16:9 köy piksel eşit. |
| 7 GI | N/A | Gerçek GI eklenmedi; mevcut yerel 2D ışıklar değişmedi. |
| 8 AO | N/A | Mevcut temas gölgeleri devam; art değişmedi. |
| 9 SSS | N/A | Kapsam dışı. |
| 10 Fresnel | N/A | Su materyali değişmedi. |
| 11 Volumetric | N/A | Mevcut sis ve parçacık genişliğe duyarlı; gerçek volumetric yok. |
| 12 Wind | PASS (2D aspect) | Eski hareket ve art korunuyor; cull/genişlik değişiyor. |
| 13 Aerial perspective | N/A | Aynı ölçek/projeksiyon; viewport yatay açılıyor, sanat reformu değil. |

Native Android kalite, FPS, safe-area gerçek OS testi açık; yalnız bu P0 teknik scope doğrulanırken P1 grafik/kombat kalitesi kabul edilmedi.

## Önceki UI/intro testleri
`--origin-test --grid-check`, `--storytest --grid-check`, `--uitest --grid-check` her biri ayrılmış XDG dizininde, gerçek FILM diziniyle exit 0, SCRIPT ERROR ve ERROR kaydı yok. İlk denemede CANARDI_TEST ortam değişkenini storytest'e yanlış vermem intro fixture'ını atladı; ayrıca FILM boş olunca UITEST PNG yazma uyarısı çıktı. Yanlış test çağrıları durduruldu/negatif loglar saklandı, kaynak testi değiştirmeden doğru çağrı ile 3/3 tekrar geçti.
