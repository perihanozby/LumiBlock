# LumiBlock AAB yükleme kılavuzu

1. Play Console’da LumiBlock’u seçin. Kontrol panelinde bekleyen hesap ve uygulama görevlerini açın. İlk yükleme için paket `com.asteriagod.lumiblock`, sürüm `1.0.0`, kod `1`.
2. **Mağazada büyüme → Mağaza varlığı → Ana mağaza girişi** üzerinden EN-US ve TR-TR metinlerini, 512×512 ikonu, özellik grafiğini ve gerçek oyun ekranlarını ekleyin. Destek adresini, ücretsiz dağıtımı, ülkeleri ve Oyun → Bulmaca kategorisini ayarlayın.
   **Mağazada büyüme → Mağaza varlığı → Mağaza ayarları → Mağaza girişi iletişim bilgileri** bölümündeki **Web sitesi** alanına `https://perihanozby.github.io/` girin. Gizlilik beyanında `https://perihanozby.github.io/lumiblock-privacy/` adresini kullanın. Play mağazasında **Uygulama desteği** bölümünden geliştirici sitesinin göründüğünü doğrulayın. [Google AdMob mağaza bağlantısı](https://support.google.com/admob/answer/9675354)
3. **İzle ve iyileştir → Politika ve programlar → Uygulama içeriği** bölümünde gizlilik politikası URL’sini, erişim, reklam, içerik derecelendirmesi, hedef kitle ve veri güvenliği beyanlarını tamamlayın. Gizlilik ekranındaki doğrulanmış [politika adresini](https://perihanozby.github.io/lumiblock-privacy/) aynı alana girin.
4. **Test ve yayın → Test → Dahili test** veya hesabın gerektirdiği kanalı açın. Kapalı testte **Kanalı yönet** veya **Kanal oluştur** seçeneğini kullanın. **Yeni sürüm oluştur** düğmesine basın. İlk sürümde Play App Signing adımlarını izleyin.
5. **Uygulama paketleri → Yükle** üzerinden doğrulanmış `LumiBlock-v1.0.0-release.aab` dosyasını seçin. Yerelleştirilmiş sürüm notlarını girin. **İleri** ile hata ve uyarıları değerlendirin. Paket, sürüm kodu ve cihaz kapsamını **App bundle explorer** üzerinden kontrol edin.
6. Test kanalında testçi listesini ve katılım bağlantısını kullanın. Play ön lansman raporunu ve gerçek cihaz testlerini değerlendirin. Panel üretim erişimi istiyorsa kapalı test koşulunu tamamladıktan sonra panelden erişime başvurun.
7. Üretim erişimi açıldığında **Test ve yayın → Üretim → Yeni sürüm oluştur** yolunu izleyin. Önceden yüklenmiş doğrulanmış AAB’yi **Kitaplıktan ekle** ile seçebilirsiniz. Yayın özeti ve ülkeleri kontrol edin, ardından **Yayın özeti** sayfasından değişiklikleri incelemeye gönderin. Yönetilen yayın açıksa onaydan sonra yayın işlemini ayrıca tamamlayın.
8. Hesabın bildirimlerinde hareketsizlik uyarısının tarihini ve istenen adımları ayrı olarak izleyin. Hesaba özel uyarı durumunu Play Console’da doğrulayın.

| Kanal | Kapsam |
|---|---|
| Dahili test | Hızlı doğrulama, en fazla 100 seçili testçi. |
| Kapalı test | Seçilen testçiler. Uygun yeni kişisel hesaplarda üretim erişimi için 12 testçi ve 14 kesintisiz gün. |
| Açık test | Uygun uygulamalarda Play mağazasından herkese açık katılım. |
| Üretim | Seçili bölgelerde genel dağıtım ve Google incelemesi. |

[Resmi sürüm adımları](https://support.google.com/googleplay/android-developer/answer/9859348) · [Hesap test şartları](https://support.google.com/googleplay/android-developer/answer/14151465) · [Hareketsiz hesaplar](https://support.google.com/googleplay/android-developer/answer/11605267)
