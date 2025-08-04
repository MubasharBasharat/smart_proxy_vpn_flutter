import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../controllers/native_ad_controller.dart';
// import 'config.dart';
import 'my_dialogs.dart';

class AdHelper {
  // for initializing ads sdk
  static Future<void> initAds() async {
    await MobileAds.instance.initialize();
  }

  static bool _showAd = true;
  static bool get hideAds => !_showAd;
  // static const _defaultValues = {
  //   "interstitial_ad": "ca-app-pub-3940256099942544/1033173712",
  //   "native_ad": "ca-app-pub-3940256099942544/2247696110",
  //   "rewarded_ad": "ca-app-pub-3940256099942544/5224354917",
  //   "show_ads": true
  // };

  static bool _isInterstitialAdShowing = false;
  static BannerAd? _bannerAd;
  static bool _bannerAdLoaded = false;

  static InterstitialAd? _interstitialAd;
  static bool _interstitialAdLoaded = false;

  static NativeAd? _nativeAd;
  static bool _nativeAdLoaded = false;

  static AppOpenAd? _appOpenAd;
  static bool _appOpenAdLoaded = false;
  //*****************Interstitial Ad******************

  static void precacheInterstitialAd() {
    log('Precache Interstitial Ad - Id: ${"ca-app-pub-7610529132326195/9993453519"}');

    if (hideAds) return;

    InterstitialAd.load(
      adUnitId: "ca-app-pub-7610529132326195/9993453519",
      request: AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          //ad listener
          ad.fullScreenContentCallback =
              FullScreenContentCallback(onAdDismissedFullScreenContent: (ad) {
            _resetInterstitialAd();
            precacheInterstitialAd();
          });
          _interstitialAd = ad;
          _interstitialAdLoaded = true;
        },
        onAdFailedToLoad: (err) {
          _resetInterstitialAd();
          log('Failed to load an interstitial ad: ${err.message}');
        },
      ),
    );
  }

  static void _resetInterstitialAd() {
    _interstitialAd?.dispose();
    _interstitialAd = null;
    _interstitialAdLoaded = false;
  }

  static void showInterstitialAd({required VoidCallback onComplete}) {
    log('Interstitial Ad Id: ${"ca-app-pub-7610529132326195/9993453519"}');

    if (hideAds) {
      onComplete();
      return;
    }

    if (_interstitialAdLoaded && _interstitialAd != null) {
      _isInterstitialAdShowing = true;
      _interstitialAd?.show();
      onComplete();
      return;
    }

    MyDialogs.showProgress();

    InterstitialAd.load(
      adUnitId: "ca-app-pub-7610529132326195/9993453519",
      request: AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          //ad listener
          ad.fullScreenContentCallback =
              FullScreenContentCallback(onAdDismissedFullScreenContent: (ad) {
            onComplete();
            _resetInterstitialAd();
            precacheInterstitialAd();
          });
          Get.back();
          ad.show();
        },
        onAdFailedToLoad: (err) {
          Get.back();
          log('Failed to load an interstitial ad: ${err.message}');
          onComplete();
        },
      ),
    );
  }

  //*****************Native Ad******************

  static void precacheNativeAd() {
    log('Precache Native Ad - Id: ${"ca-app-pub-7610529132326195/207663415"}');

    if (hideAds) return;

    _nativeAd = NativeAd(
        adUnitId: "ca-app-pub-7610529132326195/2076634151",
        listener: NativeAdListener(
          onAdLoaded: (ad) {
            log('$NativeAd loaded.');
            _nativeAdLoaded = true;
          },
          onAdFailedToLoad: (ad, error) {
            _resetNativeAd();
            log('$NativeAd failed to load: $error');
          },
        ),
        request: const AdRequest(),
        // Styling
        nativeTemplateStyle:
            NativeTemplateStyle(templateType: TemplateType.small))
      ..load();
  }

  static void _resetNativeAd() {
    _nativeAd?.dispose();
    _nativeAd = null;
    _nativeAdLoaded = false;
  }

  static NativeAd? loadNativeAd({required NativeAdController adController}) {
    log('Native Ad Id: ${"ca-app-pub-7610529132326195/2076634151"}');

    if (hideAds) return null;

    if (_nativeAdLoaded && _nativeAd != null) {
      adController.adLoaded.value = true;
      return _nativeAd;
    }

    return NativeAd(
        adUnitId: "ca-app-pub-7610529132326195/2076634151",
        listener: NativeAdListener(
          onAdLoaded: (ad) {
            log('$NativeAd loaded.');
            adController.adLoaded.value = true;
            _resetNativeAd();
            precacheNativeAd();
          },
          onAdFailedToLoad: (ad, error) {
            _resetNativeAd();
            log('$NativeAd failed to load: $error');
          },
        ),
        request: const AdRequest(),
        // Styling
        nativeTemplateStyle:
            NativeTemplateStyle(templateType: TemplateType.small))
      ..load();
  }

  //*****************Rewarded Ad******************

  static void showRewardedAd({required VoidCallback onComplete}) {
    log('Rewarded Ad Id: ${"ca-app-pub-7610529132326195/3567645961"}');

    if (hideAds) {
      onComplete();
      return;
    }

    MyDialogs.showProgress();

    RewardedAd.load(
      adUnitId: "ca-app-pub-7610529132326195/3567645961",
      request: AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          Get.back();

          //reward listener
          ad.show(
              onUserEarnedReward: (AdWithoutView ad, RewardItem rewardItem) {
            onComplete();
          });
        },
        onAdFailedToLoad: (err) {
          Get.back();
          log('Failed to load an Rewarded ad: ${err.message}');
          // onComplete();
        },
      ),
    );
  }

  static void loadAppOpenAd() {
    AppOpenAd.load(
      adUnitId:
          "ca-app-pub-7610529132326195/1584845418", // Replace with your real ad unit ID
      // orientation: AppOpenAd.orientationPortrait,
      request: AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _appOpenAd = ad;
          _appOpenAdLoaded = true;
          log('App Open Ad Loaded');
        },
        onAdFailedToLoad: (error) {
          log('Failed to load App Open Ad: ${error.message}');
        },
      ),
    );
  }

  // Show App Open Ad
  static void showAppOpenAd() {
    if (_appOpenAdLoaded && _appOpenAd != null) {
      _appOpenAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdShowedFullScreenContent: (ad) {
          log('App Open Ad Showed');
        },
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _appOpenAdLoaded = false;
          loadAppOpenAd(); // Load a new App Open Ad
          log('App Open Ad Dismissed');
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          _appOpenAdLoaded = false;
          log('Failed to show App Open Ad: ${error.message}');
        },
      );
      _appOpenAd!.show();
    } else {
      log('App Open Ad is not loaded yet');
    }
  }

  static void loadBannerAd() {
    // Dispose of any existing banner ad
    _bannerAd?.dispose();

    _bannerAd = BannerAd(
      adUnitId:
          "ca-app-pub-7610529132326195/2268205849", // Replace with your banner ad unit ID
      size: AdSize.largeBanner,
      request: AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          _bannerAdLoaded = true;
          log('Banner Ad Loaded');
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          _bannerAdLoaded = false;
          log('Failed to load Banner Ad: ${error.message}');
        },
      ),
    );

    _bannerAd?.load();
  }

  static Widget showBannerAd() {
    if (_bannerAdLoaded && _bannerAd != null) {
      return Container(
        height: _bannerAd!.size.height.toDouble(),
        child: AdWidget(ad: _bannerAd!),
      );
    } else {
      return SizedBox
          .shrink(); // Return an empty widget if the ad is not loaded
    }
  }

  static void handleAppLifecycleChange(
      AppLifecycleState state, Function showOpenAd) {
    if (state == AppLifecycleState.resumed && !_isInterstitialAdShowing) {
      // Show the App Open Ad only if an interstitial ad wasn't just shown
      showOpenAd();
    }
  }
}
