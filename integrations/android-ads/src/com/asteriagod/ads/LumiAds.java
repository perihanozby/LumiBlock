package com.asteriagod.ads;

import android.app.Activity;
import android.content.pm.PackageManager;
import android.os.Bundle;
import android.os.SystemClock;
import android.os.Handler;
import android.os.Looper;
import android.view.View;
import android.view.Gravity;
import android.view.WindowInsets;
import android.widget.FrameLayout;
import com.google.android.gms.ads.AdListener;
import com.google.android.gms.ads.AdSize;
import com.google.android.gms.ads.AdView;
import com.google.android.gms.ads.appopen.AppOpenAd;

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
    private static final SignalInfo STATE = new SignalInfo("stateChanged");
    private static final SignalInfo FINISHED = new SignalInfo("adFinished", String.class, Boolean.class);

    private static final SignalInfo BANNER_SPACE = new SignalInfo("bannerSpace", Integer.class);
    private final Handler ui = new Handler(Looper.getMainLooper());
    private final Runnable retry = this::prepareAtMenu;
    private FrameLayout measuredRoot;
    private final View.OnLayoutChangeListener resizeListener = (view, left, top, right, bottom,
        oldLeft, oldTop, oldRight, oldBottom) -> {
        if (right - left != oldRight - oldLeft || bottom - top != oldBottom - oldTop) prepareAtMenu();
    };
    private volatile boolean bannerAllowed;
    private AdView banner;
    private boolean bannerLoaded;
    private int bannerReserved;
    private int bannerWidth;
    private final Backoff bannerRetry = new Backoff();
    private final Backoff openRetry = new Backoff();
    private final Backoff rewardBackoff = new Backoff();
    private final Backoff interstitialBackoff = new Backoff();
    private final Backoff consentBackoff = new Backoff();
    private volatile AppOpenAd openAd;
    private volatile long openUntil;
    private boolean loadingOpen;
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
    private int consentGeneration;

    public LumiAds(Godot godot) { super(godot); }

    @Override public String getPluginName() { return "LumiAds"; }
    @Override public Set<SignalInfo> getPluginSignals() { return new HashSet<>(Arrays.asList(STATE, FINISHED, BANNER_SPACE)); }

    @Override public void onMainResume() {
        resumed = true;
        runOnUiThread(this::prepareAtMenu);
    }

    @Override public void onMainPause() {
        resumed = false;
        runOnUiThread(this::hideBanner);
    }

    @Override public void onMainDestroy() {
        resumed = false;
        ui.removeCallbacks(retry);
        if (measuredRoot != null) measuredRoot.removeOnLayoutChangeListener(resizeListener);
        destroyBanner();
    }

    @UsedByGodot public void setBannerAllowed(boolean value) {
        bannerAllowed = value;
        runOnUiThread(() -> {
            if (value) prepareAtMenu();
            else hideBanner();
        });
    }

    @UsedByGodot public void confirmBannerSpace(int pixels) {
        runOnUiThread(() -> {
            if (banner != null && bannerReserved > 0 && pixels == bannerReserved && canShowBanner()) {
                banner.setVisibility(View.VISIBLE);
            }
        });
    }

    private boolean canShowBanner() {
        return bannerAllowed && bannerLoaded && resumed && adult && allowed && !formShowing && !adShowing
            && consent != null && consent.canRequestAds();
    }

    private void hideBanner() {
        if (banner != null) banner.setVisibility(View.INVISIBLE);
        if (bannerReserved != 0) {
            bannerReserved = 0;
            emitSignal(BANNER_SPACE, 0);
        }
    }

    private void destroyBanner() {
        hideBanner();
        if (banner != null) {
            if (banner.getParent() instanceof FrameLayout) ((FrameLayout) banner.getParent()).removeView(banner);
            banner.destroy();
        }
        banner = null;
        bannerLoaded = false;
    }

    private void prepareBanner(Activity activity, int generation) {
        if (!bannerAllowed || !resumed || !(activity.findViewById(android.R.id.content) instanceof FrameLayout)) return;
        FrameLayout root = activity.findViewById(android.R.id.content);
        if (root != measuredRoot) {
            if (measuredRoot != null) measuredRoot.removeOnLayoutChangeListener(resizeListener);
            measuredRoot = root;
            root.addOnLayoutChangeListener(resizeListener);
        }
        float density = root.getResources().getDisplayMetrics().density;
        WindowInsets insets = root.getRootWindowInsets();
        int bottom = 0, left = 0, right = 0;
        if (insets != null) {
            if (android.os.Build.VERSION.SDK_INT >= 30) {
                android.graphics.Insets safe = insets.getInsets(WindowInsets.Type.systemBars() | WindowInsets.Type.displayCutout());
                left = safe.left; right = safe.right; bottom = safe.bottom;
            } else {
                left = insets.getSystemWindowInsetLeft();
                right = insets.getSystemWindowInsetRight();
                bottom = insets.getSystemWindowInsetBottom();
            }
        }
        int width = (int)((root.getWidth() - left - right - 32 * density) / density);
        if (width < 200) {
            destroyBanner();
            return;
        }
        if (banner != null && bannerWidth != width) destroyBanner();
        if (banner == null && bannerRetry.ready()) {
            AdSize size = AdSize.getLargeAnchoredAdaptiveBannerAdSize(activity, width);
            AdView view = new AdView(activity);
            banner = view;
            bannerWidth = width;
            view.setAdUnitId(id(activity, "BANNER"));
            view.setAdSize(size);
            FrameLayout.LayoutParams layout = new FrameLayout.LayoutParams(size.getWidthInPixels(activity),
                size.getHeightInPixels(activity), Gravity.BOTTOM | Gravity.CENTER_HORIZONTAL);
            layout.leftMargin = left;
            layout.rightMargin = right;
            layout.bottomMargin = bottom;
            view.setVisibility(View.INVISIBLE);
            root.addView(view, layout);
            trackPaid(activity, "banner", view::setOnPaidEventListener);
            view.setAdListener(new AdListener() {
                @Override public void onAdLoaded() {
                    if (generation != consentGeneration || banner != view) return;
                    bannerLoaded = true;
                    bannerRetry.success();
                    metric(activity, "banner.match", 1);
                    reserveBanner();
                }
                @Override public void onAdFailedToLoad(LoadAdError error) {
                    if (banner != view || bannerLoaded) return;
                    retryAfter(bannerRetry);
                    destroyBanner();
                }
                @Override public void onAdImpression() { metric(activity, "banner.impression", 1); }
            });
            metric(activity, "banner.request", 1);
            view.loadAd(new AdRequest.Builder().build());
        } else if (banner != null) {
            FrameLayout.LayoutParams layout = (FrameLayout.LayoutParams) banner.getLayoutParams();
            if (layout.leftMargin != left || layout.rightMargin != right || layout.bottomMargin != bottom) {
                hideBanner();
                layout.leftMargin = left;
                layout.rightMargin = right;
                layout.bottomMargin = bottom;
                banner.setLayoutParams(layout);
            }
            if (canShowBanner()) reserveBanner();
        }
    }

    private void reserveBanner() {
        if (!canShowBanner()) return;
        FrameLayout.LayoutParams layout = (FrameLayout.LayoutParams) banner.getLayoutParams();
        int pixels = layout.height + layout.bottomMargin + Math.round(16 * banner.getResources().getDisplayMetrics().density);
        if (bannerReserved != pixels) {
            bannerReserved = pixels;
            emitSignal(BANNER_SPACE, pixels);
        }
    }

    private void retryAfter(Backoff backoff) {
        long delay = backoff.fail();
        ui.postDelayed(retry, delay);
    }

    private static final class Backoff {
        private int failures;
        private long deadline;
        boolean ready() { return SystemClock.elapsedRealtime() >= deadline; }
        void success() { failures = 0; deadline = 0; }
        long fail() {
            long delay = 15_000L << failures;
            deadline = SystemClock.elapsedRealtime() + delay;
            failures = Math.min(failures + 1, 5);
            return delay;
        }
    }

    private void metric(Activity activity, String key, long delta) {
        android.content.SharedPreferences store = activity.getSharedPreferences("lumi_ad_totals", 0);
        store.edit().putLong(key, store.getLong(key, 0) + delta).apply();
    }

    private void trackPaid(Activity activity, String kind,
            java.util.function.Consumer<com.google.android.gms.ads.OnPaidEventListener> setter) {
        setter.accept(value -> metric(activity, kind + ".paid." + value.getCurrencyCode()
            + "." + value.getPrecisionType(), value.getValueMicros()));
    }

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
        if ("app_open".equals(kind)) return openAd != null && now < openUntil;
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
            hideBanner();
            UserMessagingPlatform.loadAndShowConsentFormIfRequired(activity, error -> {
                formShowing = false;
                updatePrivacyStatus();
                allowed = error == null && consent.canRequestAds();
                ConsentBuild.event(getActivity(), "Consent form finished: allowed=" + allowed + " error=" + (error == null ? 0 : error.getErrorCode()));
                if (error != null) {
                    consentUpdated = false;
                    retryAfter(consentBackoff);
                }
                emitSignal(STATE);
                if (allowed) initializeOrLoad(activity);
            });
        } else if (!consentUpdated && !updating && consentBackoff.ready()) {
            updating = true;
            consent.requestConsentInfoUpdate(activity, ConsentBuild.parameters(activity), () -> {
                updating = false;
                consentUpdated = true;
                consentBackoff.success();
                formPending = true;
                updatePrivacyStatus();
                prepareAtMenu();
            }, error -> {
                ConsentBuild.event(getActivity(), "Consent update failed: " + error.getErrorCode());
                updating = false;
                retryAfter(consentBackoff);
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
        openAd = null;
        destroyBanner();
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
        int generation = consentGeneration;
        if (!ready("rewarded") && !loadingReward && rewardBackoff.ready()) {
            loadingReward = true;
            metric(activity, "rewarded.request", 1);
            RewardedAd.load(activity, id(activity, "REWARDED"), new AdRequest.Builder().build(), new RewardedAdLoadCallback() {
                @Override public void onAdLoaded(RewardedAd ad) {
                    loadingReward = false;
                    if (allowed && generation == consentGeneration) {
                        rewardUntil = SystemClock.elapsedRealtime() + CACHE_MS;
                        reward = ad;
                        rewardBackoff.success();
                        metric(activity, "rewarded.match", 1);
                        trackPaid(activity, "rewarded", ad::setOnPaidEventListener);
                        emitSignal(STATE);
                    }
                }

                @Override public void onAdFailedToLoad(LoadAdError error) {
                    loadingReward = false;
                    retryAfter(rewardBackoff);
                }
            });
        }
        if (!ready("interstitial") && !loadingInterstitial && interstitialBackoff.ready()) {
            loadingInterstitial = true;
            metric(activity, "interstitial.request", 1);
            InterstitialAd.load(activity, id(activity, "INTERSTITIAL"), new AdRequest.Builder().build(), new InterstitialAdLoadCallback() {
                @Override public void onAdLoaded(InterstitialAd ad) {
                    loadingInterstitial = false;
                    if (allowed && generation == consentGeneration) {
                        interstitialUntil = SystemClock.elapsedRealtime() + CACHE_MS;
                        interstitial = ad;
                        interstitialBackoff.success();
                        metric(activity, "interstitial.match", 1);
                        trackPaid(activity, "interstitial", ad::setOnPaidEventListener);
                    }
                }

                @Override public void onAdFailedToLoad(LoadAdError error) {
                    loadingInterstitial = false;
                    retryAfter(interstitialBackoff);
                }
            });
        }
        if (!ready("app_open") && !loadingOpen && openRetry.ready()) {
            loadingOpen = true;
            long requestedAt = SystemClock.elapsedRealtime();
            metric(activity, "app_open.request", 1);
            AppOpenAd.load(activity, id(activity, "APP_OPEN"), new AdRequest.Builder().build(),
                new AppOpenAd.AppOpenAdLoadCallback() {
                    @Override public void onAdLoaded(AppOpenAd ad) {
                        loadingOpen = false;
                        if (allowed && generation == consentGeneration) {
                            openAd = ad;
                            openUntil = requestedAt + 4L * 60 * 60 * 1000;
                            openRetry.success();
                            metric(activity, "app_open.match", 1);
                            trackPaid(activity, "app_open", ad::setOnPaidEventListener);
                        }
                    }
                    @Override public void onAdFailedToLoad(LoadAdError error) {
                        loadingOpen = false;
                        retryAfter(openRetry);
                    }
                });
        }
        prepareBanner(activity, generation);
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
            hideBanner();
            FullScreenContentCallback callbacks = new FullScreenContentCallback() {
                @Override public void onAdImpression() { metric(activity, kind + ".impression", 1); }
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
                    @Override public void onAdImpression() { metric(activity, "rewarded.impression", 1); }
                    @Override public void onAdDismissedFullScreenContent() {
                        finish(kind, earned[0]);
                    }
                    @Override public void onAdFailedToShowFullScreenContent(AdError error) {
                        finish(kind, false);
                    }
                });
                ad.show(activity, item -> {
                    if (!earned[0]) metric(activity, "rewarded.completed", 1);
                    earned[0] = true;
                    ConsentBuild.event(getActivity(), "Reward callback");
                });
            } else if ("app_open".equals(kind)) {
                AppOpenAd ad = openAd;
                openAd = null;
                ad.setFullScreenContentCallback(callbacks);
                ad.show(activity);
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
