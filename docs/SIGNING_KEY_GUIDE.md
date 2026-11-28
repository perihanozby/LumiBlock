# Play yükleme anahtarı

- Dosya konumu — `%LOCALAPPDATA%/LumiBlock/Signing/lumiblock-upload.p12`
- Takma ad — `lumiblock-upload`
- Anahtar — PKCS#12, RSA 4096, SHA-256 ve 10.000 gün sertifika geçerliliği.
- Yerel üretim — `tools/create_upload_key.ps1` kullanıcıdan gizli keytool isteminde parola alır ve mevcut dosyayı korur.
- Yerel imzalama — `tools/sign_release.ps1` kullanıcıdan güvenli parola isteminde parola alır. İmzalama ve doğrulamadan sonra APK ve AAB çıktılarını yayın dizinine kopyalar. `-ApkOnly` yalnızca APK üretir.

Dışa aktarma sırası `tools/export_release.ps1`, `tools/sign_release.ps1` ve `python -B tools/verify_release.py`. İlk komut Godot AAB’sini oluşturur ve bundletool ile evrensel test APK’sını çıkarır. Play dağıtım paketine geçişte yerel test APK’sı ile Google’ın dağıttığı APK’nın sertifikaları farklı olabilir. Android sürüm güncellemesi için imzalar eşleşmelidir.

Şifreli iki bağımsız yedekte anahtar dosyasını ve takma adı saklayın. Parolayı güvenli parola yöneticisinde ayrı saklayın. Yedeklerin erişimini sınırlayın ve geri okunabildiğini doğrulayın.

Yükleme anahtarı gelecekte Play’e gönderilen AAB’leri imzalar. Play App Signing ise kullanıcılara dağıtılan APK’ları Google’ın tuttuğu uygulama imzalama anahtarıyla imzalar. Yükleme anahtarı kaybolursa geliştirici hesabından sıfırlama talep edilebilir. Güncellemelerde kayıtlı paket kimliği ve artan sürüm kodu kullanılır. [Play App Signing](https://support.google.com/googleplay/android-developer/answer/9842756)
