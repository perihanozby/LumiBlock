"""Verify the isolated AdMob test build without making ad requests."""
import argparse
import json
import os
from pathlib import Path
from xml.etree import ElementTree as ET

from verify_release import ANDROID, ANDROID_NS, EVIDENCE, JAVA, ROOT, audit_zip, run

TEST_ID = "ca-app-pub-3940256099942544"
EXPECTED = {
    "com.google.android.gms.ads.APPLICATION_ID": TEST_ID + "~3347511713",
    "com.asteriagod.ads.REWARDED": TEST_ID + "/5224354917",
    "com.asteriagod.ads.INTERSTITIAL": TEST_ID + "/1033173712",
    "com.asteriagod.ads.APP_OPEN": TEST_ID + "/9257395921",
    "com.asteriagod.ads.BANNER": TEST_ID + "/9214589741",
    "org.godotengine.plugin.v2.LumiAds": "com.asteriagod.ads.LumiAds",
}

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--mode", choices=("test","consent-eea","consent-us"), default="test")
    mode = parser.parse_args().mode
    directory = ROOT / ("build/ads-" + mode)
    suffix = {"test":"adsqa2","consent-eea":"umpeea101","consent-us":"umpus"}[mode]
    package = "com.asteriagod.lumiblock." + suffix
    expected = dict(EXPECTED)
    if mode != "test":
        expected["com.google.android.gms.ads.APPLICATION_ID"] = os.environ["LUMIBLOCK_AD_APP"]
    expected["com.asteriagod.ads.CONSENT_MODE"] = mode
    aab = directory / "LumiBlock-v1.0.1-unsigned.aab"
    apk = directory / "LumiBlock-v1.0.1-from-bundle.apk"
    java = (JAVA / "bin/java.exe", "-jar", ROOT / ".runtime/bundletool.jar")
    run("ads-test-bundle", *java, "validate", f"--bundle={aab}")
    config = run("ads-test-config", *java, "dump", "config", f"--bundle={aab}")
    assert "PAGE_ALIGNMENT_16K" in config
    text = run("ads-test-manifest", *java, "dump", "manifest", "--module=base", f"--bundle={aab}")
    manifest = ET.fromstring(text)
    assert manifest.get("package") == package
    sdk = manifest.find("uses-sdk")
    assert sdk.get(ANDROID_NS+"minSdkVersion") == "24"
    assert sdk.get(ANDROID_NS+"targetSdkVersion") == "36"
    app = manifest.find("application")
    assert app.get(ANDROID_NS+"debuggable", "false") == "false"
    assert app.get(ANDROID_NS+"allowBackup") == "false"
    values = {entry.get(ANDROID_NS+"name"): entry.get(ANDROID_NS+"value") for entry in app.findall("meta-data")}
    assert all(values.get(key) == value for key, value in expected.items()), expected.keys()
    providers = {entry.get(ANDROID_NS+"name") for entry in app.findall("provider")}
    assert "com.google.android.gms.ads.MobileAdsInitProvider" not in providers
    permissions = {node.get(ANDROID_NS+"name") for node in manifest.findall("uses-permission")}
    assert {"android.permission.INTERNET","android.permission.VIBRATE"} <= permissions
    assert "com.google.android.gms.permission.AD_ID" not in permissions
    assert not any(permission.startswith("android.permission.ACCESS_ADSERVICES_") for permission in permissions)
    run("ads-test-apk-alignment", ANDROID / "zipalign.exe", "-c", "-P", "16", "4", apk)
    facts = {"aab":audit_zip(aab,"base/"),"apk":audit_zip(apk,""),"permissions":sorted(permissions)}
    report = json.dumps(facts,indent=2)
    (EVIDENCE/f"ads-{mode}-verified.json").write_text(report + "\n",encoding="utf-8")
    print(report)

if __name__ == "__main__":
    main()
