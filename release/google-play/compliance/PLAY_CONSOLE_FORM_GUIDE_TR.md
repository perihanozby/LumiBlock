# Google Play Console form kılavuzu

Bu tablodaki reklamsız sürüm beyanları mevcut imzalı pakete aittir. AdMob içeren sürüm için reklam, hedef kitle, SDK veri güvenliği, rıza ve app-ads.txt adımlarını [reklamlı sürüm kılavuzundan](../../../docs/ADMOB_RELEASE_TR.md) izleyin.


| Form | Öneri ve teknik dayanak | Geliştirici doğrulaması |
|---|---|---|
| Gizlilik politikası | [Yayımlanan EN/TR politikasını](https://perihanozby.github.io/lumiblock-privacy/) Konsol alanına ekleyin. Aynı adres Ayarlar → Gizlilik bölümünde bulunur. | URL’yi girdikten sonra Konsol formunu kaydedin. |
| Oturum açma / uygulama erişimi | Tüm işlevlere erişilebilir. Klasik ve Günlük Görev yerel olarak çalışır. | Son dağıtım paketinde oturum veya bölge kısıtı olmadığını doğrulayın. |
| Reklam beyanı | Reklam yok. Kaynak ve Android bağımlılıklarında reklam SDK’sı yok. | Yüklenen sürümde reklam veya promosyon entegrasyonunun değişmediğini doğrulayın. |
| İçerik derecelendirmesi | IARC oyun anketinde gerçek içerik üzerinden ilerleyin. Kaynakta soyut bloklar, yerel skorlar ve ayarlar var. | Anketi son paket ve varlıklarla karşılaştırın. Derecelendirmeyi IARC verir. |
| Hedef kitle | Gerçek tasarım ve pazarlama hedefini seçin. Çocuklar hedefleniyorsa Families gereksinimlerini inceleyin. | Yaş grupları ve pazarlama kararı. |
| Veri güvenliği | İncelenen uygulama davranışı için toplama ve paylaşım yok taslağı. Kayıtlar uygulamaya özel yerel depoda. | Son manifesti, yayımlanan paketi ve tüm SDK’ları karşılaştırın. |
| Resmi kurum uygulamaları | Oyun kodunda resmi kurum işlevi yok. | Sahipliği ve resmi bağlantıları geliştirici doğrular. |
| Finans özellikleri | Oyun kodunda ödeme, finans veya parasal ödül akışı yok. | Nihai iş modelini doğrulayın. |
| Sağlık beyanı | Sağlık işlevi ve sağlık verisi işleme yok. | Nihai mağaza iddialarının da buna uyduğunu doğrulayın. |
| Tüccar durumu | Hesabın gerçek hukuki durumuna göre doldurun. | Geliştirici veya hukuk danışmanı karar verir. |
| Kategori | Oyun → Bulmaca. Temel etkileşim blok yerleştirme ve çizgi temizlemedir. | Konsoldaki etiketleri ve ücretsiz dağıtımı seçin. |
| İletişim | İzlenen destek e-postasını girin. | Adresin çalıştığını ve gösterime uygun olduğunu doğrulayın. |
| Mağaza girişi | EN-US ve TR-TR dosyalarını ve doğrulanan görselleri ekleyin. | Marka, bölgeler ve yerelleştirmeleri onaylayın. |
| Test kanalları | Dahili testle başlayın, panel gerekiyorsa kapalı testi tamamlayın. | Hesaba özel üretim erişimini, testçileri ve Play ön lansman raporunu kontrol edin. |
| Üretim sürümü | İmzalı AAB, test sonuçları ve formlar tamamlanınca üretime gönderin. | Dağıtım bölgeleri, inceleme ve yayın işlemleri hesap sahibine aittir. |

[Uygulama içeriği](https://support.google.com/googleplay/android-developer/answer/9859455) · [Veri güvenliği](https://support.google.com/googleplay/android-developer/answer/10787469) · [Families](https://support.google.com/googleplay/android-developer/answer/9893335)
