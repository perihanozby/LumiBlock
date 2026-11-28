# Google Play uygunluk denetimi

Doğrulama tarihi 25 Kasım 2026. Kapsam Android telefon oyunu ve ilk Play yayını.

| Gereksinim | Kaynak | Uygulama durumu ve kalan işlem |
|---|---|---|
| Hedef API | [Google Play hedef API](https://support.google.com/googleplay/android-developer/answer/11926878) | API 36, 31 Ağustos 2026’dan itibaren yeni telefon uygulamaları için gerekli. Yayın yapılandırması 36. |
| Minimum SDK | [Android uses-sdk](https://developer.android.com/guide/topics/manifest/uses-sdk-element) | Godot şablonu API 24. Bu değer uygulamanın kurulum alt sınırıdır. |
| AAB ve Play App Signing | [Sürüm hazırlama](https://support.google.com/googleplay/android-developer/answer/9859348), [Play App Signing](https://support.google.com/googleplay/android-developer/answer/9842756) | İlk Play yüklemesi için AAB ve yükleme anahtarı. Google Play dağıtım APK’larını uygulama imzalama anahtarıyla imzalar. |
| 64 bit ve 16 KB | [64 bit](https://developer.android.com/google/play/requirements/64-bit), [Sayfa boyutu](https://developer.android.com/guide/practices/page-sizes) | ARM64 hedefleniyor. Final dosyada ELF LOAD segmentleri ve oluşturulan APK hizalaması ölçülmeli. |
| Manifest ve bileşenler | [Android exported](https://developer.android.com/privacy-and-security/risks/android-exported) | Uygulama şablonunda başlatıcı takma adı dışa açık, ana etkinlik kapalı ve yedekleme devre dışı. Son birleştirilmiş manifesti yapı raporuyla karşılaştırın. |
| Ekran kenarları ve yaşam döngüsü | [Android 16](https://developer.android.com/about/versions/16/behavior-changes-16) | Güvenli alan ve odak testleri masaüstünde çalışıyor. API 36 fiziksel ekran kesiti, gezinme çubuğu ve arka plan doğrulaması bekliyor. |
| Kullanıcı verileri | [Uygulama içeriği](https://support.google.com/googleplay/android-developer/answer/9859455), [Veri güvenliği](https://support.google.com/googleplay/android-developer/answer/10787469) | Yerel veri envanteri aşağıda. Konsol beyanı geliştiriciye ait. Herkese açık HTTPS sayfası ve oyun içi URL doğrulandı. [Gizlilik politikası](https://perihanozby.github.io/lumiblock-privacy/) |
| Reklam ve Families | [Reklam beyanı](https://support.google.com/googleplay/android-developer/answer/9859455), [Families](https://support.google.com/googleplay/android-developer/answer/9893335) | Reklam entegrasyonu bulunmadı. Gerçek hedef yaş aralığını ve Families uygulanabilirliğini geliştirici belirler. |
| Mağaza içeriği | [Görsel özellikleri](https://support.google.com/googleplay/android-developer/answer/9866151), [Mağaza giriş sınırları](https://support.google.com/googleplay/android-developer/answer/9859152) | 512×512 RGBA ikon, 1024×500 RGB tanıtım grafiği, altı 1080×1920 (9:16) gerçek oyun görüntüsü ve EN/TR metinleri üretildi. |
| Hesaba özgü test | [Kişisel hesaplar](https://support.google.com/googleplay/android-developer/answer/14151465) | 13 Kasım 2023 sonrası açılan kişisel hesaplarda en az 12 testçinin 14 gün kesintisiz katılımı gerekli. Konsol paneli bu hesapta geçerli iş akışını gösterir. |

## Veri envanteri

| Veri | Amaç ve saklama | İletim, alıcı ve silme |
|---|---|---|
| Dil, görünüm, ses, titreşim, hareket ve diğer tercihler | Tercihlerin kalıcılığı. Android uygulama alanında. | Uygulama dışına gönderim yok. Ayarlardan sıfırlama ve Android verilerini temizleme mümkün. |
| Oyun durumu, PRNG durumu, puan, yerel istatistik ve günlük kayıtlar | Oyuna devam etme, sonuçları ve günlük ilerlemeyi gösterme. Android uygulama alanında. | Uygulama dışına gönderim yok. İlerlemeyi sıfırlama veya uygulama verilerini temizleme ile kaldırılabilir. |
| Politika bağlantısı | Kullanıcı Gizlilik ekranındaki bağlantıya dokunduğunda doğrulanan GitHub Pages adresi cihazın tarayıcısında açılır. | Oyun kaydı bağlantıya eklenmez. GitHub Pages güvenlik amacıyla ziyaretçilerin IP adreslerini kaydeder. Bu işlem ve destek e-postalarının saklama süresi web politikasında açıklanır. |

Kaynak taraması uygulama hesabı, cihaz tanımlayıcısı, uygulama içi sunucu isteği, reklam, analiz, ödeme veya crash-reporting entegrasyonu göstermedi. Uygulamanın oyun verileri için zorunlu ya da isteğe bağlı sunucu toplaması ve bu nedenle aktarım şifrelemesi beyanı yok. Manifest doğrulaması son eser için ayrı değerlendirilir.
