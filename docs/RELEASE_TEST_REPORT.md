# LumiBlock 1.0.0 otomatik yayın testleri

25 Kasım 2026.

| Komut | Çıkış | Sonuç |
|---|---|---|
| `powershell -NoProfile -ExecutionPolicy Bypass -File tools/run_tests.ps1` | 0 | Godot içe aktarma ve ayrıştırma başarılı. 26 süitte 62.930 kontrol, 0 hata, 0 engellenen süit. |
| `Godot --path . --rendering-driver opengl3 res://tests/ui_runner.tscn` | 0 | Son koşuda 22 süitte 2.602 kontrol ve 0 hata. 720×1600, 1080×1920, 1080×2400 ve 1440×3200 masaüstü pencere sınamaları dahil. |
| `Godot --path . --rendering-driver opengl3 res://tools/stress_play.tscn` | 0 | 50 oyun, 1.695 hamle ve 256.150 bayt ölçülen masaüstü bellek farkı. Stres koşusunun hata bayrağı kapalı. |
| `Godot --path . --rendering-driver opengl3 res://tools/review_capture.tscn -- --store` | 0 | Çalışan uygulamadan 6 mağaza ekranı. |
| `Godot --headless --path . --script res://tools/check_localization.gd` | 0 | Yerelleştirme hatası 0. |
| `Godot --headless --path . --quit-after 120` | 0 | Ana sahne başlatma sınaması. |
| `python -B tools/verify_release.py` | 0 | APK ve AAB’de mimari, manifest, varlık, imza ve 16 KB doğrulandı. |
| `adb devices`, `adb install -r`, `adb shell am start -W` | 0 | İlk ADB listesi boştu. Sonraki denemede cihaz bağlandı, APK kuruldu ve soğuk/sıcak açılış geçti. |
| `adb shell input tap 540 1240` | 1 | Fiziksel telefon otomatik dokunmayı sistem izni nedeniyle engelledi. |

Çekirdek süitinde yerleştirme, hatalı hamle, satır ve sütun, eşzamanlı temizleme, skor ve kombo, oyun sonu, parça üretimi, günlük tohum, kayıt sürümleri/kurtarma ve 16 yerelleştirme bulunur. Arayüz süiti sahne geçişleri, tercihler, RTL, odak, çoklu dokunma ve bırakma/iptali içerir. Çekirdek ve son arayüz koşusunda toplam 65.532 kontrol geçti. Arayüzün önceki koşusu bu toplama eklenmedi.

Kanıt günlükleri `build/evidence/parser.*`, `run-all.*`, `release-ui-final.*`, `release-stress.*` ve `release-store-capture-9x16.*`. Godot, Windows sertifika deposuna erişim tanısı yazdı. Parser ve test sonuçları sıfır çıkış koduyla tamamlandı. Mağaza harici görsel altın-master karşılaştırması bu oturumda çalıştırılmadı.

Telefon başlangıç süresi, performans, ses, titreşim, başparmak ergonomisi, yerel dil editörlüğü ve uçak modu testi açık. [Android cihaz raporu](ANDROID_RELEASE_TEST_REPORT.md)

## Gizlilik bağlantısı yeniden sınaması

25 Kasım 2026. Odaklı ayarlar koşusu 30 kontrol, tam arayüz koşusu 2603 kontrol ve 0 hata. HTTPS 200 yanıtı, yayımlanan HTML, paketlere gömülü URL, aynı yükleme sertifikası ve API 36 / 16 KB denetimleri doğrulandı. Kanıtlar `build/evidence/privacy-link-ui.*`, `privacy-ui-all.*`, `privacy-pages-live.txt` ve `release-verified.json`.
