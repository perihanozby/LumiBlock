$ErrorActionPreference = 'Stop'
$keytool = 'C:\Program Files\Eclipse Adoptium\jdk-17.0.21.9-hotspot\bin\keytool.exe'
$keyDirectory = Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'LumiBlock\Signing'
$keyFile = Join-Path $keyDirectory 'lumiblock-upload.p12'
try {
    New-Item -ItemType Directory -Force -Path $keyDirectory | Out-Null
    if (Test-Path -LiteralPath $keyFile) { throw "Mevcut anahtar korunuyor: $keyFile" }
    Write-Host "LumiBlock yukleme anahtari. Guclu parolayi bu pencerede girin."
    & $keytool -genkeypair -keystore $keyFile -storetype PKCS12 -alias lumiblock-upload -keyalg RSA -keysize 4096 -sigalg SHA256withRSA -validity 10000 -dname 'CN=LumiBlock Upload'
    if ($LASTEXITCODE -ne 0) { throw "keytool exit $LASTEXITCODE" }
    Write-Host "Anahtar olusturuldu: $keyFile"
} catch {
    Write-Host $_.Exception.Message
}
Read-Host 'Pencereyi kapatmak icin Enter'
