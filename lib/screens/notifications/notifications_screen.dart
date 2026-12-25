import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routing/route_args.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/bidi.dart';
import '../../core/utils/error_messages.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/state_views.dart';
import '../../l10n/app_localizations.dart';
import '../../models/app_notification.dart';
import '../../providers/notifications_provider.dart';

/// Boîte de réception des notifications push.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = context.watch<NotificationsProvider>();
    final items = provider.items;
    final error = provider.error;

    Widget body;
    if (provider.loading && items.isEmpty) {
      body = LoadingView(message: l10n.commonLoading);
    } else if (error != null && items.isEmpty) {
      body = ErrorState(message: describeError(l10n, error));
    } else if (items.isEmpty) {
      body = EmptyState(
        title: l10n.notificationsEmptyTitle,
        message: l10n.notificationsEmptyBody,
      );
    } else {
      body = ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: items.length,
        itemBuilder: (context, index) => _NotificationTile(
          notification: items[index],
          onTap: () {
            final notification = items[index];
            provider.markRead(notification);
            final bookingId = notification.bookingId;
            if (bookingId != null) {
              Navigator.of(context).pushNamed(
                Routes.ticketDetails,
                arguments: TicketDetailsArgs(bookingId: bookingId),
              );
            }
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notificationsTitle),
        actions: [
          if (provider.unreadCount > 0)
            IconButton(
              tooltip: l10n.notificationsMarkAllRead,
              onPressed: provider.markAllRead,
              icon: const Icon(Icons.done_all_rounded),
            ),
        ],
      ),
      body: body,
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.notification, required this.onTap});

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (notification.type) {
      AppNotification.typeBookingConfirmed => (
        Icons.confirmation_number_rounded,
        context.sahra.success,
      ),
      AppNotification.typeBookingCancelled => (
        Icons.event_busy_rounded,
        context.colors.error,
      ),
      AppNotification.typeEventReminder => (
        Icons.alarm_rounded,
        context.sahra.brass,
      ),
      _ => (Icons.notifications_rounded, context.colors.primary),
    };
    // Reçue avant un changement de langue, la notification garde la sienne :
    // son titre, toujours dans une seule langue, donne le sens des deux textes.
    final direction = contentDirection(context, notification.title);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: color.withValues(alpha: 0.14),
                  foregroundColor: color,
                  child: Icon(icon),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    // Titre et texte alignés du même côté, celui de leur langue.
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        notification.title,
                        textDirection: direction,
                        style: context.text.titleSmall?.copyWith(
                          fontWeight: notification.read
                              ? FontWeight.w500
                              : FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        notification.body,
                        textDirection: direction,
                        style: context.text.bodyMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        Formatters.dateTime(context, notification.createdAt),
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 300),
                  opacity: notification.read ? 0 : 1,
                  child: Container(
                    width: 10,
                    height: 10,
                    margin: const EdgeInsetsDirectional.only(top: 6, start: 8),
                    decoration: BoxDecoration(
                      color: context.colors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
