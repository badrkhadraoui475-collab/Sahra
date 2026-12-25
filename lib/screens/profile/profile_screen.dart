import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routing/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/event_widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/notifications_provider.dart';
import '../../providers/tickets_provider.dart';
import '../shell/app_drawer.dart';

/// Profil : identité, chiffres clés et accès aux pages secondaires, ouvertes
/// dans le navigateur de l'onglet (navigation imbriquée).
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = context.watch<AuthProvider>();
    final tickets = context.watch<TicketsProvider>();
    final favorites = context.watch<FavoritesProvider>();
    final unread = context.select<NotificationsProvider, int>(
      (provider) => provider.unreadCount,
    );
    final profile = auth.profile;
    final navigator = Navigator.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: const ShellMenuButton(),
        title: Text(l10n.profileTitle),
        actions: const [ThemeToggleButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Center(
            child: UserAvatar(
              initials: profile?.initials ?? '?',
              photoUrl: profile?.photoUrl ?? auth.user?.photoURL,
              radius: 46,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            auth.displayName,
            textAlign: TextAlign.center,
            style: context.text.headlineSmall,
          ),
          Text(
            auth.email,
            textAlign: TextAlign.center,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          if (auth.isAdmin) ...[
            const SizedBox(height: 8),
            Center(
              child: StatusPill(
                label: l10n.profileOrganizer,
                color: context.sahra.brass,
                icon: Icons.verified_rounded,
              ),
            ),
          ],
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => navigator.pushNamed(Routes.editProfile),
            icon: const Icon(Icons.edit_outlined),
            label: Text(l10n.profileEdit),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _Stat(
                value: '${tickets.upcomingCount}',
                label: l10n.profileUpcoming,
              ),
              const SizedBox(width: 10),
              _Stat(value: '${favorites.count}', label: l10n.profileFavorites),
              const SizedBox(width: 10),
              _Stat(
                value: Formatters.price(context, tickets.totalSpent),
                label: l10n.profileSpent,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Card(
            child: Column(
              children: [
                _Link(
                  icon: Icons.favorite_border_rounded,
                  label: l10n.drawerFavorites,
                  onTap: () => navigator.pushNamed(Routes.favorites),
                ),
                _Link(
                  icon: Icons.receipt_long_outlined,
                  label: l10n.drawerPayments,
                  onTap: () => navigator.pushNamed(Routes.transactions),
                ),
                _Link(
                  icon: Icons.notifications_none_rounded,
                  label: l10n.drawerNotifications,
                  trailing: unread > 0 ? Badge(label: Text('$unread')) : null,
                  onTap: () => navigator.pushNamed(Routes.notifications),
                ),
                _Link(
                  icon: Icons.settings_outlined,
                  label: l10n.drawerSettings,
                  onTap: () => navigator.pushNamed(Routes.settings),
                ),
                if (auth.isAdmin)
                  _Link(
                    icon: Icons.dashboard_customize_outlined,
                    label: l10n.drawerOrganizer,
                    onTap: () => Navigator.of(
                      context,
                      rootNavigator: true,
                    ).pushNamed(Routes.admin),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          TextButton.icon(
            onPressed: () => confirmLogout(context),
            style: TextButton.styleFrom(foregroundColor: context.colors.error),
            icon: const Icon(Icons.logout_rounded),
            label: Text(l10n.drawerLogout),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            children: [
              FittedBox(
                child: Text(
                  value,
                  style: context.text.headlineSmall?.copyWith(
                    color: context.colors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: context.text.labelMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Link extends StatelessWidget {
  const _Link({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      trailing: trailing ?? const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}
