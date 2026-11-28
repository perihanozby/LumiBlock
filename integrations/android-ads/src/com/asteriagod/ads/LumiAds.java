package com.asteriagod.ads;

import android.app.Activity;
import android.content.pm.PackageManager;
import android.os.Bundle;
import android.os.SystemClock;

import com.google.android.gms.ads.AdError;
import com.google.android.gms.ads.AdRequest;
import com.google.android.gms.ads.FullScreenContentCallback;
import com.google.android.gms.ads.LoadAdError;
import com.google.android.gms.ads.MobileAds;
import com.google.android.gms.ads.RequestConfiguration;
import com.google.android.gms.ads.interstitial.InterstitialAd;
import com.google.android.gms.ads.interstitial.InterstitialAdLoadCallback;
import com.google.android.gms.ads.rewarded.RewardedAd;
import com.google.android.gms.ads.rewarded.RewardedAdLoadCallback;
import com.google.android.ump.ConsentInformation;
import com.google.android.ump.ConsentRequestParameters;
import com.google.android.ump.UserMessagingPlatform;

import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.SignalInfo;
import org.godotengine.godot.plugin.UsedByGodot;

import java.util.Arrays;
import java.util.HashSet;
import java.util.Set;

public final class LumiAds extends GodotPlugin {
    private static final long CACHE_MS = 55L * 60 * 1000;
    private static final long RETRY_MS = 60_000L;
    private static final SignalInfo STATE = new SignalInfo("stateChanged");
    private static final SignalInfo FINISHED = new SignalInfo("adFinished", String.class, Boolean.class);

    private volatile boolean safeMenu;
    private volatile boolean adult;
    private volatile boolean resumed;
    private volatile boolean formShowing;
    private volatile boolean privacyRequired;
    private volatile boolean allowed;
    private volatile RewardedAd reward;
    private volatile InterstitialAd interstitial;
    private volatile long rewardUntil;
    private volatile long interstitialUntil;

    private ConsentInformation consent;
    private boolean updating;
    private boolean consentUpdated;
    private boolean formPending;
    private boolean initializing;
    private boolean initialized;
    private boolean loadingReward;
    private boolean loadingInterstitial;
    private boolean adShowing;
    private long updateRetryAt;
    private long rewardRetryAt;
    private long interstitialRetryAt;
    private int consentGeneration;

    public LumiAds(Godot godot) { super(godot); }

    @Override public String getPluginName() { return "LumiAds"; }
    @Override public Set<SignalInfo> getPluginSignals() { return new HashSet<>(Arrays.asList(STATE, FINISHED)); }

    @Override public void onMainResume() {
        resumed = true;
        runOnUiThread(this::prepareAtMenu);
    }

    @Override public void onMainPause() { resumed = false; }

    @UsedByGodot public void setSafeMenu(boolean value) {
        safeMenu = value;
        if (value) runOnUiThread(this::prepareAtMenu);
    }

    @UsedByGodot public void setAdult(boolean value) {
        adult = value;
        if (value) runOnUiThread(this::prepareAtMenu);
    }

    @UsedByGodot public boolean formShowing() { return formShowing; }
    @UsedByGodot public boolean privacyRequired() { return privacyRequired; }

    @UsedByGodot public boolean ready(String kind) {
        if (!adult || !allowed || !resumed || formShowing) return false;
        long now = SystemClock.elapsedRealtime();
        if ("rewarded".equals(kind)) return reward != null && now < rewardUntil;
        return "interstitial".equals(kind) && interstitial != null && now < interstitialUntil;
    }

    @UsedByGodot public void openPrivacy() {
        runOnUiThread(() -> {
            Activity activity = getActivity();
            if (!adult || !safeMenu || !resumed || formShowing || adShowing || !privacyRequired || activity == null) {
                emitSignal(STATE);
                return;
            }
            formShowing = true;
            invalidateAds();
            UserMessagingPlatform.showPrivacyOptionsForm(activity, error -> {
                formShowing = false;
                updatePrivacyStatus();
                allowed = error == null && consent.canRequestAds();
                ConsentBuild.event(getActivity(), "Privacy choices closed: allowed=" + allowed + " error=" + (error == null ? 0 : error.getErrorCode()));
                emitSignal(STATE);
                if (allowed) initializeOrLoad(activity);
            });
        });
    }

    private void prepareAtMenu() {
        Activity activity = getActivity();
        if (!adult || !safeMenu || !resumed || activity == null || activity.isFinishing() || formShowing || adShowing) return;
        if (consent == null) consent = UserMessagingPlatform.getConsentInformation(activity);
        if (formPending) {
            formPending = false;
            formShowing = true;
            UserMessagingPlatform.loadAndShowConsentFormIfRequired(activity, error -> {
                formShowing = false;
                updatePrivacyStatus();
                allowed = error == null && consent.canRequestAds();
                ConsentBuild.event(getActivity(), "Consent form finished: allowed=" + allowed + " error=" + (error == null ? 0 : error.getErrorCode()));
                if (error != null) {
                    consentUpdated = false;
                    updateRetryAt = SystemClock.elapsedRealtime() + RETRY_MS;
                }
                emitSignal(STATE);
                if (allowed) initializeOrLoad(activity);
            });
        } else if (!consentUpdated && !updating && SystemClock.elapsedRealtime() >= updateRetryAt) {
            updating = true;
            consent.requestConsentInfoUpdate(activity, ConsentBuild.parameters(activity), () -> {
                updating = false;
                consentUpdated = true;
                formPending = true;
                updatePrivacyStatus();
                prepareAtMenu();
            }, error -> {
                ConsentBuild.event(getActivity(), "Consent update failed: " + error.getErrorCode());
                updating = false;
                updateRetryAt = SystemClock.elapsedRealtime() + RETRY_MS;
                // Fail closed on an unsuccessful refresh, even if UMP has cached consent.
                invalidateAds();
                updatePrivacyStatus();
                emitSignal(STATE);
            });
        } else if (allowed) {
            initializeOrLoad(activity);
        }
    }

