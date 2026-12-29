# P0.7 Kalıcı Android kimliği

V19 kaynak ayarı com.muhammed.canardi.v18, version/code 19, version/name 0.19. V20 ayarı com.muhammed.canardi, code 20, 0.20. Uygulama etiketi Çanardı; gelecekte paket kimliği sabit kalır, code monoton artar.

Önceki V18 özel test APK'nın apksigner sertifika SHA256 parmak izi:
69378a49b8abffbd5589bc3ca2997ce52b96634c49b052e4a665c1afec9d4e59.
Mevcut yerel QA debug keystore'u aynı sertifikaya sahiptir. Bu yalnız özel test paketleri için kullanılabilir. Kaynakta anahtar veya kimlik bilgisi yoktur. Üretim/Play Store için ayrı, güvenli release imzalama anahtarı sahibi tarafından tek kez oluşturulmalı ve sonrasında korunmalı. Sonraki APK dışa aktarmalarında önce sertifika eşleşmesi doğrulanır. V20 APK bu aşamada oluşturulmadı; bu yüzden gerçek V20 imzası, kurulum ve yükseltme denenmedi.

Android uygulama kimliği değişince eski uygulama alanı yeni uygulama alanından ayrı kalır. Önceki uygulamayı KALDIRMA. Güvenilir aktarım yolu: eski uygulamaya aynı kimliğe ve aynı sertifikaya sahip bir güncelleme ile oyuncunun açıkça seçtiği bir dosyaya kayıt dışa aktarma düğmesi eklemek, yeni kalıcı uygulamada seçilen kayıt dosyasını doğrulanmış yedek olarak içe almak. Böyle bir telefon arası aktarım aracı bu A kapsamına dahil değildir; cihazda izinleri ve kullanıcı onayı ile test edilmesi gerekir. Aynı dosya dizinindeki V18/V19 kaydını okuyan masaüstü migrasyonu ayrı bir konudur.
