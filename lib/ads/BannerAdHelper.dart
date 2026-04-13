import 'package:flutter/foundation.dart'; // for kDebugMode
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'dart:io';

class BannerAdHelper {

  // ─── Ad Unit IDs ─────────────────────────────────────────────────────────────
  static const String _androidTestId = 'ca-app-pub-3940256099942544/6300978111';
  static const String _iosTestId     = 'ca-app-pub-3940256099942544/2934735716';

  // 🔴 Replace with your real IDs
  static const String _androidProdId = 'ca-app-pub-7332350664140969/5834401015';
  static const String _iosProdId     = 'ca-app-pub-7332350664140969/3833557580';

  static String get bannerAdUnitId {
    if (Platform.isAndroid) {
      return kDebugMode ? _androidTestId : _androidProdId;
    } else if (Platform.isIOS) {
      return kDebugMode ? _iosTestId : _iosProdId;
    } else {
      throw UnsupportedError('Unsupported platform');
    }
  }
  // ─────────────────────────────────────────────────────────────────────────────

  static BannerAd createBannerAd({BannerAdListener? listener}) {
    return BannerAd(
      size: AdSize.banner,
      adUnitId: bannerAdUnitId,
      listener: listener ?? BannerAdListener(
        onAdLoaded: (ad) =>
            debugPrint('✅ Banner Ad Loaded [${kDebugMode ? "TEST" : "PROD"}]'),
        onAdFailedToLoad: (ad, error) =>
            debugPrint('❌ Banner Ad Failed: $error'),
      ),
      request: const AdRequest(),
    );
  }
}