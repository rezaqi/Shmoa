import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// إعلان بيني واحد يُحمَّل عند فتح القصة ويُعرض عند الخروج منها.
class AdShow {
  static const String _adUnitId = 'ca-app-pub-7133670066739372/7338803735';

  InterstitialAd? _ad;
  bool _disposed = false;

  Future<void> load() async {
    try {
      await InterstitialAd.load(
        adUnitId: _adUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) => _disposed ? ad.dispose() : _ad = ad,
          onAdFailedToLoad: (error) => debugPrint('Interstitial: $error'),
        ),
      );
    } catch (e) {
      debugPrint('Interstitial: $e');
    }
  }

  void show() {
    final ad = _ad;
    if (ad == null) return;
    _ad = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) => ad.dispose(),
      onAdFailedToShowFullScreenContent: (ad, error) => ad.dispose(),
    );
    ad.show();
  }

  void dispose() {
    _disposed = true;
    _ad?.dispose();
    _ad = null;
  }
}
