import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/notification_provider.dart';
import '../../core/constants/app_theme.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationProvider);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(notificationProvider.notifier).markAllRead();
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (notifications.isNotEmpty)
            TextButton(
              onPressed: () => ref.read(notificationProvider.notifier).clearAll(),
              child: const Text('Tout effacer', style: TextStyle(color: Colors.white)),
            ),
        ],
      ),
      body: notifications.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_none, size: 80, color: AppTheme.textGrey),
                  SizedBox(height: 16),
                  Text('Aucune notification',
                      style: TextStyle(fontSize: 18, color: AppTheme.textGrey)),
                  SizedBox(height: 8),
                  Text('Les alertes de budget apparaîtront ici',
                      style: TextStyle(color: AppTheme.textGrey),
                      textAlign: TextAlign.center),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: notifications.length,
              itemBuilder: (ctx, i) {
                final notif = notifications[i];

                // Couleur selon le type
                Color borderColor;
                Color bgColor;
                if (notif.type == 'global') {
                  borderColor = const Color(0xFF27AE60); // vert
                  bgColor = const Color(0xFF27AE60).withValues(alpha: 0.08);
                } else if (notif.type == 'exceeded') {
                  borderColor = AppTheme.error;
                  bgColor = AppTheme.error.withValues(alpha: 0.08);
                } else {
                  borderColor = AppTheme.warning;
                  bgColor = AppTheme.warning.withValues(alpha: 0.08);
                }

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: borderColor, width: 1.2),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: borderColor.withValues(alpha: 0.15),
                      child: Text(
                        notif.type == 'global' ? '💰'
                            : notif.type == 'exceeded' ? '🚨' : '⚠️',
                        style: const TextStyle(fontSize: 20),
                      ),
                    ),
                    title: Text(notif.title,
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: borderColor)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(notif.message,
                            style: const TextStyle(fontSize: 13)),
                        const SizedBox(height: 4),
                        Text(_formatTime(notif.time),
                            style: const TextStyle(
                                color: AppTheme.textGrey, fontSize: 11)),
                      ],
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            ),
    );
  }

  String _formatTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inSeconds < 60) return 'À l\'instant';
    if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Il y a ${diff.inHours}h';
    return '${time.day}/${time.month}/${time.year}';
  }
}
