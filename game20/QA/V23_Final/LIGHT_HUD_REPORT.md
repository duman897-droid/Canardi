# Çanardı V23-Pilot – bağımsız ADIM 3/4 render ve giriş denetimi
Dondurulmuş V23 kaynak: `canardi_v23_pilot/game20`; karşılaştırma V22-D `baseline/game20`. Üretim dosyalarına dokunulmadı. Godot 4.8 komut satırı headless, gerçek World.display() fonksiyonu ve oyunun mevcut offline Image framebuffer'ı, iki SubViewport boyutu 1152×648 ve 1440×648. Kayıpsız PNG; cihaz/natif mobil GLES görüntüsü değildir; FPS, cihaz ısısı, pil ve fiziksel dokunmatik **AÇIK / TEST EDİLMEDİ**. Her çalışma ayrı XDG_DATA_HOME/CONFIG_HOME/CACHE_HOME; kullanıcının gerçek kayıtları okunmadı, yazılmadı.

## Nihai yerel sonuç
| Boyut | V22-D | V23 OFF | V23 ON | OFF V22-D RGBA eşitliği |
|---|---:|---:|---:|---:|
| 1152×648 | 47/47 | 48/48 | 50/50 | 11/11 kare, 0 farklı piksel |
| 1440×648 | 51/51 | 52/52 | 54/54 | 12/12 kare, 0 farklı piksel |

Gerçek kontrol girdisi: tam can ve dinlenirken köy/orman/köprü/han dışı baş üstü can barı V23'te gizli; eksik can, normal dokunmatik saldırı sırasında tam can ve gerçek düşman AI vuruşundan sonra görünür. İlk yaralı kare kontrollü görsel fikstür, normal iksir girişi 31 eksik canı dolduruyor ve 1 iksir kullanıyor. Ormanda varolan tür id8 gerçek rüzgâr/uyarı/vuruş döngüsü 70 simülasyon adımında can 145→131; giriş/hasar/mekansal durum eşit. Han giriş/Android geri olayının gerçek mevcut işleyişi geçiyor; fiziksel Android testi sayılmaz.
- #B1CF57 renk: 16:9 sabit t4'te V22-D/OFF 8 piksel, V23 ON 0; 20:9'da t4 her iki sürümde zaten 0 (ilk komparatörün negatif kontrolü bu nedenle başarısız; kayıtları saklandı). 20:9 ek pozitif kontrol, formül j24 ve t=464/120≈3.8667, aynı kamera/poz: V22-D/OFF 8, ON 0; t4 karşılaştırması ayrıca korundu.
- Aktör gerçek render cache alfa örnekleri 1392 piksel, birebir aynı siluet maskesi. Ortalama Rec.709 sRGB ağırlıklı parlaklık [0–255] gece:
  - 16:9 V22-D gündüz 67.243; gece 43.136. V23 gündüz 71.939; gece 56.351. Oran 0.64149→0.78332 (+14.18 yüzde puanı).
  - 20:9 V22-D gündüz 65.979; gece 42.405. V23 gündüz 71.035; gece 55.892. Oran 0.64270→0.78682 (+14.41 yüzde puanı).
  - Gündüz aktör ortalama doygunluğu 0.51 civarından 0.30–0.32'ye düşüyor; gece 10–90 yüzdelik parlaklık aralığı genişliyor. Bu teknik ölçüm, kullanıcı estetik kabulü değildir.
- Han gerçek işlenmiş tabela, eski 16×18 kaynak 7 renk (32×36 ekranda 952 opak piksel) ve yeni 20×20 11 renk (40×40 ekranda 1076 opak piksel) her iki oranda kaynakla tam eşit. 16:9 ekran koordinatları [508,258,32,36]→[512,206,40,40], 20:9 [652,258,32,36]→[656,206,40,40]. Tabela artık varolan sol cephede fıçı üzerinde değil.
- Gerçek ağaç (811,1311), oyuncu (800,1216), örtücü variant `crown0cover1@...@v23` fiilen render cache'inde. Ham rüzgâr pozu ile yaprak maske RGBA karşılaştırması: üstte 29.404 pikselin alfası azaldı; alt %17'deki 4.456 dolu pikselden 0 değişti. Her iki oran aynı. Nihai örnekleyicide alfa eşiği nedeniyle bu sayı ham maske kanıtıdır, ekrandaki tüm alt-piksel alfa değerleri birebir eşit iddiası değildir.
- Görsel örnek: `runs/final_local_no/light_hud_actual_ab.png` gerçek kayıpsız motor karelerinin yakın kırpımları (orijinal PNG ayrı tutuldu, 2×–3× nearest).

## Kapsam
16:9 ve 20:9 uzak fikstürlerin her biri: 92/92 V22-D, 93/93 OFF, 106/106 ON. Yedi ayrı uzak şehir merkezi (gündüz, gece, yaralı) ve altı hedef dışı zindanın gerçek girişinden üçer oda (doğrudan oda görsel durum fikstürü), 39/39 OFF ve 39/39 ON görüntüsü her oranda RGBA pikselde V22-D ile tam eşit (toplam 78/78 OFF + 78/78 ON). Tüm dış kapsamdaki tam can barları eski gibi görünür. Her zindan `enter_room(i)` ve `vault==i` kontrolünden sonra yakalandı; tamamlanmış kasa girişinin reddedilmesi yanlışlıkla dış dünya karesi üretmedi. Oda ilerleme davranışı bu statik görsel fikstür değil, ana ajanın ayrı realmtest/oda rota testi konusudur. Bu örneklem tüm dünya karolarının matematiksel eşitliği iddiası değildir.

## Tekrar
`bash run_light_hud.sh <baseline/game20> <exact-candidate/game20> local no final`; `yes` 20:9; `scope` uzak örneklem. Python karşılaştırıcısı gerçek PNG piksel farkları, tam bar örneği, aktör maske ve luma ölçer. İlk 20:9 t4 negatif koşul ve durdurulmuş geçiş sürümü scope çalışması kanıt olarak saklandı; nihai sonuçların içinde sayılmadı. Limit: Xaliora eşleştirilmiş referans görüntüsü ve gerçek Honor 200 Pro cihaz testi yok.
