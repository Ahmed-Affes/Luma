import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_analytics/firebase_analytics.dart';  
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:luma/service/local_notification_service.dart';
import 'package:luma/pages/community.dart';
import 'package:luma/pages/about.dart';
import 'package:luma/pages/dream-write.dart';
import 'package:luma/pages/dream_gallery.dart';
import 'package:luma/pages/record.dart';
import 'package:luma/pages/privacy&data.dart';
import 'package:luma/pages/no_dream.dart';
import 'package:luma/pages/login.dart';
import 'package:luma/pages/home.dart';
import 'package:luma/pages/settings.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  await analytics.setAnalyticsCollectionEnabled(true);

  await LocalNotificationService.initialize();

  OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
  OneSignal.initialize("18186c39-655b-4823-baa7-659943301f1d");

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginPage(),
        '/home': (context) => const Home(),
        '/DreamWrite': (context) => DreamWrite(),
        '/DreamRecord': (context) => DreamRecord(),
        '/Privacy&Data': (context) => PrivacyAndData(),
        '/NoDream': (context) => NoDreamScreen(),
        '/Community': (context) => Community(),
        '/About': (context) => About(),
        '/Settings': (context) => Settings(),
        '/DreamGallery': (context) => DreamGallery(),
      },
    );
  }
}