"""Validate LumiBlock production Android artifacts and write release evidence."""
from pathlib import Path
import argparse
import hashlib
import json
import os
import re
import struct
import subprocess
from xml.etree import ElementTree
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
EVIDENCE = ROOT / "build/evidence"
BUILD = ROOT / "release/google-play/builds"
ANDROID = Path("C:/Android/Sdk/build-tools/36.0.0")
JAVA = Path("C:/Program Files/Eclipse Adoptium/jdk-17.0.21.9-hotspot")
ANDROID_NS = "{http://schemas.android.com/apk/res/android}"
PACKAGE = "com.asteriagod.lumiblock"
ARTIFACT = "LumiBlock-v1.0.0-release"
DENIED = ("tests/", "tools/", "docs/", "design/", "_archive/", "release/", "build/", "android/", ".runtime/")


def run(name, *args):
    result = subprocess.run(args, cwd=ROOT, capture_output=True, text=True, encoding="utf-8",
                            errors="replace", env=dict(os.environ, JAVA_HOME=str(JAVA)))
    output = result.stdout + result.stderr
    (EVIDENCE / f"release-verify-{name}.txt").write_text(output, encoding="utf-8")
    print(f"{name}: exit {result.returncode}")
    result.check_returncode()
    return output


def audit_zip(path, prefix):
    with ZipFile(path) as archive:
        assert archive.testzip() is None
        names = archive.namelist()
        asset_roots = ("base/assets/", "assetPackInstallTime/assets/") if prefix else ("assets/",)
        for name in names:
            assert not any(name.startswith(asset_root + part)
                           for asset_root in asset_roots for part in DENIED), name
            assert not name.endswith((".p12", ".pfx", ".jks", ".keystore")), name
        assert any(asset_root + "assets/fonts/manifest.json" in names for asset_root in asset_roots)
        privacy_url = re.search(r'^config/privacy_policy_url="([^"]*)"$',
                                (ROOT / "project.godot").read_text(encoding="utf-8"), re.MULTILINE)
        if privacy_url and (url := privacy_url[1]):
            settings = [asset_root + "project.binary" for asset_root in asset_roots
                        if asset_root + "project.binary" in names]
            assert len(settings) == 1 and url.encode("utf-8") in archive.read(settings[0]), path
        libraries = {}
        for name in names:
            if not name.startswith(prefix + "lib/") or not name.endswith(".so"):
                continue
            assert name.startswith(prefix + "lib/arm64-v8a/"), name
            data = archive.read(name)
            assert data[:6] == b"\x7fELF\x02\x01", name
            header = struct.unpack_from("<16sHHIQQQIHHHHHH", data)
            assert header[2] == 183, name
            segments = []
            for index in range(header[10]):
                segment = struct.unpack_from("<IIQQQQQQ", data, header[5] + index * header[9])
                if segment[0] == 1:
                    assert segment[7] >= 16384 and (segment[2] - segment[3]) % 16384 == 0, name
                    segments.append(segment[7])
            assert segments, name
            libraries[name] = segments
        assert libraries, path
    with path.open("rb") as artifact:
        digest = hashlib.file_digest(artifact, "sha256").hexdigest()
    return {"bytes": path.stat().st_size, "sha256": digest, "library_segment_alignments": libraries}


def verify_apk(path, ads=False):
    metadata = run("apk-badging", ANDROID / "aapt.exe", "dump", "badging", path)
    for field in (f"name='{PACKAGE}'", "versionCode='1'", "versionName='1.0.0'",
                  "sdkVersion:'24'", "targetSdkVersion:'36'", "native-code: 'arm64-v8a'"):
        assert field in metadata, field
    assert "application-debuggable" not in metadata
    permissions = run("apk-permissions", ANDROID / "aapt.exe", "dump", "permissions", path)
    verify_permissions(set(re.findall(r"uses-permission(?:-sdk-\d+)?: name='([^']+)'", permissions)), ads)
    manifest = run("apk-manifest", ANDROID / "aapt.exe", "dump", "xmltree", path, "AndroidManifest.xml")
    assert re.search(r"android:allowBackup[^=]*=\(type 0x12\)0x0\b", manifest)
    authorities = re.findall(r'android:authorities[^=]*="([^"]+)"', manifest)
    assert len(authorities) == len(set(authorities)), authorities
    run("apk-alignment", ANDROID / "zipalign.exe", "-c", "-P", "16", "4", path)
    signature = run("apk-signature", ANDROID / "apksigner.bat", "verify", "--verbose", "--print-certs", path)
    assert "Verified using v2 scheme (APK Signature Scheme v2): true" in signature
    facts = audit_zip(path, "")
    facts["signer_sha256"] = re.search(r"certificate SHA-256 digest:\s*([0-9a-fA-F]+)", signature)[1].lower()
    return facts


