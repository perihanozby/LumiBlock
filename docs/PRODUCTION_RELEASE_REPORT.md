# LumiBlock 1.0.0 üretim sürümü raporu

**Güncel reklamlı üretim dosyaları ve kontroller** [AdMob üretim doğrulaması](ADMOB_PRODUCTION_VERIFICATION_TR.md)

## Reklamsız önceki sürüm kaydı

25 Kasım 2026. İmzalı AAB ve APK üretildi. İki dosya aynı yükleme anahtarıyla imzalandı ve paket doğrulamasını geçti. Üretime geçiş için Play Console beyanları, hesap koşulları ve cihaz kapsamındaki açık vakalar kaldı.

## Teknik kimlik

| Alan | Değer |
|---|---|
| Paket | `com.asteriagod.lumiblock` |
| Sürüm | `1.0.0` / `1` |
| Godot | `4.7.2.stable.official.ed1daf0bf` ve eşleşen Android dışa aktarma şablonu |
| Java | Temurin `17.0.21+9` |
| SDK | Proje içinde Android 16 platformu rev. 2 (API 36, uzantı 17) ve Build Tools 36.1.0 |
| Paket doğrulama araçları | bundletool 1.18.3, AAPT ve zipalign / apksigner 36.0.0 |
| Gradle ve Android eklentisi | Gradle 8.11.1 ve Godot şablonundaki AGP 8.6.1 |
| SDK ve ABI | minSdk 24, compileSdk 36, targetSdk 36, arm64-v8a |
| Manifest | Dikey başlatıcı, debuggable kapalı, yedekleme kapalı, uygulamanın tek izni VIBRATE, başlatıcı ve sistem izniyle korunan profil alıcısı |
| Kayıt | Godot uygulama-içi kayıt sistemi korunuyor. Farklı Android paket kimliği kullanıldığından önceki debug kurulumunun verileri kendi uygulama alanında kalır. |
| Başlangıç noktası | Temiz çalışma ağacı, Git `1e6e89a` |

## Dağıtım eserleri

| Dosya | Bayt | SHA-256 |
|---|---:|---|
| [LumiBlock-v1.0.0-release.aab](../build/pre-admob-builds/LumiBlock-v1.0.0-release.aab) | 31233969 | `2656f16ed69565939c5ecf6236b92f31372e4bc1358dbc56d653882da1527dd0` |
| [LumiBlock-v1.0.0-release.apk](../build/pre-admob-builds/LumiBlock-v1.0.0-release.apk) | 81759657 | `ef5edff11815278118c2b6378e60f523f2f1a80123974d2f67306af10a9f7e47` |

Godot AAB çıkışı 0. bundletool yapı denetimi, paket manifesti ve `PAGE_ALIGNMENT_16K` doğrulandı. Aynı AAB’den evrensel APK oluşturuldu. `zipalign -c -P 16 4` çıkış 0 ve iki ARM64 kütüphanesinin ELF LOAD hizalaması 16 KB. İmzalı dosyalarda `python -B tools/verify_release.py` çıkış 0. Cihazda 16 KB çalışma testi bekliyor.

## Yapılan değişiklikler

- `export_presets.cfg`, `app/build_info.gd` ve `tools/verify_android.py` yayın ve geliştirme kimliklerini ayrı doğrular. İlk yayın onaylanan kimliği ve sürüm kodunu kullanır.
- `project.godot` ve `ui/screens/menu_screen.gd` doğrulanmış HTTPS politikası için mevcut Gizlilik ekranına bağlantı desteği ekler. Adres yayımlandı ve oturum açmadan HTTPS 200 ile doğrulandı. [Gizlilik politikası](https://perihanozby.github.io/lumiblock-privacy/)
- `tools/export_release.ps1`, `tools/create_upload_key.ps1`, `tools/sign_release.ps1`, `tools/verify_release.py` ve `.gitignore` yerel dışa aktarma, özel anahtar ve eser doğrulama akışını destekler.
- `tests/ui/test_layout.gd` dört talep edilen pencere ölçüsünü kapsar. `tools/review_capture.gd` gerçek oyun etkileşimlerinden 9:16 telefon ekranları üretir.
- İlk doğrudan APK şablonunda iki sağlayıcı aynı adresi kullandı. Gradle AAB ve ondan türetilen APK, `fileprovider` ve `androidx-startup` için ayrı adresler taşır.
- SDK bileşenleri çalışma alanına yüklendi. Çakışan eski Android kullanıcı dizini değişkeni kaldırıldı. Windows Gradle transform önbellek hatası için dosya izleme ve daemon kapalı, tek işçiyle yeniden denendi.

## Test, mağaza ve açık işler

65.532 çekirdek ve arayüz kontrolü geçti. Masaüstü stresinde 50 oyun ve 1.695 hamle tamamlandı. Android 11 telefonda kurulum, soğuk açılış ve aynı süreçte arka plandan dönüş doğrulandı. Geliştirici oyunun telefonda düzgün çalıştığını bildirdi. Telefon ADB dokunma otomasyonunu reddetti. Tek tek oyun senaryoları, ses, titreşim ve Android 16 / 16 KB çalışma testi açık. [Test raporu](RELEASE_TEST_REPORT.md) · [Android cihaz raporu](ANDROID_RELEASE_TEST_REPORT.md)

[512×512 ikon](../release/google-play/icons/LumiBlock-512.png) · [1024×500 tanıtım grafiği](../release/google-play/graphics/LumiBlock-feature-1024x500.png) · [1080×1920 ekranlar](../release/google-play/screenshots) · [EN-US](../release/google-play/metadata/store_listing_en-US.md) · [TR-TR](../release/google-play/metadata/store_listing_tr-TR.md)

[EN gizlilik taslağı](../release/google-play/compliance/privacy_policy_en.html) · [TR gizlilik taslağı](../release/google-play/compliance/privacy_policy_tr.html) · [Konsol formları](../release/google-play/compliance/PLAY_CONSOLE_FORM_GUIDE_TR.md) · [Yükleme](GOOGLE_PLAY_UPLOAD_GUIDE_TR.md) · [Kabul matrisi](RELEASE_ACCEPTANCE_MATRIX.md)

Geliştirici, gizlilik politikası URL’sini Play Console’daki ilgili alana girmeli ve hesap koşullarına göre test ve inceleme işlemlerini yürütmeli. Hareketsizlik uyarısı Play Console’da ayrıca doğrulanmalı.

## Gizlilik bağlantısı ile yeniden derleme

25 Kasım 2026. Onaylı İngilizce ve Türkçe politika GitHub Pages üzerinden yayımlandı. Yerel HTML, SHA-256 ile karşılaştırılan herkese açık HTTPS yanıtıyla eşleşti. Depodaki site revizyonu `ca56bea`. İki imzalı Android dosyasında oyun ayarlarına gömülü HTTPS adresi ve önceki sürümle aynı yükleme sertifikası doğrulandı. Sürüm kimliği `1.0.0/1` korundu. [Yayımlanan politika](https://perihanozby.github.io/lumiblock-privacy/)

Gizlilik bağlantısı ayarlar testi 30 kontrol, son tam arayüz koşusu 2603 kontrol ve sıfır hata. Android cihaz ölçümleri gizlilik URL’si eklenmeden önceki imzalı APK ile alındı.
