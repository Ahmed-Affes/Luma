import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class LocalNotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

///////////////////////////
  static Future<void> initialize() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    final DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    final InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
    );
    await _notificationsPlugin.initialize(initializationSettings);
  }
  ///////////////////////////
  static Future<void> showDreamReadyNotification() async {
    if (!await generationTrue()) return;
    const AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
      'dream_channel',                    
      'Dream Generation',                
      channelDescription: 'Notifications when AI dream generation finishes',
      importance: Importance.high,
      priority: Priority.high,
    );
    const NotificationDetails notificationDetails =
        NotificationDetails(android: androidNotificationDetails);

    await _notificationsPlugin.show(
      0,                                 
      'Dream Ready! 🌙',                 
      'Your AI generation is complete ✨',
      notificationDetails,           
    );
  }
   //------------------
  static Future<bool> generationTrue() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('settings')
          .doc('preferences')
          .get();
      return doc.data()?['notificationEnabled'] ?? true;
    } catch (_) {
      return true;
    }
  }
}