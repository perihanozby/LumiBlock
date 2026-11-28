# LumiBlock 1.0.0 yayın kabul matrisi

| Gereksinim | Durum | Kanıt ve test sonucu | Kalan işlem |
|---|---|---|---|
| Paket, sürüm, API ve mimari | PASS | İlk yükleme geliştirici tarafından doğrulandı. Android yayın ayarları com.asteriagod.lumiblock, 1.0.0/1, API 24–36, ARM64. | Nihai dosya raporundaki manifestle karşılaştırın. |
| Temel oyun, Daily ve kayıt | PASS | 62.930 çekirdek kontrolü geçti. | Fiziksel cihazda yeniden doğrulayın. |
| Ekranlar, dokunma ve yerelleştirme | PASS | 2.602 pencere/arayüz kontrolü geçti. On altı yerel kaynak ve glif kontrolleri var. | Gerçek dokunma ve ana dil editör incelemesi. |
| Masaüstü stres | PASS | 50 oyun ve 1.695 hamle. | Telefon kare süreleri, bellek ve pil ölçümü. |
| Yükleme anahtarının kaydı | PASS | PKCS#12 anahtar kullanıcı parolasıyla proje dışında oluşturuldu. | Şifreli yedek ve kurtarma kaydı. |
| İmzalı AAB ve APK | PASS | Godot AAB ve ondan türetilen APK aynı yükleme anahtarı ile imzalandı. | Fiziksel Android testi. |
| Manifest, imza ve 16 KB | PASS | bundletool, JAR imzası, apksigner, ELF LOAD ve zipalign doğrulandı. | 16 KB cihaz testi. |
| Telefonda kurulum, açılış ve yaşam döngüsü | PASS | Android 11 üzerinde imzalı APK, Türkçe menü, soğuk açış ve aynı süreçte ön plana dönüş. | Android 16 ve diğer cihazların kapsamı açık. |
| Cihaz dokunması, ses, titreşim, çizgi temizleme ve kayıt | BLOCKED | Geliştirici oyunun düzgün çalıştığını bildirdi. ADB dokunma sistem izniyle engellendi. | [Fiziksel cihaz doğrulaması](ANDROID_RELEASE_TEST_REPORT.md). |
| Android 16 ve 16 KB çalışma zamanı | NOT TESTED | Telefon Android 11 ve 4 KB. AAB ve APK hizalama denetimleri geçti. | Android 16 ve 16 KB ortamında açılış ve ekran kenarlarını sınayın. |
| Telefon mağaza görselleri ve EN/TR metinleri | PASS | RGB 9:16 gerçek masaüstü yakalamaları, ikon, tanıtım grafiği ve sınırları denetlenen metinler. | Geliştirici Konsol’a ekler. |
| Gizlilik politikası ve veri beyanı | USER ACTION REQUIRED | Yerel veri envanteri, yayımlanan EN/TR politikası ve her iki imzalı pakette HTTPS adresi doğrulandı. | Play Console beyanı ve politika URL’si. |
| İçerik, hedef kitle ve hesap test koşulu | USER ACTION REQUIRED | Konsol rehberi ve resmi Google kaynakları. | Hedef kitle, IARC, tüccar durumu ve hesap erişimi. |
| Üretim incelemesi ve hareketsizlik uyarısı | USER ACTION REQUIRED | Hesaba erişim ve yayın işlemi yapılmadı. | Konsol bildirimini ayrıca kontrol edin ve uygun sürümü incelemeye gönderin. |
