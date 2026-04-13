// import 'package:flutter/material.dart';
// import 'package:google_mobile_ads/google_mobile_ads.dart';
//
// class NativeAdWidget extends StatefulWidget {
//   final TemplateType templateType;
//   final double height;
//
//   const NativeAdWidget({
//     super.key,
//     this.templateType = TemplateType.medium,
//     this.height = 300,
//   });
//
//   @override
//   State<NativeAdWidget> createState() => _NativeAdWidgetState();
// }
//
// class _NativeAdWidgetState extends State<NativeAdWidget> {
//   NativeAd? _nativeAd;
//   bool _isAdLoaded = false;
//
//   @override
//   void initState() {
//     super.initState();
//
//     _nativeAd = NativeAd(
//       adUnitId: 'ca-app-pub-3940256099942544/2247696110',
//       request: const AdRequest(),
//       listener: NativeAdListener(
//         onAdLoaded: (ad) {
//           setState(() => _isAdLoaded = true);
//         },
//         onAdFailedToLoad: (ad, error) {
//           ad.dispose();
//           debugPrint("Ad failed: $error");
//         },
//       ),
//       nativeTemplateStyle: NativeTemplateStyle(
//         templateType: widget.templateType,
//       ),
//     );
//
//     _nativeAd!.load();
//   }
//
//   @override
//   void dispose() {
//     _nativeAd?.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     if (!_isAdLoaded) return const SizedBox();
//
//     return Container(
//       margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//       height: widget.height,
//       child: AdWidget(ad: _nativeAd!),
//     );
//   }
// }