    private void updatePrivacyStatus() {
        privacyRequired = consent.getPrivacyOptionsRequirementStatus()
            == ConsentInformation.PrivacyOptionsRequirementStatus.REQUIRED;
    }

    private void invalidateAds() {
        allowed = false;
        reward = null;
        interstitial = null;
        consentGeneration++;
    }

    private void initializeOrLoad(Activity activity) {
        if (!allowed || formShowing) return;
        if (initialized) {
            load(activity);
        } else if (!initializing) {
            initializing = true;
            MobileAds.setRequestConfiguration(new RequestConfiguration.Builder()
                .setMaxAdContentRating(RequestConfiguration.MAX_AD_CONTENT_RATING_G).build());
            MobileAds.initialize(activity, status -> runOnUiThread(() -> {
                initialized = true;
                initializing = false;
                if (allowed && !activity.isFinishing()) load(activity);
            }));
        }
    }

    private void load(Activity activity) {
        if (!adult || !allowed || consent == null || !consent.canRequestAds() || activity.isFinishing()) return;
        long now = SystemClock.elapsedRealtime();
        int generation = consentGeneration;
        if (!ready("rewarded") && !loadingReward && now >= rewardRetryAt) {
            loadingReward = true;
            RewardedAd.load(activity, id(activity, "REWARDED"), new AdRequest.Builder().build(), new RewardedAdLoadCallback() {
                @Override public void onAdLoaded(RewardedAd ad) {
                    loadingReward = false;
                    if (allowed && generation == consentGeneration) {
                        rewardUntil = SystemClock.elapsedRealtime() + CACHE_MS;
                        reward = ad;
                        emitSignal(STATE);
                    }
                }

                @Override public void onAdFailedToLoad(LoadAdError error) {
                    loadingReward = false;
                    rewardRetryAt = SystemClock.elapsedRealtime() + RETRY_MS;
                }
            });
        }
        if (!ready("interstitial") && !loadingInterstitial && now >= interstitialRetryAt) {
            loadingInterstitial = true;
            InterstitialAd.load(activity, id(activity, "INTERSTITIAL"), new AdRequest.Builder().build(), new InterstitialAdLoadCallback() {
                @Override public void onAdLoaded(InterstitialAd ad) {
                    loadingInterstitial = false;
                    if (allowed && generation == consentGeneration) {
                        interstitialUntil = SystemClock.elapsedRealtime() + CACHE_MS;
                        interstitial = ad;
                    }
                }

                @Override public void onAdFailedToLoad(LoadAdError error) {
                    loadingInterstitial = false;
                    interstitialRetryAt = SystemClock.elapsedRealtime() + RETRY_MS;
                }
            });
        }
    }

    static String id(Activity activity, String key) {
        try {
            Bundle metadata = activity.getPackageManager().getApplicationInfo(activity.getPackageName(),
                PackageManager.GET_META_DATA).metaData;
            return metadata.getString("com.asteriagod.ads." + key, "");
        } catch (PackageManager.NameNotFoundException error) {
            throw new IllegalStateException(error);
        }
    }

    @UsedByGodot public void showAd(String kind) {
        runOnUiThread(() -> {
            Activity activity = getActivity();
            boolean isReward = "rewarded".equals(kind);
            if (activity == null || activity.isFinishing() || !activity.hasWindowFocus()
                    || consent == null || !consent.canRequestAds() || adShowing || !ready(kind) || (!isReward && !safeMenu)) {
                emitSignal(FINISHED, kind, false);
                return;
            }
            adShowing = true;
            FullScreenContentCallback callbacks = new FullScreenContentCallback() {
                @Override public void onAdDismissedFullScreenContent() {
                    finish(kind, false);
                }
                @Override public void onAdFailedToShowFullScreenContent(AdError error) {
                    finish(kind, false);
                }
            };
            if (isReward) {
                RewardedAd ad = reward;
                reward = null;
                final boolean[] earned = {false};
                ad.setFullScreenContentCallback(new FullScreenContentCallback() {
                    @Override public void onAdDismissedFullScreenContent() {
                        finish(kind, earned[0]);
                    }
                    @Override public void onAdFailedToShowFullScreenContent(AdError error) {
                        finish(kind, false);
                    }
                });
                ad.show(activity, item -> {
                    earned[0] = true;
                    ConsentBuild.event(getActivity(), "Reward callback");
                });
            } else {
                InterstitialAd ad = interstitial;
                interstitial = null;
                ad.setFullScreenContentCallback(callbacks);
                ad.show(activity);
            }
        });
    }

    private void finish(String kind, boolean earned) {
        if (!adShowing) return;
        adShowing = false;
        ConsentBuild.event(getActivity(), "Fullscreen finished: " + kind + " earned=" + earned);
        emitSignal(FINISHED, kind, earned);
        prepareAtMenu();
    }
}
