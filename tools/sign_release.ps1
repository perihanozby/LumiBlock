param([switch]$ApkOnly, [ValidateSet("build","build/ads-production","build/ads-production-candidate")][string]$Staging = "build")

$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath (Split-Path $PSScriptRoot -Parent)
$key = Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'LumiBlock\Signing\lumiblock-upload.p12'
$java = 'C:\Program Files\Eclipse Adoptium\jdk-17.0.21.9-hotspot'
$env:JAVA_HOME = $java
$android = 'C:\Android\Sdk\build-tools\36.0.0'
$apk = "$Staging/LumiBlock-v1.0.1-from-bundle.apk"
$aab = "$Staging/LumiBlock-v1.0.1-unsigned.aab"
$stagingApk = 'build/LumiBlock-v1.0.1-signed.apk'
$stagingAab = 'build/LumiBlock-v1.0.1-signed.aab'
$alignedApk = 'build/LumiBlock-v1.0.1-aligned.apk'
$output = 'release/google-play/builds'
$alias = 'lumiblock-upload'
try {
    foreach ($required in @($key, $apk)) {
        if (-not (Test-Path -LiteralPath $required -PathType Leaf)) { throw "Eksik dosya: $required" }
    }
    if (-not $ApkOnly -and -not (Test-Path -LiteralPath $aab -PathType Leaf)) {
        throw "Eksik dosya: $aab"
    }
    $secret = Read-Host 'Play yukleme anahtari parolasi' -AsSecureString
    $buffer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secret)
    try {
        $env:LUMIBLOCK_UPLOAD_PASSWORD = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($buffer)
        & "$android/zipalign.exe" -P 16 -f 4 $apk $alignedApk
        if ($LASTEXITCODE -ne 0) { throw "zipalign exit $LASTEXITCODE" }
        & "$android/apksigner.bat" sign --ks $key --ks-type PKCS12 --ks-key-alias $alias --ks-pass env:LUMIBLOCK_UPLOAD_PASSWORD --key-pass env:LUMIBLOCK_UPLOAD_PASSWORD --out $stagingApk $alignedApk
        if ($LASTEXITCODE -ne 0) { throw "apksigner sign exit $LASTEXITCODE" }
        if (-not $ApkOnly) {
            & "$java/bin/jarsigner.exe" -keystore $key -storetype PKCS12 -storepass:env LUMIBLOCK_UPLOAD_PASSWORD -sigalg SHA256withRSA -digestalg SHA-256 -signedjar $stagingAab $aab $alias
            if ($LASTEXITCODE -ne 0) { throw "jarsigner sign exit $LASTEXITCODE" }
        }
    } finally {
        Remove-Item Env:LUMIBLOCK_UPLOAD_PASSWORD -ErrorAction SilentlyContinue
        [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($buffer)
        $secret.Dispose()
    }
    & "$android/apksigner.bat" verify --verbose --print-certs $stagingApk
    if ($LASTEXITCODE -ne 0) { throw "apksigner verify exit $LASTEXITCODE" }
    if (-not $ApkOnly) {
        & "$java/bin/jarsigner.exe" -verify $stagingAab
        if ($LASTEXITCODE -ne 0) { throw "jarsigner verify exit $LASTEXITCODE" }
        Copy-Item -LiteralPath $stagingAab -Destination "$output/LumiBlock-v1.0.1-release.aab"
    }
    Copy-Item -LiteralPath $stagingApk -Destination "$output/LumiBlock-v1.0.1-release.apk"
    Get-ChildItem -LiteralPath $output -File | Where-Object Extension -in '.aab','.apk' |
        Get-FileHash -Algorithm SHA256 | ForEach-Object { "$($_.Hash.ToLowerInvariant())  $(Split-Path $_.Path -Leaf)" } |
        Set-Content -LiteralPath "$output/SHA256SUMS.txt" -Encoding ASCII
    Write-Host 'Imzalama tamamlandi.'
} catch {
    Write-Host $_.Exception.Message
}
Read-Host 'Pencereyi kapatmak icin Enter'
