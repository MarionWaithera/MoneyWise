import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class MoneyWiseBannerAd extends StatefulWidget {
  const MoneyWiseBannerAd({super.key});

  @override
  State<MoneyWiseBannerAd> createState() =>
      _MoneyWiseBannerAdState();
}

class _MoneyWiseBannerAdState extends State<MoneyWiseBannerAd> {
  late final BannerAd _bannerAd;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();

    _bannerAd = BannerAd(
     adUnitId: 'ca-app-pub-3940256099942544/6300978111',
      request: const AdRequest(),
      size: AdSize.banner,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (mounted) {
            setState(() {
              _isLoaded = true;
            });
          }
        },
       onAdFailedToLoad: (ad, error) {
  debugPrint('MoneyWise Ad failed: $error');
  ad.dispose();
},
      ),
    );

    _bannerAd.load();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoaded) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      width: _bannerAd.size.width.toDouble(),
      height: _bannerAd.size.height.toDouble(),
      child: Center(
        child: AdWidget(ad: _bannerAd),
      ),
    );
  }

  @override
  void dispose() {
    _bannerAd.dispose();
    super.dispose();
  }
}
