import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/notifications_provider.dart';
import '../routing/routes.dart';

/// Cloche avec le nombre de notifications non lues.
class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context) {
    final unread = context.select<NotificationsProvider, int>(
      (provider) => provider.unreadCount,
    );
    return IconButton(
      tooltip: AppLocalizations.of(context).notificationsTooltip,
      onPressed: () => Navigator.of(context).pushNamed(Routes.notifications),
      icon: Badge(
        isLabelVisible: unread > 0,
        label: Text('$unread'),
        child: const Icon(Icons.notifications_none_rounded),
      ),
    );
  }
}
