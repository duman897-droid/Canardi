# Çanardı V22 A — öykü tutarlılığı: Koru Nöbeti

**Temel:** exact V21.2 Godot ZIP SHA256 b97c22ac43fc03206445911229de05d6b4736c1cee9a0470f1805bd41f941ebd. Ayrı çalışma kopyası. Yeni bölüm, bölge, ekonomi veya kayıt şeması eklenmedi.

## Bulguyu tekrar üretme
V21.2'de Mina'nın q5 "Yeni sefer" kabulü s.round++ ile q1'e döner; ama s.rescued=true kalması doğrultusunda Efe ve Lale gerçekten köyde yürümeye devam eder. Aynı anda günlük hâlâ "Çanardı'nın Kayıp Çocukları"/"Efe ile Lale, sustuğu sanılan çanın sesini izledi." gösterir; normal Koru avı, Boran, Tunç Dil ve Mina/Çanı Çal diyalogları çocukları tekrar kayıp varsayar. Önceden V21.2 QA ekonomi testinde üretilmiş bitmiş q5 sentetik kayıt ayrı kopyaya taşındı; gerçek hareket/dokunma ile Mina'ya erişilip tekrar kabul edildi. V21.2 gerçek normal akış 17/17, q1 round2 rescued=true; iki çocuk aktörü gerçekten mevcut, eski günlük kayıp hikâyesi. Kaynak ve QA ekranları saklandı.

## Düzeltme
- İlk hikâye q0→5, prolog, çocukların kaybolması, ilk Boran eğitimi, ilk boss/Tunç Dil, kurtarma mesajı ve ödül aynen. İlk kurtarmadan sonra geleceğe dönük, açık "Yeni nöbet" önerisi. Sonraki mevcut round>1 alanı tekrar görev için anlam taşır; yeni flag/alan yok. Çocuklar geçmişte kurtarıldığı için geri kaybolmaz.
- Mina'nın yeni görevi Çanardı'nın köprü yolunu korumak; dört yeni tehditten sonra Boran'ın silahı hazırlaması, Koru Muhafızı ve sonrasında çanla güvenli geçiş duyurusu. Günlük, hedef metni, Mina/Boran/ganimet diyalogları, bitiş bildirimi ve Mina'nın çevre konuşması buna uyar. Orijinal prolog günlükte "İlk öyküyü izle" olarak açık bir tekrar/hatıra; güncel kayıp iddiası değil.
- İlk ve tekrar ödülleri değişmedi: dört görev düşmanı toplam 100 TP/32 altın; boss120 TP/50 altın ve eşya; Mina teslimi +80 altın bir kere. Yeni sefer mevcut +2 iksir, öz reset, hunt_done reset ve round artışı korunur. Eski mühürler, kamplar, teslimatlar, yeminler, eşya ve kurtarma başarımı bozulmaz. Bu bir yeni hikâye bölümü veya yeni mekanik değil; mevcut tekrar görevinin tutarlı gerekçelendirilmesi.
- WorldHUD ambient önceliği ayrıca HUD uzmanının bulduğu Mina isim/sağlık barı üstüne gelen Ada konuşması için: q0/q2/q4 gerçek hedef NPC yakınındaysa (140 world px) rastgele çevre konuşması bastırılır. Bu iki satırlık final ek hunk, aşağıdaki tam rota süreçleri çalışmaya başladıktan sonra eklenmiştir; çekirdek quest/reward testi önceki narrative hunk'tadır, merged HUD denetimi ek koşulu ayrıca görsel kontrol edebilir.
- Dosyalar World.gd yalnız repeat_hunt/story_steps/story_hint/goal/choose ve sabit metin; WorldHUD conversation/journal_draw/ambient_talk. HUD uzmanı ayrı sahip olduğu story_guide/başlık alanlarını koordine eder. SaveStore, combat, engine, QA guard, görsel asset değişmedi.

## Gerçek Godot 4.8 normal giriş testleri
İnsan oturumu/değerler değil, sınıf/dokunma, oyun hareket ve normal saldırı/special/dash döngüsü, doğal boss/loot/ödül girişleri. Doğrudan XP/hasar grant yok, q doğrudan set edilmedi. Her test disposable XDG data; yalnız eski QA'nın sentetik fixture'ları kopyalandı, gerçek kullanıcı kaydı yok.

| Durum | Sonuç |
|---|---|
| V21.2 eski repeat (normal temas + eski q5 fixture) | 17/17, q1 round2 rescued=true; eski kayıp günlük görseli |
| V22 A sıfırdan ilk tam görev rotası | 42/42, ilk round1 q5, coin162 XP220 pot3, sim2349 tick / 35 temas, ilk kurtarma +80 yalnız bir kez |
| V22 A eski gerçek V21.2 QA q5 kopyasından tam tekrar | 51/51, round2 q5, coin342 (+162) XP1015 (+220), pot5, sim2152 tick / 27 temas, yeni nöbet +80 yalnız bir kez |
| Tekrar bitiş sonrası ayrı süreç yeniden giriş | 5/5, q5 round2 coin342 XP1015 rescued ve iki çocuk görünür, ödül tekrarlanmaz |
| V18 eski kendi kaynak QA fixture'ı, normal yeni nöbet ve ayrı süreç (20:9) | 20/20+5/5, q1 round2 coin347 XP1375 rescued, eski SHA birebir |
| V19 eski kendi kaynak QA fixture'ı, normal yeni nöbet ve ayrı süreç (20:9) | 20/20+5/5, q1 round2 coin347 XP1375 rescued, eski SHA birebir |

Toplam aday 148/148 (7 ayrı süreç), her exit0, SCRIPT ERROR/ERROR0. Önce kayıp hikâyesini tekrar üreten V21.2 17/17 ayrıca. Tüm 33 gerçek yazılım motoru kare çağrısında 2×2 grid hatası sıfır (23 adet 16:9, 10 adet 20:9). V18/19 kaynak SHA karşılaştırmaları ve V21.2 kopyalanan eski kaynak dosya SHA doğrulandı. Testler gerçek Android taşınabilirlik/hardware FPS, insan oynayışı veya sanat kabulü değildir.

## Kanıt
Nobet_Once_Sonra.png aynı eski sentetik fixture, eşleşen konum/kamera ile V21.2 eski günlük/dünya ve V22 A yeni nöbet günlük/dünya kareleri; yalnız etiketle birleştirilmiştir. Nobet_Ilk_ve_Tekrar.png ilk kurtarma ve sonraki nöbetin gerçek Mina son diyalogları, sonra bitmiş günlükler. İlkinde çocuklar henüz kurtarılmak üzere, ikinci nöbette Efe/Lale zaten köyde görünür; aynı ödül. 20:9 ham kareler ve test logları muhafaza. Özgün oyun anlatımı korunmuştur, yeni artwork yok.
