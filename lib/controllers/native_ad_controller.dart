import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:vpn_basic_project/helpers/ad_helper.dart';

class NativeAdController extends GetxController {
  NativeAd? ad;
  final adLoaded = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadNativeAd();
  }

  void loadNativeAd() {
    ad = AdHelper.loadNativeAd(adController: this);
  }

  @override
  void onClose() {
    ad?.dispose();
    super.onClose();
  }
}
