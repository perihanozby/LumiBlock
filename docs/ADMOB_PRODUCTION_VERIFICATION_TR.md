# LumiBlock 1.0.0 AdMob üretim doğrulaması

25 Kasım 2026. Üretim paket kimliği `com.asteriagod.lumiblock`, sürüm adı `1.0.0`, sürüm kodu `1`. Geliştirici, Play Console’a henüz paket yüklenmediğini teyit etti. Android minimum API 24, hedef API 36 ve ARM64.

| Eser | Dosya | Bayt | SHA-256 |
|---|---|---:|---|
| AAB | [LumiBlock-v1.0.0-release.aab](../release/google-play/builds/LumiBlock-v1.0.0-release.aab) | 35276038 | `86595211d83608e8314459eb2fb71683f11cc961084ebafa0873b0276d551a4a` |
| APK | [LumiBlock-v1.0.0-release.apk](../release/google-play/builds/LumiBlock-v1.0.0-release.apk) | 86015371 | `147713c3c1b104065ad09dceaac2ffa7f0eadfc5b72bd334fc48a13bddc46bbf` |

| Kontrol | Sonuç |
|---|---|
| Mevcut yükleme anahtarı | Her iki eser için sertifika, eski sürümle eşleşti. |
| Paket ve imza | bundletool, JAR imzası, APK apksigner v2, manifest ve 16 KB ELF/ZIP hizalaması başarılı. |
| AdMob ve UMP | Gerçek uygulama ve iki reklam birimi kimliği üretim manifestinde doğrulandı. Üretim rıza kipi etkin. Uygulamanın demo kimlikleri ve UMP debug yapılandırması üretim kaynak kümesinin dışına alındı. İki eserin DEX girdilerinde demo kimliği, test kipi ve QA günlüğü işaretleri aranıp bulunmadı. |
| Oyun ve reklam mantığı | Son tam regresyon 66.741 çekirdek ve 2.629 arayüz kontrolünde 0 hata. Üretim için yeniden koşulan odaklı reklam testi 26 kontrol ve 0 hata. |
| Fiziksel geçiş reklamı | Geliştirici resmi demo geçiş reklamının telefonda açıldığını doğruladı. |
| Fiziksel UMP ve ödüllü reklam | Test uygulaması açıldı. Geliştirici form açılışını bildirdi, tercih adımlarını teyit edemedi. Bu oturumda cihazın ADB dokunma denemesi `INJECT_EVENTS` ile reddedildi. Fiziksel ret, kabul, seçimleri yeniden açma ve ödüllü demo reklamın erken kapatma/tamamlama sonuçları doğrulanmadı. |
| Veri güvenliği ve gizlilik | Yayımlanan iki dilli politika, Google Mobile Ads 25.5.0 ve UMP 4.0.0 için kaynak kod ve paket manifestiyle karşılaştırıldı. Canlı hesaba özgü veri aktarımı ve canlı reklam teslimi doğrulanmadı. |

[Play Console reklam ve veri güvenliği beyanları](../release/google-play/compliance/ads/PLAY_CONSOLE_ADS_TR.md) · [Gizlilik politikası](https://perihanozby.github.io/lumiblock-privacy/) · [Geliştirici sitesi](https://perihanozby.github.io/) · [İmzalı paket kanıtı](../build/evidence/release-verified.json)

AdMob hesap incelemesi, mağaza bağlantısı ve hesap düzeyindeki app-ads.txt doğrulaması imzalama koşulu olarak kullanılmadı.
