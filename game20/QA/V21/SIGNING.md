# Android kimliği ve imza
- com.muhammed.canardi, versionCode 21, versionName 0.21; arm64-v8a.
- Önceki V18 özel test APK sertifikası SHA-256: 69378a49b8abffbd5589bc3ca2997ce52b96634c49b052e4a665c1afec9d4e59. V21 bu test anahtarıyla eşleşmeden teslim edilmez.
- Anahtar ve parola proje ZIP'ine, GitHub'a veya sohbet metnine konmaz. Bu eski QA/debug sertifikasıdır; Play Store üretim anahtarı olarak kullanılmamalıdır.
- Aynı uygulamanın güncellemesi için aynı package ID, aynı imza ve artan versionCode gerekir. Anahtarı sahibinin güvenli, şifreli çevrimdışı klasöründe, ikinci şifreli yedekle saklaması; parola/alias bilgisini ayrı parola yöneticisinde tutması önerilir. İmza dosyası ZIP'le paylaşılmaz. Özel testlerden yayın aşamasına geçmeden önce ayrı bir yayın kimliği/anahtarı ve gerekiyorsa kayıt aktarımı planlanır; mevcut kurulu test uygulamasını kaldırma. Anahtar aktarımı ayrıca güvenli, sahibi tarafından kontrol edilen kanal üzerinden yapılmalıdır.
