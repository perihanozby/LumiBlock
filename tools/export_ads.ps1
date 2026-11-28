param([ValidateSet('test','consent-eea','consent-us','production')][string]$Mode = 'test')
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
Set-Location -LiteralPath $root
$testPublisher = 'ca-app-pub-3940256099942544'
if ($Mode -ne 'production') {
    if ($Mode -eq 'test') { $env:LUMIBLOCK_AD_APP = "$testPublisher~3347511713" }
    elseif ($env:LUMIBLOCK_AD_APP -notmatch '^ca-app-pub-\d{16}~\d{10}$' -or $env:LUMIBLOCK_AD_APP.StartsWith($testPublisher)) {
        throw 'Consent testing needs the configured AdMob application ID.'
    }
    $env:LUMIBLOCK_AD_REWARDED = "$testPublisher/5224354917"
    $env:LUMIBLOCK_AD_INTERSTITIAL = "$testPublisher/1033173712"
} else {
    if ($env:LUMIBLOCK_AD_AUDIENCE -ne 'confirmed-mixed' -or $env:LUMIBLOCK_AD_CONSOLE_READY -ne 'yes') {
        throw 'Production requires confirmed mixed audience, published ad privacy disclosure and configured AdMob UMP messages.'
    }
    $maximum = 0
    if (-not [int]::TryParse($env:LUMIBLOCK_PLAY_MAX_VERSION_CODE, [ref]$maximum) -or $maximum -lt 0) {
        throw 'Confirm the highest Play version code. Use 0 only if no bundle was uploaded.'
    }
    $releasePreset = ((Get-Content -Raw export_presets.cfg) -split '\[preset\.1\]',2)[-1]
    $productionCode = [regex]::Match($releasePreset, '(?m)^version/code=(\d+)')
    if (-not $productionCode.Success -or [int]$productionCode.Groups[1].Value -le $maximum) {
        throw 'The Android Release code must be greater than the highest uploaded Play version.'
    }
    $app = [regex]::Match($env:LUMIBLOCK_AD_APP, '^ca-app-pub-(\d{16})~\d{10}$')
    if (-not $app.Success -or $env:LUMIBLOCK_AD_APP.StartsWith($testPublisher)) { throw 'Production AdMob App ID required.' }
    $unitPattern = '^ca-app-pub-' + $app.Groups[1].Value + '/\d{10}$'
    if ($env:LUMIBLOCK_AD_REWARDED -notmatch $unitPattern -or $env:LUMIBLOCK_AD_INTERSTITIAL -notmatch $unitPattern -or
        $env:LUMIBLOCK_AD_REWARDED -eq $env:LUMIBLOCK_AD_INTERSTITIAL) { throw 'Two distinct production AdMob unit IDs required.' }
}
$env:LUMIBLOCK_AD_BUILD = $Mode
$staging = "build/ads-$Mode"
$gradle = Join-Path $root 'android/build/build.gradle'
$manifest = Join-Path $root 'android/build/src/main/AndroidManifest.xml'
$originalGradle = [IO.File]::ReadAllText($gradle)
$originalManifest = [IO.File]::ReadAllText($manifest)
$properties = Join-Path $root 'android/build/gradle.properties'
$originalProperties = [IO.File]::ReadAllText($properties)
$permissions = Get-Content -Raw integrations/android-ads/permissions.xml.inc
$application = Get-Content -Raw integrations/android-ads/application.xml.inc
try {
    [IO.File]::WriteAllText($gradle, $originalGradle + "`napply from: '../../integrations/android-ads/build.gradle'`n")
    $modified = $originalManifest.Replace('<supports-screens', "$permissions`n    <supports-screens")
    $modified = $modified.Replace('</application>', "$application`n    </application>")
    [IO.File]::WriteAllText($manifest, $modified)
    [IO.File]::WriteAllText($properties, $originalProperties.Replace('android.enableJetifier=true','android.enableJetifier=false'))
    & "$PSScriptRoot/export_release.ps1" -Staging $staging -Evidence "ads-$Mode-aab"
} finally {
    [IO.File]::WriteAllText($gradle, $originalGradle)
    [IO.File]::WriteAllText($manifest, $originalManifest)
    [IO.File]::WriteAllText($properties, $originalProperties)
}
