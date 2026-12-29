# Çanardı V22 A — karakter, savaş, HUD ve hikâye reformu
29 Aralık 2026 · Godot 4.8 GL Compatibility · Android yatay · 2×2 piksel
## Sonuç
Kullanıcının V21.2 skill kalite denetimindeki somut A sorunları düzeltildi. Bu aday kaynak sürümüdür; fiziksel telefon ve Xaliora sanat kabulü değildir. Önceki V21.2 paketleri korunur. Yeni APK oluşturulmadı. 3 sınıf, 7 şehir ve zindanlar, kervan, save schema/ödüller aynı. Üretim scriptleri yalnız World.gd, WorldCombat.gd ve WorldHUD.gd değişti; tüm 1212 önceki art PNG SHA aynı; 18 özgün ek poz. Frontier/Land/SaveStore sabit. V22A export numarası hazırlık olarak 24 / 0.22.0.
- Tüm dünyada 52px kahraman, yetişkinler 48–52, çocuklar 34, canavar ve boss hiyerarşisi, 7 şehir/zindan ve köprüler; 108/108 ölçek testi her ekran oranı, dokunmatik 585'er adım; fiziksel geometri değiştirilmedi. Önceki 36px uzak dünya görsel sözleşmesi kullanıcı A onayıyla superseded; eski QA ve V21.2 korunur.
- Üç sınıfa 18 özgün N/S saldırı hazırlık/temas/toparlanma pozları; 144 koşu/yürüyüş PNG SHA aynı. E/N/S gerçek hasar 33/29/40, yetenek 80/189/66, yön doğru. Ayaz el/staff flare küçültülüp gerçek poz soketiyle hizalandı; cross-school 6 cast ve toparlanma 6 koşul/18 baked raster farklı. 148 gerçek motor kareleri grid0.
- Düşman gerçek isabetinde görsel yönlü geri tepme + flash, block ayrımı, 0,56s görsel ölüm/fade ve bounded parçacık; can, hasar, 45/60 ms hitstop, gerçek ölüm zamanı ve XP/coin değişmedi. Görsel hit sayıları ayrıştı, düşman level badge HP dışına taşındı; 78/78 her oran, rare 14/14 her oran, 3 sınıf + rare/keeper/reduce FX/pause/transition.
- HUD: tek bildirime öncelik alanı, Mina hedefi/isimler ve gold işaret korunur, solak hareket/konuşma metni dinamik, gear item level 'Eşya sv.' olarak açık; kuşanma/nadirlik/satıcı davranışı aynı. Baseline+candidate 100 test, merged independent 50/50.
- İlk kurtarma aynen; round>1 sonraki sefer köprü nöbeti, çocuklar güvende. Eski q/round/achievements, 4 hunt/boss/Boran ödül miktarı ve +80 tekilliği korunuyor. Merged bağımsız 148/148 story/save: ilk q5/162g/220XP, tekrar +162g/+220XP, cold reload; V18/19 legacy SHA değişmedi. 47 actual grid checks zero. 
- Merged independent 35/35 14 yol ve 2249/2249 örnek; 20:9 south exit 28 ticks and bridge 172 ticks all valid 52px. Feedback 13/13 exact touch, 3 numeric cards distinct, 45ms preserved. 
## Sınırlar
Üst üste duran düşman beden/HP barları sıkışık kalabilir; bazı NPC isimleri Lale/Ada geçerken çakışıyor; köy ve remote ev kapıları 52 scale sonrası ayrı oran/yerleşim reformu ister. Kök boss ölümünde üst HUD/ödül bildirimi kalabalık; hileli çözüm veya reward geciktirmesi yapılmadı. Diğer 6 bölge environment artwork değiştirilmedi. C exemplar şehir/han, NPC, biyom, D içerik derinliği ayrı aşamalar.
## ENV13 sırası
1. Procedural modelling: PASS scoped actor footprint & route (existing geometry preserved).
2. Hydraulic erosion N/A gerçek 3D; köprü normal input PASS.
3. Foliage unchanged; device GPU deferred.
4. PBR N/A 2D authored color.
5. Surface imperfections/contrast PASS scoped character sprites/contact.
6. Golden hour DEFERRED all-day lighting/device.
7. GI N/A gerçek 3D; 2D source cues preserved.
8. AO PASS scoped shadow pivot/body; generic architecture door-scale still open.
9. SSS N/A 2D.
10. Fresnel DEFERRED water physical phone motion.
11. Volumetric DEFERRED; heavy blur not forced.
12. Wind unchanged original gait/cloth and environment; no new cost claimed.
13. Aerial perspective DEFERRED broader environment; no native visual quality claim.
See QA/V22A_Scale, QA/V22A_Directional, QA/V22A_Feedback, QA/V22A_HUD, QA/V22A_Story and merged QA. All comparison images real Godot software frames, not phone FPS.
- Final merged root: 11/11 ana + 21/21 focused (32/32 processes exit0 SCRIPT ERROR/ERROR=0), actual independent GO. Raw per-test logs in proof; key summary in QA.
