param([ValidateSet('test','consent-eea','consent-us','production')][string]$Mode = 'test', [switch]$Candidate)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
Set-Location -LiteralPath $root
$units = Get-Content -Raw integrations/android-ads/ad-units.json | ConvertFrom-Json
$selected = if ($Mode -eq 'production') { $units.production } else { $units.test }
$testPublisher = 'ca-app-pub-3940256099942544'
$env:LUMIBLOCK_AD_APP_OPEN = $selected.app_open
$env:LUMIBLOCK_AD_BANNER = $selected.banner
if ($Mode -ne 'production') {
    if ($Mode -eq 'test') { $env:LUMIBLOCK_AD_APP = $units.test.app }
    elseif ($env:LUMIBLOCK_AD_APP -notmatch '^ca-app-pub-\d{16}~\d{10}$' -or $env:LUMIBLOCK_AD_APP.StartsWith($testPublisher)) {
        throw 'Consent testing needs the configured AdMob application ID.'
    }
    $env:LUMIBLOCK_AD_REWARDED = $units.test.rewarded
    $env:LUMIBLOCK_AD_INTERSTITIAL = $units.test.interstitial
} else {
    $env:LUMIBLOCK_AD_APP = $units.production.app
    $env:LUMIBLOCK_AD_REWARDED = $units.production.rewarded
    $env:LUMIBLOCK_AD_INTERSTITIAL = $units.production.interstitial
    $allUnits = @($selected.rewarded,$selected.interstitial,$selected.app_open,$selected.banner)
    if (@($allUnits | Sort-Object -Unique).Count -ne 4) { throw 'Four distinct production units required.' }
    if ($env:LUMIBLOCK_AD_AUDIENCE -ne 'confirmed-mixed' -or (-not $Candidate -and $env:LUMIBLOCK_AD_CONSOLE_READY -ne 'yes')) {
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
    if (@($allUnits | Where-Object { $_ -notmatch $unitPattern }).Count -ne 0) { throw 'Every production unit ID must belong to the configured publisher.' }
}
$env:LUMIBLOCK_AD_BUILD = $Mode
$staging = if ($Mode -eq 'production' -and $Candidate) { 'build/ads-production-candidate' } else { "build/ads-$Mode" }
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
