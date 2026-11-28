# LumiBlock reklamlı Android sürümü

[Güncel imzalı üretim dosyaları ve doğrulama](ADMOB_PRODUCTION_VERIFICATION_TR.md). Aşağıdaki önceki üretim durumu kayıtları tarihsel test aşamalarını gösterir.

25 Kasım 2026.

## SDK ve uygulama

Google, Android için Next-Gen SDK 1.7.0'ı tercih edilen yeni entegrasyon olarak yayımlıyor. Bu sürümde Godot 4.7.2 şablonunun mevcut Java ve Android derleme zincirinde değişiklikleri sınırlamak için Google'ın güncel Mobile Ads SDK (Legacy) 25.5.0 ve UMP 4.0.0 sürümleri doğrudan bir Godot Android v2 köprüsüne bağlandı. Poing'in yayımladığı eklenti 4.7.2'yi kapsıyor. Proje yalnızca iki reklam biçimi ve rıza akışı kullandığından doğrudan entegrasyon seçildi. [Google sürümleri](https://developers.google.com/admob/android/next-gen/migration) · [UMP](https://developers.google.com/admob/android/privacy) · [Poing sürümleri](https://github.com/poingstudios/godot-admob-plugin/releases)

- Klasik oyun sonu isteğe bağlı ödüllü reklam, tek kullanım. Boş hücreye yerleştirilebilecek bir blok verilir. Tahta aynen devam eder, önceki kombo sona erer ve devam puanları rekorlara veya günlük görevlere eklenmez.
- Geçiş reklamı sayacı gerçek bitişleri sayar. Kayıt aynı oyunu ikinci kez saymaz. Üç bitişten sonra yalnızca oyun sonundan ana menüye doğal dönüşte, reklam hazırsa denenir. Aktif oyun, uygulama açılışı ve reklam ödülünün hemen ardından geçiş reklamı seçilmez.
- UMP oturum başına güncellenir. Gerekli form, güvenli menüde açılır. Reklam SDK'sı başarılı rıza akışı ve `canRequestAds()` sonrasında başlatılır. Gizlilik seçenekleri UMP gerektirirse Ayarlar → Gizlilik bölümünde görünür.
- Çevrimdışı oyun ve kayıt devam eder. Rıza güncellemesi veya reklam yüklemesi başarısızsa reklam sunulmaz. Oyun sonu ekranının normal düğmeleri kullanılabilir.
- Ayrı test paketi `com.asteriagod.lumiblock.adstest`. Derlemede Google'ın örnek uygulama kimliği ve ödüllü/geçiş demo birimleri kullanılır. Test APK'sı üretim kayıtlarını değiştirmez. [Resmi test kimlikleri](https://developers.google.com/admob/android/test-ads)

## AdMob ve Play Console

1. AdMob'da Android uygulamasını `com.asteriagod.lumiblock` olarak oluşturun. Uygulama kimliğini (`~`), **Rewarded** reklam birimini (`/`) ve **Interstitial** reklam birimini (`/`) kaydedin. Rewarded Interstitial ayrı bir biçimdir.
2. Privacy & messaging bölümünde dağıtılan bölgeler için gerekli mesajları oluşturup yayımlayın. Rıza verme, reddetme, seçimleri değiştirme, çevrimdışı ve no-fill akışlarını resmi test ortamında kontrol edin. Gerektiğinde AdMob uygulama doğrulamasını ve geliştirici web sitesinin kökündeki `app-ads.txt` kaydını tamamlayın. [Uygulama doğrulaması](https://support.google.com/admob/answer/14538460)
3. Play Console'da reklam beyanını **Evet** olarak güncelleyin. Veri güvenliği için Google SDK'nın otomatik toplama ve paylaşımı IP (yaklaşık konum), uygulama etkileşimleri, tanılama ve cihaz/hesap kimlikleriyle eşleştirin. Amaçlar reklam, analiz ve sahtekârlık önlemedir. Google aktarımda TLS bildirir. Paket reklam kimliği iznini kaldırır. Diğer tanımlayıcılar ve diğer SDK veri işleme türleri devam edebilir. Son manifest ve güncel dokümanla Reklam Kimliği beyanını ayrıca doğrulayın. [SDK veri beyanı](https://developers.google.com/admob/android/privacy/play-data-disclosure)
4. Gerçek hedef yaş grubunu ve oyunun çocuklara yönelik olup olmadığını değerlendirin. Çocukları veya yaşı bilinmeyen kullanıcıları kapsayan tasarımlarda Families kuralları ve uygun SDK, yaş ve reklam sunumu düzenlemeleri ayrı doğrulanmalıdır. Maksimum reklam içerik derecesi G tek başına bu yükümlülükleri karşılamaz. Geliştirici karma kitleyi doğruladı. Yaş alanı ödül veya reklam yönlendirmesi içermez ve atlanabilir. Yalnızca oturumda 18 yaş ve üstü olarak sınıflanan oyuncuda Google Ads ve UMP çağrılır. Çocuk ve yaşı bilinmeyen akışlar reklamsızdır. Yaşın kendisi kaydedilmez veya gönderilmez. Bu önlemlerin gerçek cihaz ve Play Families incelemesi tamamlanmalıdır. [Families politikası](https://support.google.com/googleplay/android-developer/answer/9893335) · [Ödüllü reklam kuralları](https://support.google.com/admob/answer/7313578)
5. Reklamlı politika metinleri `release/google-play/compliance/ads/` altında. [Herkese açık web politikası](https://perihanozby.github.io/lumiblock-privacy/) reklamlı ve reklamsız sürümlere hangi hükümlerin uygulandığını ayrı açıklar.

## Derleme

`tools/export_ads.ps1 -Mode test` yalnızca resmi test kimliklerini içeren ayrı Android paketini üretir. `-Mode production` canlı uygulama, ödüllü ve geçiş kimliğini sırasıyla `LUMIBLOCK_AD_APP`, `LUMIBLOCK_AD_REWARDED`, `LUMIBLOCK_AD_INTERSTITIAL` ortam değişkenlerinden alır. Gerçek hedef ve yayımlanmış politika/UMP hazırlığı için `LUMIBLOCK_AD_AUDIENCE=confirmed-mixed` ve `LUMIBLOCK_AD_CONSOLE_READY=yes` gereklidir. Kullanıcı, App Bundle Explorer’a paket yüklenmediğini doğruladı. Mevcut kod 1 bu durumda uygundur. Tekrar kontrol sonucunu `LUMIBLOCK_PLAY_MAX_VERSION_CODE` olarak verin (`0` yalnızca hiç yükleme yapılmadıysa). Sağlanan gerçek kimlikler yerel, Git dışındaki hesap yapılandırmasında hazır. Üretime geçiş değişkeni karışık hedef kitle, yayımlanan açıklama ve gerekli UMP mesajları doğrulandığında etkinleştirilir. Hesap onayı bunun dışında izlenir.

Üretim adayı hazır olduğunda `tools/sign_release.ps1 -Staging build/ads-production` ile mevcut yükleme anahtarını kullanın. `tools/verify_release.py --ads` ile imzayı, üretim paketini, 16 KB hizalamayı ve reklam manifestini kontrol edin. Sürüm kodu 1 daha önce Play'e yüklendiyse yeni sürüm kodunu kullanın.


## app-ads.txt

[app-ads.txt](https://perihanozby.github.io/app-ads.txt) kök GitHub Pages sitesinde yayımlandı ve oturumsuz HTTPS 200 / text/plain ile satır içeriği doğrulandı. [Geliştirici ana sayfası](https://perihanozby.github.io/) ve [gizlilik politikası](https://perihanozby.github.io/lumiblock-privacy/) aynı kontrolde HTTPS 200 döndürdü. Mağaza girişinin geliştirici web sitesi alanına kök adresi ekleyin. Gizlilik URL’si alanında gizlilik sayfasını kullanın. [Google app-ads.txt kılavuzu](https://support.google.com/admob/answer/9363762)


## Hesap durumu

Geliştirici bildirimine göre Avrupa GDPR ve ABD eyalet mesajları 25 Kasım 2026 tarihinde yayımlandı ve ödeme profili tamamlandı. AdMob hesap incelemesi, mağaza bağlantısı ve app-ads.txt hesap doğrulaması bekliyor. Bu hesap incelemeleri üretim AAB hazırlığının koşulu değildir. Üretim imzası, kullanıcı tarafından istenen cihaz düzeyindeki teknik testlere bağlıdır. Önceki reklamsız imzalı dosyalar ayrı tutuldu.

Geliştirici, AdMob ekranının reklam isteği saptamadığını bildirdi. CDN düz metin yanıtı doğrulandı ve Play mağaza girişi hazırlandı. AdMob taraması ve hesap doğrulaması bekliyor.


## Doğrulama sonuçları

| Kontrol | Sonuç |
|---|---|
| Godot çekirdek ve kayıt regresyonu | 66.741 kontrol, 0 hata. Metinlerden gereken glifler yeniden alt kümelendi. |
| Godot arayüz ve reklamsız yerel reklam akışı testleri | 2.629 kontrol, 0 hata. Yaş kısıtı, çevrimdışı reklam yokluğu, sıklık, ödülsüz kapanış, kazanılan ikinci şans ve rekor ayrımı test edildi. |
| Google demo Android AAB | `bundletool validate`, API 36 hedefi, min API 24, ARM64 ELF ve 16 KB paket hizalaması geçti. AAB SHA-256 `4754d512cf977d780a75f7bbfcde32e0df94982dee7fbe9bf297a33b6f910213`. |
| Google demo APK ve cihaz açılışı | APK v2/v3 yerel test imzası doğrulandı. Android 11 (API 30, 4 KB) telefona ayrı paket olarak kuruldu ve soğuk açılış 3.320 ms etkinlik süresiyle tamamlandı. Uygulama sürecinde taranan başlangıç hatalarına rastlanmadı. |
| Gerçek cihazda UMP ve reklam | Google formunun kabul, ret ve tercih değiştirme akışı ve gerçek reklam teslimi bekliyor. APK açılışı reklam gösterimini otomatik tetiklemedi. |
| Üretim | Reklamlı üretim imzası bekliyor. `com.asteriagod.lumiblock`, sürüm kodu 1 ve mevcut yükleme anahtarı için akış hazır. |

- [İmzalı yerel test APK’sı](../build/ads-test/LumiBlock-AdMob-test.apk), 86011275 bayt, SHA-256 `5662c347b7f9f7fcc39645bd18b94f8c21bdf8d1289443585b929370862dc712`.
- [Cihaz başlangıç görüntüsü](../build/evidence/ads-test-device.png)
- [Geliştirici sitesi HTTPS kanıtı](../build/evidence/developer-pages-live.txt)
- [Google Play Reklam politikası](https://support.google.com/googleplay/android-developer/answer/9857753)


## Cihazda UMP test paketleri

`tools/export_ads.ps1 -Mode consent-eea` ve `-Mode consent-us`, yayımlanan UMP mesajlarını görmek için LumiBlock'un gerçek **uygulama kimliğini** kullanır. Ödüllü ve geçiş **birimleri** Google'ın resmi demo kimlikleridir. Ayrı paket kimlikleri ile UMP seçimleri birbirinden ve üretim oyunundan ayrılır. Zorlanan bölge ve tanılama günlüğü bu test paketlerindedir. Üretim manifesti üretim kipini ve ayrı gerçek reklam birimlerini doğrular.

1. Yetişkin oturumunda Avrupa formunda reddedin. Gizlilik ekranından seçenekleri tekrar açıp tercihi değiştirin. ABD paketinde eyalet mesajı ve varsa vazgeçme seçeneğini doğrulayın.
2. Yalnızca **Test Ad** etiketli reklamlarla erken kapatma ve başarıyla tamamlama davranışını fiziksel olarak deneyin. İkinci şans en fazla bir kez verilir.
3. Cihazı çevrimdışına alıp test paketini yeni oturumda açın. Oyun oynanabilmeli ve reklam bulunmadığında normal oyun sonu düğmeleri çalışmalı.


## Yayın öncesi son doğrulama — 25 Kasım 2026

- Regresyon koşusu 66.741 çekirdek ve 2.629 arayüz kontrolüyle sıfır hata verdi. Oyun, yüklenmiş reklam olmadan oynanabiliyor. Yerel testte ödül callback'i yoksa devam verilmedi ve başarı sonucunda tek devam hakkı verildi.
- Kullanıcı, resmi demo birimlerinden geçiş reklamının fiziksel Android 11 telefonda açıldığını bildirdi.
- [Avrupa UMP test APK’sı](../build/ads-consent-eea/LumiBlock-consent-eea.apk) ve [ABD UMP test APK’sı](../build/ads-consent-us/LumiBlock-consent-us.apk) ayrı paketler olarak doğrulandı, imzalandı ve telefona kuruldu. Avrupa paketi açıldı. Kullanıcı bir form açıldığını bildirdi. Ayrı ayrı ret, kabul ve tercihi değiştirme sonuçları henüz doğrulanmadı.
- [İmzasız üretim AAB](../build/ads-production/LumiBlock-v1.0.0-unsigned.aab) ve [imzasız evrensel APK](../build/ads-production/LumiBlock-v1.0.0-from-bundle.apk) hazırlandı. Üretim paket kimliği, sürüm kodu 1, gerçek birim ve uygulama kimlikleri, üretim rıza kipi, hedef API 36 ve ARM64 16 KB doğrulandı. Canlı reklam teslimi denenmedi.
- [Play Console reklamlı sürüm beyanları](../release/google-play/compliance/ads/PLAY_CONSOLE_ADS_TR.md) güncel. Nihai imza, cihazdaki rıza tercihleri ve ödüllü reklam tamamlama/erken kapatma sonuçlarının doğrulanmasına bağlı. AdMob hesabının onaylanması buna önkoşul olarak kullanılmaz.
