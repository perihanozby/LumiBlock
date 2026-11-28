# Android yayın cihaz testi

25 Kasım 2026. Yetkili fiziksel telefon Android 11 (API 30), 1080×2400 ve 4.096 bayt sayfa boyutu bildirdi. Geliştirme paketi cihazda kalırken ayrı yayın paketi `adb install -r` ile kuruldu. Uygulama verileri silinmedi.

| Kontrol | Durum ve kanıt |
|---|---|
| Kurulum ve soğuk başlatma | PASS. Kurulum ve `am start -W` çıkış 0. Android etkinlik başlatma ölçümü 3.350 ms. Yakalanan oyun ana menüsünde Türkçe metin, günlük kartı ve düğmeler görünür. |
| Arka plan, ön plan ve sıcak dönüş | PASS. Android Ana Ekran etkinliği üzerinden arka plan ve geri açış komutları çıkış 0. Aynı uygulama süreci ve Godot OnPause/OnStop/OnResume logları. Android etkinlik dönüşü 143 ms. |
| Süreç günlükleri | PASS. Ölçüm penceresinde uygulama PID’sinde çökme, script ayrıştırma hatası veya ölümcül istisna bulunmadı. Yüzey kapanırken geçici `EGL_BAD_SURFACE` uyarısı kaydedildi. Uygulama aynı süreçte görünür menüye döndü. |
| Bellek | Ana menüde platform `dumpsys meminfo` toplam PSS 212.566 KiB ve RSS 311.384 KiB. Tek cihaz ve tek örnek. |
| Ekran kare sunumu | SurfaceFlinger LumiBlock SurfaceView için 126 geçerli sunum zaman damgası verdi. Medyan aralık 16,703 ms ve p95 17,189 ms. Bu kısa örnek, uzun oyun oturumu performansını ölçmez. |
| Geliştiricinin fiziksel kontrolü | Geliştirici cihazda oyunun güzel çalıştığını bildirdi. Ayrı ayrı doğrulanan hamle, menü ve ayar vakaları belirtilmedi. |
| ADB dokunma | BLOCKED. `adb shell input tap 540 1240` çıkış 1. Telefon `INJECT_EVENTS` iznini reddetti. |
| Klasik, Günlük, yerleştirme, çizgi temizleme ve ayarlar | Fiziksel etkileşim doğrulaması bekliyor. Bu akışların çekirdek ve masaüstü arayüz sınamaları geçti. |
| Aktif oyunu kaydetme, tamamen kapattıktan sonra devam ve Android geri | NOT TESTED — cihazda fiziksel giriş gerekli. |
| Gerçek ses, titreşim, uçak modu ve uzun oyun | NOT TESTED. |
| Android 16 sistem çubukları ve 16 KB çalışma testi | NOT TESTED — bağlı telefon API 30 ve 4 KB. Paket hizalaması masaüstünde doğrulandı. |

`am start -W` Android etkinlik ölçümüdür. Kullanılabilir ilk oyun karesi için ayrı ölçüm gerekir. Kanıtlar [soğuk açılış](../build/evidence/android-release/01-cold-home.png), [ön plana dönüş](../build/evidence/android-release/02-foreground.png), [komut çıktıları](../build/evidence/android-release/commands.txt), [soğuk günlük](../build/evidence/android-release/cold-logcat.txt) ve [ön plan günlüğü](../build/evidence/android-release/foreground-logcat.txt).
