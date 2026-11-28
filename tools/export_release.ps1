param([string]$Staging = "build", [string]$Evidence = "release-aab-export")

. "$PSScriptRoot/environment.ps1"

$stagingPath = Join-Path $ProjectRoot $Staging
New-Item -ItemType Directory -Force -Path $stagingPath | Out-Null
$apk = Join-Path $stagingPath 'LumiBlock-v1.0.0-from-bundle.apk'
$aab = Join-Path $stagingPath 'LumiBlock-v1.0.0-unsigned.aab'
$apkSet = Join-Path $stagingPath 'LumiBlock-v1.0.0-universal-check.apks'
$bundletool = Join-Path $ProjectRoot '.runtime/bundletool.jar'
if (-not (Test-Path -LiteralPath $bundletool -PathType Leaf)) { throw 'bundletool jar missing' }

$releaseSdk = Join-Path $ProjectRoot '.runtime/release-sdk'
foreach ($required in @('platforms/android-36/android.jar','build-tools/36.1.0/aapt2.exe','platform-tools/adb.exe')) {
    if (-not (Test-Path -LiteralPath (Join-Path $releaseSdk $required))) { throw "Release SDK missing $required" }
}
$env:ANDROID_HOME = $releaseSdk
$env:ANDROID_SDK_ROOT = $releaseSdk
Remove-Item Env:ANDROID_SDK_HOME -ErrorAction SilentlyContinue
$env:GRADLE_USER_HOME = Join-Path $ProjectRoot '.runtime/release-gradle'
$editorSettings = Join-Path $env:APPDATA 'Godot/editor_settings-4.7.tres'
$previous = [IO.File]::ReadAllText($editorSettings)
$pattern = '(?m)^export/android/android_sdk_path = ".*"$'
$previousSdk = [regex]::Match($previous, $pattern)
if (-not $previousSdk.Success) { throw 'Android SDK editor setting missing' }
try {
    $sdkPath = $releaseSdk.Replace('\','/')
    [IO.File]::WriteAllText($editorSettings, ($previous -replace $pattern, ('export/android/android_sdk_path = "' + $sdkPath + '"')))
    Invoke-GodotChecked -Arguments @('--headless','--path','.','--export-release','"Android Release"',$aab) -Evidence $Evidence
    if (-not (Test-Path -LiteralPath $aab -PathType Leaf)) { throw 'Unsigned AAB missing' }
} finally {
    $settingsNow = [IO.File]::ReadAllText($editorSettings)
    [IO.File]::WriteAllText($editorSettings, ($settingsNow -replace $pattern, $previousSdk.Value))
}


$ErrorActionPreference = 'Continue'
& "$env:JAVA_HOME/bin/java.exe" "-Duser.home=$env:USERPROFILE" "-Djava.io.tmpdir=$env:TEMP" -jar $bundletool build-apks "--bundle=$aab" "--output=$apkSet" --mode=universal "--aapt2=$releaseSdk/build-tools/36.1.0/aapt2.exe" --overwrite
if ($LASTEXITCODE -ne 0) { throw "bundletool build-apks exit $LASTEXITCODE" }
$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.IO.Compression.FileSystem
$archive = [IO.Compression.ZipFile]::OpenRead($apkSet)
try {
    $universal = $archive.GetEntry('universal.apk')
    if ($null -eq $universal) { throw 'Universal APK missing from archive' }
    [IO.Compression.ZipFileExtensions]::ExtractToFile($universal, $apk, $true)
} finally {
    $archive.Dispose()
}
