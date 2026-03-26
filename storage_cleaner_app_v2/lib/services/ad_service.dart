import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:flutter/foundation.dart';

class AdService {
  static final AdService _instance = AdService._internal();
  factory AdService() => _instance;
  AdService._internal();

  BannerAd? _bannerAd;
  InterstitialAd? _interstitialAd;
  RewardedAd? _rewardedAd;
  bool _isBannerLoaded = false;
  DateTime? _adFreeExpiry;

  // TODO: Replace these with your real AdMob unit IDs from https://admob.google.com
  // Keep them empty ('') to disable ads during development.
  static const String _bannerAdUnitId = '';
  static const String _interstitialAdUnitId = '';
  static const String _rewardedAdUnitId = '';

  bool get _adsEnabled =>
      _bannerAdUnitId.isNotEmpty &&
      _interstitialAdUnitId.isNotEmpty &&
      _rewardedAdUnitId.isNotEmpty;

  Future<void> initialize() async {
    if (!_adsEnabled) return;
    try {
      await MobileAds.instance.initialize();
    } catch (e) {
      debugPrint('AdMob init failed: $e');
    }
  }

  bool get isAdFree {
    if (_adFreeExpiry == null) return false;
    return DateTime.now().isBefore(_adFreeExpiry!);
  }

  void setAdFree({Duration duration = const Duration(minutes: 30)}) {
    _adFreeExpiry = DateTime.now().add(duration);
  }

  Future<BannerAd?> loadBannerAd() async {
    if (!_adsEnabled || isAdFree) return null;

    try {
      _isBannerLoaded = false;
      _bannerAd = BannerAd(
        adUnitId: _bannerAdUnitId,
        size: AdSize.banner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (_) => _isBannerLoaded = true,
          onAdFailedToLoad: (ad, error) {
            debugPrint('Banner ad failed: $error');
            ad.dispose();
            _isBannerLoaded = false;
          },
        ),
      );

      await _bannerAd!.load();
      return _isBannerLoaded ? _bannerAd : null;
    } catch (e) {
      debugPrint('Banner ad load error: $e');
      return null;
    }
  }

  Future<void> loadInterstitialAd() async {
    if (!_adsEnabled) return;
    try {
      await InterstitialAd.load(
        adUnitId: _interstitialAdUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) => _interstitialAd = ad,
          onAdFailedToLoad: (error) {
            debugPrint('Interstitial ad failed: $error');
            _interstitialAd = null;
          },
        ),
      );
    } catch (e) {
      debugPrint('Interstitial ad load error: $e');
    }
  }

  Future<void> showInterstitialAd() async {
    if (!_adsEnabled || isAdFree) return;
    try {
      if (_interstitialAd == null) await loadInterstitialAd();
      await _interstitialAd?.show();
      _interstitialAd = null;
      loadInterstitialAd(); // pre-load next one
    } catch (e) {
      debugPrint('Show interstitial error: $e');
    }
  }

  Future<void> loadRewardedAd() async {
    if (!_adsEnabled) return;
    try {
      await RewardedAd.load(
        adUnitId: _rewardedAdUnitId,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) => _rewardedAd = ad,
          onAdFailedToLoad: (error) {
            debugPrint('Rewarded ad failed: $error');
            _rewardedAd = null;
          },
        ),
      );
    } catch (e) {
      debugPrint('Rewarded ad load error: $e');
    }
  }

  Future<bool> showRewardedAd({
    required void Function(RewardItem reward) onRewarded,
  }) async {
    if (!_adsEnabled) return false;
    try {
      if (_rewardedAd == null) await loadRewardedAd();
      if (_rewardedAd == null) return false;

      _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _rewardedAd = null;
          loadRewardedAd();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          debugPrint('Rewarded ad failed to show: $error');
          ad.dispose();
          _rewardedAd = null;
        },
      );

      await _rewardedAd!
          .show(onUserEarnedReward: (_, reward) => onRewarded(reward));
      return true;
    } catch (e) {
      debugPrint('Show rewarded error: $e');
      return false;
    }
  }

  void dispose() {
    _bannerAd?.dispose();
    _interstitialAd?.dispose();
    _rewardedAd?.dispose();
  }

  BannerAd? get bannerAd => _isBannerLoaded ? _bannerAd : null;
}
