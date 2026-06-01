import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppNotification {
  final String id;
  final String title;
  final String message;
  final String type; // 'exceeded' | 'warning' | 'global'
  final DateTime time;
  bool isRead;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.time,
    this.isRead = false,
  });
}

// Clé globale pour les SnackBars
final snackbarKey = GlobalKey<ScaffoldMessengerState>();

class NotificationNotifier extends StateNotifier<List<AppNotification>> {
  NotificationNotifier() : super([]);

  // Alerte dépassement catégorie (orange/rouge)
  void addAlert({
    required String category,
    required double spent,
    required double limit,
    required double percentage,
    required bool isExceeded,
  }) {
    final notif = AppNotification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: isExceeded
          ? '🚨 Budget $category dépassé !'
          : '⚠️ Budget $category à ${percentage.toStringAsFixed(0)}%',
      message: isExceeded
          ? 'Dépensé : ${spent.toStringAsFixed(1)} / ${limit.toStringAsFixed(1)} TND'
          : 'Restant : ${(limit - spent).toStringAsFixed(1)} TND',
      type: isExceeded ? 'exceeded' : 'warning',
      time: DateTime.now(),
    );
    state = [notif, ...state];
    _showSnackBar(notif);
  }

  // ✅ Alerte dépassement budget global (vert)
  void addGlobalBudgetAlert({
    required double totalSpent,
    required double globalBudget,
  }) {
    // Éviter les doublons dans la même session
    final alreadyExists = state.any((n) =>
        n.type == 'global' &&
        DateTime.now().difference(n.time).inMinutes < 5);
    if (alreadyExists) return;

    final notif = AppNotification(
      id: 'global_${DateTime.now().millisecondsSinceEpoch}',
      title: '💰 Total dépenses dépasse le budget global !',
      message:
          'Total dépenses : ${totalSpent.toStringAsFixed(1)} TND\nBudget global : ${globalBudget.toStringAsFixed(1)} TND\nDépassement : ${(totalSpent - globalBudget).toStringAsFixed(1)} TND',
      type: 'global',
      time: DateTime.now(),
    );
    state = [notif, ...state];
    _showSnackBar(notif);
  }

  void _showSnackBar(AppNotification notif) {
    Color color;
    if (notif.type == 'exceeded') color = const Color(0xFFE74C3C);
    else if (notif.type == 'warning') color = const Color(0xFFE67E22);
    else color = const Color(0xFF27AE60); // vert pour global

    snackbarKey.currentState?.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Text(
              notif.type == 'global' ? '💰 ' : notif.type == 'exceeded' ? '🚨 ' : '⚠️ ',
              style: const TextStyle(fontSize: 18),
            ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(notif.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.white)),
                  Text(notif.message.split('\n').first,
                      style: const TextStyle(fontSize: 12, color: Colors.white70)),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: color,
        duration: const Duration(seconds: 5),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(12),
        action: SnackBarAction(
          label: 'Voir',
          textColor: Colors.white,
          onPressed: () => snackbarKey.currentState?.hideCurrentSnackBar(),
        ),
      ),
    );
  }

  void markAllRead() {
    state = state.map((n) => n..isRead = true).toList();
  }

  void clearAll() => state = [];

  int get unreadCount => state.where((n) => !n.isRead).length;
}

final notificationProvider =
    StateNotifierProvider<NotificationNotifier, List<AppNotification>>(
  (ref) => NotificationNotifier(),
);
