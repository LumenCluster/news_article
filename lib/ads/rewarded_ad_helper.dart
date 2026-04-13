import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'dart:io';

class RewardedAdHelper {
  static RewardedAd? _rewardedAd;

  static String get adUnitId {
    if (Platform.isAndroid) {
      return "ca-app-pub-xxxxxxxxxxxxxxxx/rewarded_android";
    } else {
      return "ca-app-pub-xxxxxxxxxxxxxxxx/rewarded_ios";
    }
  }

  static void loadAd() {
    RewardedAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
        },
        onAdFailedToLoad: (error) {
          _rewardedAd = null;
        },
      ),
    );
  }

  static void showAd(Function(int reward) onRewardEarned) {
    if (_rewardedAd != null) {
      _rewardedAd!.show(
        onUserEarnedReward: (ad, reward) {
          onRewardEarned(reward.amount.toInt());
        },
      );
      _rewardedAd = null;
      loadAd();
    }
  }
}