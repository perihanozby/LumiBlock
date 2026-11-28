package com.asteriagod.ads;

import android.app.Activity;
import com.google.android.ump.ConsentRequestParameters;
import android.util.Log;
import com.google.android.ump.ConsentDebugSettings;

final class ConsentBuild {
    static ConsentRequestParameters parameters(Activity activity) {
        ConsentRequestParameters.Builder builder = new ConsentRequestParameters.Builder();
        String mode = LumiAds.id(activity, "CONSENT_MODE");
        if (("consent-eea".equals(mode) || "consent-us".equals(mode))
                && LumiAds.id(activity, "REWARDED").equals("ca-app-pub-3940256099942544/5224354917")
                && LumiAds.id(activity, "INTERSTITIAL").equals("ca-app-pub-3940256099942544/1033173712")) {
            int geography = "consent-eea".equals(mode)
                ? ConsentDebugSettings.DebugGeography.DEBUG_GEOGRAPHY_EEA
                : ConsentDebugSettings.DebugGeography.DEBUG_GEOGRAPHY_REGULATED_US_STATE;
            builder.setConsentDebugSettings(new ConsentDebugSettings.Builder(activity)
                .setForceTesting(true).setDebugGeography(geography).build());
        }
        return builder.build();
    }

    static void event(Activity activity, String event) {
        if (activity != null && LumiAds.id(activity, "CONSENT_MODE").startsWith("consent-")) {
            Log.i("LumiAdsQA", event);
        }
    }

}
