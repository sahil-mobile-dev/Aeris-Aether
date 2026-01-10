import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:aeris_aether/core/utils/logger.dart';

class AdService {
  InterstitialAd? _interstitialAd;
  bool _isAdLoaded = false;

  /// Test Ad Unit IDs
  final String _androidInterstitialId =
      'ca-app-pub-3940256099942544/1033173712';
  final String _iosInterstitialId = 'ca-app-pub-3940256099942544/4411468910';

  Future<void> initialize() async {
    if (kIsWeb) {
      return;
    }
    await MobileAds.instance.initialize();
  }

  void loadInterstitialAd() {
    if (kIsWeb) {
      return;
    }

    InterstitialAd.load(
      adUnitId: Platform.isAndroid
          ? _androidInterstitialId
          : _iosInterstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          talker.info('AdService: Interstitial Ad loaded');
          _interstitialAd = ad;
          _isAdLoaded = true;
          // Callbacks will be set during show to handle navigation properly
        },
        onAdFailedToLoad: (error) {
          talker.error('AdService: Failed to load interstitial ad: $error');
          _isAdLoaded = false;
        },
      ),
    );
  }

  /// Shows the interstitial ad and returns a Future that completes when the ad is closed.
  /// If ad is not ready, completes immediately.
  Future<void> showInterstitialAd() async {
    if (kIsWeb) {
      return;
    }

    if (_interstitialAd != null && _isAdLoaded) {
      talker.info('AdService: Showing Interstitial Ad');
      final Completer<void> completer = Completer<void>();

      _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          talker.info('AdService: Ad dismissed');
          ad.dispose();
          _isAdLoaded = false;
          loadInterstitialAd(); // Preload the next one
          completer.complete();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          talker.error('AdService: Failed to show ad: $error');
          ad.dispose();
          _isAdLoaded = false;
          loadInterstitialAd();
          completer.complete(); // Treat failure as completion to proceed
        },
      );

      await _interstitialAd!.show();
      return completer.future;
    } else {
      talker.warning('AdService: Ad not loaded yet');
      // Attempt to load for next time
      loadInterstitialAd();
      return;
    }
  }
}
