# LumiBlock 1.0.1 reklam entegrasyonu

1 Aralık 2026. Sürüm adayı `1.0.1`, kod `2`, paket `com.asteriagod.lumiblock`. Play Console’da bildirilen üretim sürümü 1.0.0. Tüm kanallardaki en yüksek paket kodu App Bundle Explorer’dan ayrıca karşılaştırılmalı.

## Entegrasyon

Godot 4.7.2 Android v2 Java köprüsü `LumiAds`, Google Mobile Ads Legacy 25.5.0 ve UMP 4.0.0 kullanır. SDK önkoşulları min API 24 ve compile API 35 veya üzeridir. Uygulama API 36’yı hedefler. GMA Next-Gen alternatif olarak incelendi, mevcut çalışan Legacy köprüsü dört biçim için genişletildi. [Google Ads SDK](https://developers.google.com/admob/android/quick-start) · [UMP](https://developers.google.com/admob/android/privacy)

| Biçim | Kural |
|---|---|
| Ödüllü | Klasik oyun sonu, açık opt-in ve SDK ödül callback’i. En fazla bir devam. Devam puanları rekora eklenmez. |
| Geçiş | Üç gerçek oyun bitişinden sonra, en az 120 saniye arayla, oyun sonundaki Ana Menü düğmesinden. Sistem geriyle veya oynanışta gösterilmez. Ödül sonrası bekleme en az 120 saniye. |
| Açılış | İlk üç uygulama başlatmasında yok. Sonrasında hazır reklamla ve yalnız ana menüye güvenli bir ön plan dönüşünde, en az 300 saniye arayla. Etkin veya kaydedilmiş devam edilebilir oyun, başka tam ekran akışı veya reklamdan dönüş bunu engeller. Hazır reklam bulunmadığında açılışa bekleme eklenmez. Önbellek istek anından itibaren en fazla dört saat. |
| Banner | Yalnız ana menü. Android ekran kenar boşlukları ve doğal reklam genişliği hesaba katılır. Godot yer ayırdığını bildirene kadar reklam görünmez. Menüden çıkış, rıza ve tam ekran reklamlarında gizlenir. Görünür banner’ın otomatik yenilemesini SDK yönetir. |

Frekans `services/ad_frequency.gd` dosyasında. Kimlikler `integrations/android-ads/ad-units.json` dosyasında. Test ve üretim derlemeleri ayrı kimlik ve UMP kaynak kümeleri kullanır. Hatalarda gecikme 15 saniyeden başlar ve üst sınır 480 saniyedir. Güvensiz ekranda veya arka planda yeniden deneme yapılmaz.

## Ölçüm ve gizlilik

DAU, elde tutma ve oturum süresi için kullanıcı kimliği olmadan cihazda 31 günlük etkinlik geçmişi ve toplam ön plan süresi tutulur. SDK istek, yükleme, gösterim, ödül tamamlama ve impression-level gelir geri çağrılarını cihazda biçime göre toplar. Gelir toplamları para birimi ve kesinlik düzeyine göre ayrılır. AdMob hesabı küresel istek, eşleşme, gösterim ve gelir için kaynak olarak kalır. Yerel sayaçlardan küresel DAU, kullanıcı elde tutma oranı veya ARPDAU çıkarılamaz. Yeni Firebase veya telemetri aktarımı eklenmedi. Gelecekte sıklık deneyi için eşikleri ortak kural dosyasından değiştirin.

Hedef kitle 13+. Uygulama 13–17 yaş ve yaşı bilinmeyen oturumlarda da reklam ve UMP başlatmaz. Yaş değeri saklanmaz. Yetişkin oturumunda UMP rıza kontrolü geçmeden reklam isteği gönderilmez. Ret sonrası SDK’nın izin verdiği kısıtlı işlemler Veri Güvenliği beyanına dahildir. [Gizlilik politikası](https://perihanozby.github.io/lumiblock-privacy/) · [Google SDK veri beyanı](https://developers.google.com/admob/android/privacy/play-data-disclosure) · [Play hedef kitle](https://support.google.com/googleplay/android-developer/answer/9285070)

Play Console’da reklam içeriyor beyanı Evet. Geliştirici web sitesi `https://perihanozby.github.io/`, politika `https://perihanozby.github.io/lumiblock-privacy/`. [app-ads.txt](https://perihanozby.github.io/app-ads.txt) dosyasının yayımlanması ve AdMob hesap eşleşmesi ayrı kontrollerdir.


## Play Console hazırlığı

- **Üretim → Yeni sürüm oluştur** yolunda 1.0.1 paketinden önce App Bundle Explorer'daki en büyük kodu kontrol edin. Kod 2 yalnızca tüm yüklenen kodlar 1 veya altındaysa uygundur.
- [Reklam ve veri güvenliği beyanı](../release/google-play/compliance/ads/PLAY_CONSOLE_ADS_TR.md) dört reklam biçimi ve 13+ hedefle güncellendi. Önceki 1.0.0 raporu bu yayın için tarihsel kayıttır.
- Geliştirici, geçerli AdMob uygulamasının Hazır olduğunu, reklam sunumunun etkin olduğunu, Play bağlantısının bulunduğunu ve dört reklam biriminin etkin olduğunu bildirdi. Avrupa GDPR mesajı yayında. ABD mesajına uygulama eklenmiş, bu uygulama kimliğiyle yayında olduğu ayrıca teyit edilmedi.
## Test sonuçları

| Kontrol | Sonuç |
|---|---|
| Çekirdek ve kayıt regresyonu | 66.752 kontrol, 0 hata. İlk üç açılış, 120/300 saniye sınırları, etkin oyun ve saat geri alınması denendi. |
| Arayüz, yerelleştirme ve reklam akışı | 2.632 kontrol, 0 hata. Ödülsüz kapanış, tek ödül, reklam bulunamaması, sayaç ve rekor ayrımı yerel sahte köprüyle denendi. |
| Fiziksel demo APK | Android 11 / API 30 ve 4 KB cihazda kurulum, soğuk açılış ve aynı süreçte sıcak dönüş başarılı. Android başlangıç günlüğünde script hatası veya çökme görülmedi. |
| Fiziksel reklam ve rıza akışları | Kullanıcı, 1.0.1 demo uygulamasında birkaç oyun sonrasında Test Ad gördü. Ayrı Avrupa UMP demosunda formu açma, reddetme, gizlilik tercihlerinden yeniden açma ve kabul etme adımlarını tamamladığını bildirdi. Cihaz günlüğü bu seçimleri bağımsız olarak teyit etmedi. Gösterim biçimi ve kaçıncı oyundan sonra gerçekleştiği belirtilmedi. Kullanıcı ayrıca ödüllü reklamla ikinci şansın cihazda çalıştığını bildirdi. Erken kapatmada ödül verilmemesi ve devam hakkının yalnızca bir kez verilmesi otomatik testlerde geçti. Bu iki ayrıntı için ayrı bir cihaz sonucu kaydedilmedi. |
| Android dağıtım uyumluluğu | Demo AAB/evrensel APK yapısı, ARM64 ELF LOAD hizalaması, 16 KB ZIP hizalaması ve hedef API 36 geçti. Fiziksel 16 KB cihaz testi çalıştırılmadı. |
| Play sürüm durumu | Kullanıcının Console özeti 1.0.0 üretimini gösteriyor. Kurulu paket versionCode 1 bildirdi. Tüm kanalların App Bundle Explorer en yüksek kodu ayrı doğrulanmalı. |
| Halk açık adresler | Play mağaza girişindeki geliştirici ve gizlilik URL’leri ayrı ayrı doğrulandı. Kök app-ads.txt HTTPS 200 / text/plain ve beklenen satırı sunar. AdMob hesabındaki eşleşme ve reklam teslimi doğrulanmadı. |

[İmzalı Google demo test APK’sı](../build/ads-test/LumiBlock-v1.0.1-AdMob-test.apk) · [Cihaz dönüş günlüğü](../build/evidence/monetization-final-demo-device.txt) · [Play bağlantıları](../build/evidence/monetization-final-public-play.txt) · [Web kanıtı](../build/evidence/developer-pages-live.txt)


## İmzalı üretim adayı

| Dosya | Bayt | SHA-256 |
|---|---:|---|
| [LumiBlock-v1.0.1-release.aab](../release/google-play/builds/LumiBlock-v1.0.1-release.aab) | 35286180 | `5d97097f92ba0ed2f53179d36cf82e5364a668fd3dfda18d1d066ec4bde6b70e` |
| [LumiBlock-v1.0.1-release.apk](../release/google-play/builds/LumiBlock-v1.0.1-release.apk) | 86015532 | `709d2b4f82610b749ea8001c2745bb88637c3f28d17b1818d93ce8f7a54b13d2` |


`bundletool validate`, mevcut sertifikanın iki dosyayla eşleşmesi, JAR ve APK imzası, min API 24 ve hedef API 36, dört üretim kimliği, UMP üretim kipi, demo/QA işaretlerinin bulunmaması, ARM64 ELF ve 16 KB ZIP hizalaması geçti. İmzalayan sertifika önceki 1.0.0 yükleme sertifikasıdır.

**Yükleme öncesi açık kontroller.** App Bundle Explorer’da tüm kanallardaki en yüksek kod, ABD mesajının yayın durumu ve cihazda henüz tamamlanmamış reklam ve tercih senaryoları. AdMob hesabında app-ads.txt eşleşmesi ve canlı reklam teslimi doğrulanmadı.

## Değişiklikler

- `integrations/android-ads/` merkezi Google kimlikleri, Android Java köprüsü, Gradle ve manifest bağları.
- `services/ads_service.gd` ve `services/ad_frequency.gd` reklam sıklığı, ön plan, tam ekran kilidi, yerel oturum sayaçları.
- `app/app_root.gd`, `app/screen_router.gd`, `core/save_schema.gd` doğal ekran geçişleri ve mevcut kayıtla uyumlu sayaçlar.
- `ui/components/safe_area_container.gd` ve `ui/screens/menu_screen.gd` yalnız ana menüde banner alanı.
- `export_presets.cfg`, `app/build_info.gd` ve dışa aktarma, imza, doğrulama araçları 1.0.1 / 2.
- `tests/unit/test_ad_frequency.gd`, `tests/unit/test_ad_second_chance.gd`, `tests/ui/test_banner_space.gd` yeni davranış ve kayıt regresyonları.
- İngilizce ve Türkçe politika, Play beyanı, mağaza sürüm notları ve bu rapor.
