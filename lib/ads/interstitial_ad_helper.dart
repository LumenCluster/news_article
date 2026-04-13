import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // for kDebugMode
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'dart:io';
import 'package:flutter/services.dart';

class InterstitialAdService {
  static InterstitialAd? _interstitialAd;
  static bool _isAdLoaded = false;

  // ─── Ad Unit IDs ────────────────────────────────────────────────────────────

  static const String _androidTestId  = 'ca-app-pub-3940256099942544/1033173712';
  static const String _iosTestId      = 'ca-app-pub-3940256099942544/4411468910';

  // 🔴 Replace with your real IDs
  static const String _androidProdId  = 'ca-app-pub-7332350664140969/1526726975';
  static const String _iosProdId      = 'ca-app-pub-7332350664140969/7773005850';

  static String get adUnitId {
    if (Platform.isAndroid) {
      return kDebugMode ? _androidTestId : _androidProdId;
    } else if (Platform.isIOS) {
      return kDebugMode ? _iosTestId : _iosProdId;
    } else {
      throw UnsupportedError('Unsupported platform');
    }
  }

  // ─── Load ────────────────────────────────────────────────────────────────────

  static void loadAd() {
    InterstitialAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isAdLoaded = true;
          debugPrint('✅ Interstitial Ad Loaded [${kDebugMode ? "TEST" : "PROD"}]');
        },
        onAdFailedToLoad: (error) {
          _isAdLoaded = false;
          _interstitialAd = null;
          debugPrint('❌ Interstitial Ad Failed to Load: $error');
        },
      ),
    );
  }

  // ─── Show Only ───────────────────────────────────────────────────────────────

  static void showAd() {
    if (!_isAdLoaded || _interstitialAd == null) {
      debugPrint('⚠️ Interstitial Ad is not ready yet');
      return;
    }

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) => _onAdClosed(ad),
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('❌ Ad failed to show: $error');
        _onAdClosed(ad);
      },
    );

    _interstitialAd!.show();
    _interstitialAd = null;
    _isAdLoaded = false;
  }

  static void _onAdClosed(InterstitialAd ad) {
    ad.dispose();
    _interstitialAd = null;
    _isAdLoaded = false;
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    loadAd(); // preload next ad
  }

  // ─── Show Then Navigate ──────────────────────────────────────────────────────

  static Future<void> showAdThenNavigate({
    required BuildContext context,
    required Widget screen,
  }) async {
    // 1. Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    await Future.delayed(const Duration(seconds: 2));

    // 2. Close dialog (guard against unmounted context)
    if (context.mounted) Navigator.pop(context);

    void goToScreen() {
      if (context.mounted) {
        Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
      }
    }

    // 3. Show ad or navigate directly
    if (_isAdLoaded && _interstitialAd != null) {
      _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _interstitialAd = null;
          _isAdLoaded = false;
          loadAd();
          goToScreen();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          debugPrint('❌ Ad failed to show: $error');
          ad.dispose();
          _interstitialAd = null;
          _isAdLoaded = false;
          loadAd();
          goToScreen();
        },
      );

      _interstitialAd!.show();
      _interstitialAd = null;
      _isAdLoaded = false;
    } else {
      goToScreen();
    }
  }

  // ─── Dispose ─────────────────────────────────────────────────────────────────

  static void disposeAd() {
    _interstitialAd?.dispose();
    _interstitialAd = null;
    _isAdLoaded = false;
  }
}