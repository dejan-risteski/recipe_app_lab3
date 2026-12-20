import 'package:flutter/material.dart';

import '../services/notification_service.dart';

Future<void> showNotificationSheet(BuildContext context) {
  final service = NotificationService.instance;
  final messenger = ScaffoldMessenger.of(context);

  return showModalBottomSheet(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.schedule),
            title: const Text('Izberi vreme za dnevna notifikacija'),
            onTap: () async {
              Navigator.pop(ctx);
              final time = await showTimePicker(
                context: context,
                initialTime: const TimeOfDay(hour: 12, minute: 0),
              );
              if (time == null) return;
              await service.scheduleDaily(time.hour, time.minute);
              messenger.showSnackBar(
                SnackBar(
                  content: Text(
                    'Notifikacija zakazana za ${time.format(context)} sekoj den',
                  ),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.notifications_active),
            title: const Text('Isprati test notifikacija sega'),
            onTap: () async {
              Navigator.pop(ctx);
              await service.showTest();
            },
          ),
          ListTile(
            leading: const Icon(Icons.notifications_off),
            title: const Text('Iskluci dnevna notifikacija'),
            onTap: () async {
              Navigator.pop(ctx);
              await service.cancelDaily();
              messenger.showSnackBar(
                const SnackBar(
                  content: Text('Dnevnata notifikacija e iskluchena'),
                ),
              );
            },
          ),
        ],
      ),
    ),
  );
}
