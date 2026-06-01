import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// Service pour afficher les notifications push locales
// Sur Web → désactivé (non supporté par flutter_local_notifications)
class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    if (kIsWeb) return;

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const settings = InitializationSettings(
        android: androidSettings, iOS: iosSettings);
    await _plugin.initialize(settings);
  }

  static Future<void> showWarning(String category, double percentage) async {
    if (kIsWeb) return;
    await _plugin.show(
      1,
      '⚠️ Budget $category',
      'Vous avez consommé ${percentage.toStringAsFixed(0)}% de votre budget $category',
      NotificationDetails(
        android: AndroidNotificationDetails(
          'budget_warning',
          'Avertissement Budget',
          importance: Importance.high,
          priority: Priority.high,
          color: Colors.orange,
        ),
      ),
    );
  }

  static Future<void> showExceeded(
      String category, double spent, double limit) async {
    if (kIsWeb) return;
    await _plugin.show(
      2,
      '🚨 Budget $category dépassé !',
      '${spent.toStringAsFixed(1)} / ${limit.toStringAsFixed(1)} TND',
      NotificationDetails(
        android: AndroidNotificationDetails(
          'budget_exceeded',
          'Dépassement Budget',
          importance: Importance.max,
          priority: Priority.max,
          color: Colors.red,
        ),
      ),
    );
  }
}
