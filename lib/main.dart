import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/home_screen.dart';
import 'services/game_service.dart';
import 'services/ad_service.dart';
import 'services/score_service.dart';
import 'services/sound_service.dart';
import 'utils/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp();
  
  // Initialize Mobile Ads SDK for both Android and iOS
  await MobileAds.instance.initialize();
  
  // Set preferred orientations (portrait for mobile game)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.black,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  
  runApp(const DotRushApp());
}

class DotRushApp extends StatelessWidget {
  const DotRushApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GameService()),
        ChangeNotifierProvider(create: (_) => ScoreService()),
        ChangeNotifierProvider(create: (_) => SoundService()),
        ProxyProvider2<ScoreService, SoundService, GameService>(
          update: (context, scoreService, soundService, gameService) {
            gameService?.setScoreService(scoreService);
            return gameService ?? GameService();
          },
        ),
      ],
      child: MaterialApp(
        title: 'DotRush',
        theme: AppTheme.darkTheme,
        home: const HomeScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

// Platform detection utility class
class PlatformUtils {
  static bool get isAndroid => defaultTargetPlatform == TargetPlatform.android;
  static bool get isIOS => defaultTargetPlatform == TargetPlatform.iOS;
  static bool get isMobile => isAndroid || isIOS;
  
  // Get platform-specific AdMob app IDs
  static String get adMobAppId {
    if (isAndroid) {
      return 'ca-app-pub-3940256099942544~3347511713'; // Test ID
    } else if (isIOS) {
      return 'ca-app-pub-3940256099942544~1458002511'; // Test ID
    }
    return '';
  }
  
  // Get platform-specific banner ad unit IDs
  static String get bannerAdUnitId {
    if (isAndroid) {
      return 'ca-app-pub-3940256099942544/6300978111'; // Test ID
    } else if (isIOS) {
      return 'ca-app-pub-3940256099942544/2934735716'; // Test ID
    }
    return '';
  }
  
  // Get platform-specific interstitial ad unit IDs
  static String get interstitialAdUnitId {
    if (isAndroid) {
      return 'ca-app-pub-3940256099942544/1033173712'; // Test ID
    } else if (isIOS) {
      return 'ca-app-pub-3940256099942544/4411468910'; // Test ID
    }
    return '';
  }
  
  // Get platform-specific rewarded ad unit IDs
  static String get rewardedAdUnitId {
    if (isAndroid) {
      return 'ca-app-pub-3940256099942544/5224354917'; // Test ID
    } else if (isIOS) {
      return 'ca-app-pub-3940256099942544/1712485313'; // Test ID
    }
    return '';
  }
}
