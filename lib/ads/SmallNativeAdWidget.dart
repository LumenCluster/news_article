import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // for kDebugMode
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'dart:io';


class SmallNativeAdWidget extends StatefulWidget {
  final Function(bool)? onAdLoaded; // 🔥 callback to parent

  const SmallNativeAdWidget({super.key, this.onAdLoaded});

  @override
  State<SmallNativeAdWidget> createState() => _SmallNativeAdWidgetState();
}

class _SmallNativeAdWidgetState extends State<SmallNativeAdWidget> {
  NativeAd? _nativeAd;
  bool _isLoaded = false;

  static const String _androidTestId = 'ca-app-pub-3940256099942544/2247696110';
  static const String _iosTestId     = 'ca-app-pub-3940256099942544/3986624511';

  static const String _androidProdId = 'ca-app-pub-7332350664140969/7680345438';
  static const String _iosProdId     = 'ca-app-pub-7332350664140969/1207394248';

  static String get adUnitId {
    if (Platform.isAndroid) {
      return kDebugMode ? _androidTestId : _androidProdId;
    } else if (Platform.isIOS) {
      return kDebugMode ? _iosTestId : _iosProdId;
    } else {
      throw UnsupportedError('Unsupported platform');
    }
  }

  @override
  void initState() {
    super.initState();
    _loadAd();
  }

  void _loadAd() {
    _nativeAd = NativeAd(
      adUnitId: adUnitId,
      request: const AdRequest(),
      nativeTemplateStyle: NativeTemplateStyle(
        templateType: TemplateType.small,
        mainBackgroundColor: Colors.white,
        cornerRadius: 12.0,
        callToActionTextStyle: NativeTemplateTextStyle(
          textColor: Colors.white,
          backgroundColor: Colors.blueAccent,
          style: NativeTemplateFontStyle.bold,
          size: 16.0,
        ),
        primaryTextStyle: NativeTemplateTextStyle(
          textColor: Colors.black,
          size: 15.0,
        ),
        secondaryTextStyle: NativeTemplateTextStyle(
          textColor: Colors.black87,
          size: 13.0,
        ),
        tertiaryTextStyle: NativeTemplateTextStyle(
          textColor: Colors.grey,
          size: 11.0,
        ),
      ),
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          debugPrint('✅ Native Ad Loaded');
          if (mounted) {
            setState(() => _isLoaded = true);
            widget.onAdLoaded?.call(true); // 🔥 notify parent
          }
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('❌ Native Ad Failed: $error');
          ad.dispose();
          widget.onAdLoaded?.call(false); // 🔥 notify parent
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _nativeAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    /// 🔥 IMPORTANT: return NOTHING when not loaded
    if (!_isLoaded || _nativeAd == null) {
      return const SizedBox(); // ✅ NO SPACE
    }

    return SizedBox(
      height: 90,
      width: double.infinity,
      child: AdWidget(ad: _nativeAd!),
    );
  }
}