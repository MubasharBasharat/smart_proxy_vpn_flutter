import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/home_controller.dart';
import '../helpers/ad_helper.dart';
// import '../helpers/config.dart';
import '../helpers/pref.dart';
import '../main.dart';
import '../models/vpn_status.dart';
import '../services/vpn_engine.dart';
import '../widgets/count_down_timer.dart';
import '../widgets/home_card.dart';
import '../widgets/watch_ad_dialog.dart';
import 'location_screen.dart';
import 'network_test_screen.dart';

class HomeScreen extends StatelessWidget with WidgetsBindingObserver {
  HomeScreen({super.key});

  // final _controller = Get.put(HomeController());

  final HomeController _controller = Get.put(HomeController());

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    AdHelper.handleAppLifecycleChange(state, () {
      // Pass the function to show the App Open Ad
      _controller.showAd();
    });
  }

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addObserver(this);
    mq = MediaQuery.sizeOf(context);

    ///Add listener to update vpn state
    VpnEngine.vpnStageSnapshot().listen((event) {
      _controller.vpnState.value = event;
    });

    return Scaffold(
      //app bar
      appBar: AppBar(
        // leading: Icon(CupertinoIcons.home),
        title: Text('Smart Proxy Vpn'),
        leading: IconButton(
            onPressed: () {
              //ad dialog

              if (AdHelper.hideAds) {
                Get.changeThemeMode(
                    Pref.isDarkMode ? ThemeMode.light : ThemeMode.dark);
                Pref.isDarkMode = !Pref.isDarkMode;
                return;
              }

              Get.dialog(WatchAdDialog(onComplete: () {
                //watch ad to gain reward
                AdHelper.showRewardedAd(onComplete: () {
                  Get.changeThemeMode(
                      Pref.isDarkMode ? ThemeMode.light : ThemeMode.dark);
                  Pref.isDarkMode = !Pref.isDarkMode;
                });
              }));
            },
            icon: Icon(
              Icons.brightness_medium,
              size: 26,
            )),
        actions: [
          IconButton(
            padding: EdgeInsets.only(right: 8),
            onPressed: () => Get.to(() => LocationScreen()),
            icon: Icon(CupertinoIcons.globe, color: Colors.white, size: 28),
          ),
        ],
      ),

      bottomNavigationBar: _getDetails(context),

      //body
      body: Column(mainAxisAlignment: MainAxisAlignment.start, children: [
        //vpn button
        SizedBox(
          height: 30,
        ),
        Obx(() => _vpnButton()),
        Obx(
          () => InkWell(
            onTap: () {
              Get.to(() => LocationScreen());
            },
            child: Padding(
              padding: EdgeInsets.all(10),
              child: HomeCard(
                  title: _controller.vpn.value.countryLong.isEmpty
                      ? 'Country'
                      : _controller.vpn.value.countryLong,
                  subtitle: '',
                  icon: CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.blue,
                    child: _controller.vpn.value.countryLong.isEmpty
                        ? Icon(Icons.vpn_lock_rounded,
                            size: 30, color: Colors.white)
                        : null,
                    backgroundImage: _controller.vpn.value.countryLong.isEmpty
                        ? null
                        : AssetImage(
                            'assets/flags/${_controller.vpn.value.countryShort.toLowerCase()}.png'),
                  )),
            ),
          ),
        ),

        StreamBuilder<VpnStatus?>(
            initialData: VpnStatus(),
            stream: VpnEngine.vpnStatusSnapshot(),
            builder: (context, snapshot) => Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    //download
                    HomeCard(
                        title: '${snapshot.data?.byteIn ?? '0 kbps'}',
                        subtitle: 'DOWNLOAD',
                        icon: CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.lightGreen,
                          child: Icon(Icons.arrow_downward_rounded,
                              size: 30, color: Colors.white),
                        )),

                    //upload
                    HomeCard(
                        title: '${snapshot.data?.byteOut ?? '0 kbps'}',
                        subtitle: 'UPLOAD',
                        icon: CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.red,
                          child: Icon(Icons.arrow_upward_rounded,
                              size: 30, color: Colors.white),
                        )),
                  ],
                )),
        SizedBox(
          height: 30,
        ),
        AdHelper.showBannerAd(),
      ]),
    );
  }

  Widget _vpnButton() => Column(
        children: [
          // Button
          Semantics(
            button: true,
            child: InkWell(
              onTap: () {
                _controller.connectToVpn();
              },
              borderRadius: BorderRadius.circular(100),
              child: Container(
                width: mq.height * .2, // Width of the outermost container
                height: mq.height * .2, // Height of the outermost container
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _controller.getButtonColor
                        .withOpacity(0.4), // Border color
                    width: 3, // Border width
                  ),
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 0.9,
                    colors: [
                      _controller.getButtonColor
                          .withOpacity(0.6), // Inner color
                      _controller.getButtonColor.withOpacity(0) // Outer color
                    ],
                    // stops: [0.5, 0.1],
                  ),
                ),
                child: Center(
                  child: Container(
                    width: mq.height *
                        .12, // Slightly smaller width for inner container
                    height: mq.height *
                        .12, // Slightly smaller height for inner container
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _controller.getButtonColor.withOpacity(0.05),
                    ),
                    child: Center(
                      child: Container(
                        width: mq.height * .10, // Further inner container width
                        height:
                            mq.height * .10, // Further inner container height
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _controller.getButtonColor.withOpacity(0.04),
                        ),
                        child: Center(
                          child: Container(
                            width: mq.height * .1, // Content container width
                            height: mq.height * .1, // Content container height
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color:
                                  _controller.getButtonColor.withOpacity(0.02),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Icon
                                Icon(
                                  Icons.power_settings_new,
                                  size: 24, // Adjusted size
                                  color: Colors.white,
                                ),
                                SizedBox(height: 4),
                                // Text
                                Text(
                                  _controller.getButtonText,
                                  style: TextStyle(
                                    fontSize: 12, // Adjusted size
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  textAlign:
                                      TextAlign.start, // Center align text
                                  // Handle overflow
                                  overflow: TextOverflow.ellipsis,
                                )
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Connection status label
          Container(
            margin:
                EdgeInsets.only(top: mq.height * .015, bottom: mq.height * .02),
            padding: EdgeInsets.symmetric(vertical: 6, horizontal: 16),
            decoration: BoxDecoration(
              color: _controller.getButtonColor,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Text(
              _controller.vpnState.value == VpnEngine.vpnDisconnected
                  ? 'Disonnected'
                  : _controller.vpnState.replaceAll('_', ' ').toUpperCase(),
              style: TextStyle(fontSize: 12.5, color: Colors.white),
            ),
          ),

          // Countdown timer
          Obx(() => CountDownTimer(
                startTimer:
                    _controller.vpnState.value == VpnEngine.vpnConnected,
              )),
        ],
      );

  //bottom nav to change location
  Widget _getDetails(BuildContext context) => SafeArea(
          child: Semantics(
        button: true,
        child: InkWell(
          onTap: () => Get.to(() => NetworkTestScreen()),
          child: Container(
              color: Theme.of(context).bottomNav,
              padding: EdgeInsets.symmetric(horizontal: mq.width * .04),
              height: 60,
              child: Row(
                children: [
                  //icon
                  // Icon(CupertinoIcons.info, color: Colors.white, size: 28),

                  // //for adding some space
                  // SizedBox(width: 10),

                  //text
                  Text(
                    ' Get Server Details',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w400),
                  ),

                  //for covering available spacing
                  Spacer(),

                  //icon
                  CircleAvatar(
                    backgroundColor: Colors.white,
                    child: Icon(Icons.keyboard_arrow_right_rounded,
                        color: Color(0xff0F204F), size: 26),
                  )
                ],
              )),
        ),
      ));
}
