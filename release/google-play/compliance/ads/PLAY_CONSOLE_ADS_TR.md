# Google Play Console beyanları — LumiBlock AdMob sürümü

| Alan | Girilecek beyan ve kanıt |
|---|---|
| Reklamlar | **Evet.** Yetişkin oturumunda Klasik oyun sonu isteğe bağlı ödüllü reklam ve doğal oyun sonu geçişinde sınırlı geçiş reklamı. |
| Uygulama erişimi | Tüm oyun ve ayarlar erişilebilir. Hesap, abonelik veya ödeme gerektirmez. |
| Hedef kitle | Karma. Geliştirici çocukları ve yetişkin yaşlıları hedefliyor. Play’in sunduğu çocuk yaş bantlarından gerçekten hedeflenenleri geliştirici seçmeli. Yetişkin grubu 18 ve üzeri. Çocuklar ve yaşı bilinmeyenler için reklam ve UMP başlatılmaz. |
| Gizlilik politikası | https://perihanozby.github.io/lumiblock-privacy/ |
| Geliştirici web sitesi | https://perihanozby.github.io/ |
| Destek e-postası | asterigod@gmail.com |
| Reklam kimliği | Uygulama manifestinden `com.google.android.gms.permission.AD_ID` ve AdServices izinleri kaldırıldı. Play'in Reklam Kimliği beyanını üretim manifesti ve Android sürümüne göre SDK davranışı ile karşılaştırarak tamamlayın. Diğer tanımlayıcılar Veri güvenliği beyanında kalır. |
| İçerik derecelendirme | Play anketini mevcut oynanış ve reklam davranışına göre yanıtlayın. Derecelendirmeyi IARC verir. |

## Veri güvenliği

- Yetişkin reklam oturumunda Google Mobile Ads 25.5.0’ın belgelediği **yaklaşık konum** (IP’den), **uygulama etkileşimleri**, **tanılama** ve **cihaz veya diğer tanımlayıcılar** için **toplanır ve paylaşılır** olarak değerlendirin. Amaçlar reklam veya pazarlama, analiz ve sahtekârlık önleme, güvenlik ve uygunluktur. Google SDK aktarımda TLS bildirir.
- Reklam akışı yalnızca yetişkin oturumunda UMP sonucu izin verirse başlatılır. Rıza tercihi Google tarafından işlenebilir. Ret seçeneği, SDK’nın kısıtlı reklam için izin verdiği her durumda ağ ve veri işlemesini sıfırlamayı garanti etmez. Bu yüzden **isteğe bağlı toplama** seçeneğini işaretlemeden önce son mesaj ayarlarının, bölgesel tercihin ve etkin SDK ayarlarının kullanıcıya veri toplamayı kapatma seçeneği verdiğini doğrulayın.
- Yaş sınıflandırması yalnızca cihaz oturumunda kalır. Girilen yaş, oyun skoru, ilerleme, günlük kayıtlar ve yerel ayarlar reklam SDK’sına iletilmez.
- Oyuncu hesabı ve hesap silme akışı yoktur. Kullanıcı yerel oyun verilerini cihazın uygulama ayarlarından kaldırabilir. Google reklam tercihleri, UMP gerekli gördüğünde **Ayarlar → Gizlilik → Reklam gizlilik seçenekleri** bölümünden değiştirilebilir.
- Google'ın SDK belgesi ile son canlı AdMob ayarlarını form göndermeden önce karşılaştırın. Harici geliştirici sitesinin işleyişi gizlilik politikasında açıklanır.

[SDK veri beyanı](https://developers.google.com/admob/android/privacy/play-data-disclosure) · [Families](https://support.google.com/googleplay/android-developer/answer/9893335) · [Reklam politikası](https://support.google.com/googleplay/android-developer/answer/9857753)


## Üretim paketi ve web politikası karşılaştırması — 25 Kasım 2026

| Veri veya davranış | Üretim paketi | Web politikası ve Play beyanı |
|---|---|---|
| IP ve yaklaşık konum | Google Mobile Ads SDK 25.5.0, uygun yetişkin oturumunda kullanılır. Manifest hassas konum izni istemez. | IP ve yaklaşık konum açıklanır. Veri güvenliğinde yaklaşık konum için toplama ve paylaşma değerlendirilir. |
| Etkileşim, tanılama ve tanımlayıcılar | Aynı SDK’nın resmi beyanında otomatik toplama ve paylaşma belirtilir. Android AD_ID ve AdServices izinleri kaldırılmıştır. Başka cihaz veya hesap tanımlayıcıları yine kapsamda olabilir. | Dört veri türü hem Türkçe hem İngilizce politikada açıklanır. Google aktarım için TLS bildirir. |
| Rıza | UMP 4.0.0 yalnızca yetişkin oturumunda çalışır. Reklam isteği öncesi `canRequestAds()` denetlenir. Tercih düğmesi UMP gerektiğini bildirirse görünür. | Bölgesel tercihler ve sonradan değiştirme yolu açıklanır. Rıza reddi, Google’ın izin verdiği sınırlı reklamlardaki işlemenin tümünü durdurmayı garanti etmez. |
| Çocuklar, yaş ve yerel oyun kayıtları | Çocuk veya yaşı bilinmeyen oturumda reklam ve UMP çağrılmaz. Yaş değeri gönderilmez veya kaydedilmez. Oyun kayıtları yerelde kalır. | Her iki politika aynı ayrımı ve yerel dosya silme yöntemini belirtir. |

Karşılaştırma üretim manifesti, uygulama kaynak kodu ve kullanılan sürümün Google SDK beyanı üzerinden yapıldı. Canlı sunucu veri aktarımı ve hesaba özel AdMob ayarları cihaz trafiğiyle doğrulanmadı. Play Console formu hesabın sahibince gönderilir.
