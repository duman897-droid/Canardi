# Çanardı — V27-Pilot R3

Özgün 2D piksel RPG · Godot 4.8 · GL Compatibility · Android yatay.

## Tam kaynağı açma

GitHub CLI bağlantısı engellendiği için **eksiksiz, orijinal 105.062.911 baytlık V27 kaynak ZIP'i** özel depoda 151 sıralı parça (archive/part-000.bin … part-150.bin) olarak saklanır. game20/ altında okunabilir kod ve tasarım/QA belgelerinin doğrudan kopyaları da bulunur; tam Godot projesi için arşivi geri yükleyin.

1. Bu özel depoyu klonlayın veya **Code → Download ZIP** ile tamamını indirin ve açın.
2. Repo dizininde Windows PowerShell'de ./Restore-Canardi.ps1 veya Python 3 ile python restore_canardi.py çalıştırın.
3. SHA-256 doğrulanır ve tüm 4.458 kaynak dosya yeni restored/game20/ klasörüne açılır. Godot 4.8 ile restored/game20/project.godot dosyasını açın.

Geri yükleme mevcut proje/oyuncu kayıtlarını üzerine yazmaz. Oluşturulan tam ZIP'in SHA-256 değeri:

8c720ffaf9d259e745822dc6b20c3319930cc6a0bd9c12785d7a5ec7cf6b9548

Rapor: [V27 Pilot Raporu](game20/QA/V27_Pilot/REPORT.md). 24/24 regresyon, 38/38 V26 geri dönüş ve 78/78 uzak alan karşılaştırması başarılı. Fiziksel Honor 200 Pro cihaz testi açık. APK ve gerçek oyuncu kayıtları yok. V26 A/B bayrağı: --art-v27-off.