def verify_aab(path, ads=False):
    java = (JAVA / "bin/java.exe", "-jar", ROOT / ".runtime/bundletool.jar")
    run("bundletool-validate", *java, "validate", f"--bundle={path}")
    config = run("bundletool-config", *java, "dump", "config", f"--bundle={path}")
    assert "PAGE_ALIGNMENT_16K" in config
    xml = run("aab-manifest", *java, "dump", "manifest", "--module=base", f"--bundle={path}")
    manifest = ElementTree.fromstring(xml)
    assert manifest.get("package") == PACKAGE
    assert manifest.get(ANDROID_NS + "versionName") == "1.0.0"
    assert manifest.get(ANDROID_NS + "versionCode") == "1"
    sdk = manifest.find("uses-sdk")
    assert sdk.get(ANDROID_NS + "minSdkVersion") == "24"
    assert sdk.get(ANDROID_NS + "targetSdkVersion") == "36"
    app = manifest.find("application")
    assert app.get(ANDROID_NS + "debuggable", "false") == "false"
    assert app.get(ANDROID_NS + "allowBackup") == "false"
    verify_permissions({perm.get(ANDROID_NS + "name") for perm in manifest.findall("uses-permission")}, ads)
    if ads:
        providers = {provider.get(ANDROID_NS + "name") for provider in app.findall("provider")}
        assert "com.google.android.gms.ads.MobileAdsInitProvider" not in providers
        metadata = {node.get(ANDROID_NS + "name"): node.get(ANDROID_NS + "value") for node in app.findall("meta-data")}
        assert metadata.get("org.godotengine.plugin.v2.LumiAds") == "com.asteriagod.ads.LumiAds"
        assert metadata.get("com.asteriagod.ads.CONSENT_MODE") == "production"
        keys = ("com.google.android.gms.ads.APPLICATION_ID", "com.asteriagod.ads.REWARDED", "com.asteriagod.ads.INTERSTITIAL")
        variables = ("LUMIBLOCK_AD_APP", "LUMIBLOCK_AD_REWARDED", "LUMIBLOCK_AD_INTERSTITIAL")
        for key, variable in zip(keys, variables):
            expected = os.environ.get(variable)
            assert expected and metadata.get(key) == expected and not expected.startswith("ca-app-pub-3940256099942544"), variable
    authorities = [provider.get(ANDROID_NS + "authorities") for provider in app.findall("provider")]
    assert None not in authorities and len(authorities) == len(set(authorities)), authorities
    launchers = 0
    for component in app:
        if component.get(ANDROID_NS + "exported") != "true":
            continue
        if component.tag == "activity-alias":
            categories = {node.get(ANDROID_NS + "name") for node in component.findall("intent-filter/category")}
            assert "android.intent.category.LAUNCHER" in categories, categories
            launchers += 1
        else:
            protected = {
                ("receiver", "androidx.profileinstaller.ProfileInstallReceiver"): "android.permission.DUMP",
            }
            if ads:
                protected.update({
                    ("receiver", "androidx.work.impl.diagnostics.DiagnosticsReceiver"): "android.permission.DUMP",
                    ("service", "androidx.work.impl.background.systemjob.SystemJobService"): "android.permission.BIND_JOB_SERVICE",
                })
            key = (component.tag, component.get(ANDROID_NS + "name"))
            assert key in protected and component.get(ANDROID_NS + "permission") == protected[key], key
    assert launchers == 1
    pack_xml = run("aab-asset-pack", *java, "dump", "manifest", "--module=assetPackInstallTime", f"--bundle={path}")
    pack_manifest = ElementTree.fromstring(pack_xml)
    assert pack_manifest.find(".//{http://schemas.android.com/apk/distribution}install-time") is not None
    signature = run("aab-signature", JAVA / "bin/jarsigner.exe", "-J-Duser.language=en", "-verify", "-verbose", path)
    assert "jar verified." in signature.lower()
    assert "unsigned entries" not in signature.lower()
    certificate = run("aab-certificate", JAVA / "bin/keytool.exe", "-J-Duser.language=en", "-printcert", "-jarfile", path)
    facts = audit_zip(path, "base/")
    facts["signer_sha256"] = re.search(r"SHA256:\s*([0-9A-Fa-f:]+)", certificate)[1].replace(":", "").lower()
    return facts


def verify_production_ad_code(path, prefix):
    forbidden = (
        b"ca-app-pub-3940256099942544",
        b"5224354917", b"1033173712", b"3347511713",
        b"LumiAdsQA", b"consent-eea", b"consent-us",
    )
    with ZipFile(path) as artifact:
        dex = [name for name in artifact.namelist()
               if re.fullmatch(prefix + r"classes(?:[0-9]+)?\.dex", name)]
        assert dex, path
        for name in dex:
            data = artifact.read(name)
            for marker in forbidden:
                assert marker not in data, (path, name, marker)
    print(f"{path.name}: application test markers absent in DEX")


def verify_permissions(permissions, ads):
    if not ads:
        assert permissions == {"android.permission.VIBRATE"}, permissions
        return
    assert {"android.permission.VIBRATE", "android.permission.INTERNET"} <= permissions
    assert "com.google.android.gms.permission.AD_ID" not in permissions
    assert not any(permission.startswith("android.permission.ACCESS_ADSERVICES_") for permission in permissions)
    assert not permissions.intersection({"android.permission.ACCESS_FINE_LOCATION", "android.permission.READ_CONTACTS",
                                         "android.permission.RECORD_AUDIO", "android.permission.CAMERA"}), permissions


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--apk-only", action="store_true")
    parser.add_argument("--ads", action="store_true")
    args = parser.parse_args()
    EVIDENCE.mkdir(parents=True, exist_ok=True)
    apk = BUILD / (ARTIFACT + ".apk")
    aab = BUILD / (ARTIFACT + ".aab")
    if args.ads:
        verify_production_ad_code(apk, "")
        if not args.apk_only:
            verify_production_ad_code(aab, "base/dex/")
    facts = {"apk": verify_apk(apk, args.ads)}
    if not args.apk_only:
        facts["aab"] = verify_aab(aab, args.ads)
        assert facts["apk"]["signer_sha256"] == facts["aab"]["signer_sha256"]
    report = json.dumps(facts, indent=2)
    (EVIDENCE / "release-verified.json").write_text(report + "\n", encoding="utf-8")
    print(report)


if __name__ == "__main__":
    main()
