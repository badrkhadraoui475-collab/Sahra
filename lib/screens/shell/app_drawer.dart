import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routing/routes.dart';
import '../../core/routing/shell_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/error_messages.dart';
import '../../core/utils/snackbars.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/buttons.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notifications_provider.dart';
import '../../providers/theme_provider.dart';

/// Menu latéral (Drawer) : onglets, pages secondaires, thème, langue.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = context.watch<AuthProvider>();
    final shell = context.read<ShellController>();
    final theme = context.watch<ThemeProvider>();
    final unread = context.select<NotificationsProvider, int>(
      (provider) => provider.unreadCount,
    );

    void goToTab(HomeTab tab) {
      shell
        ..closeDrawer()
        ..selectTab(tab, popToRoot: true);
    }

    void open(String route) {
      shell.closeDrawer();
      Navigator.of(context, rootNavigator: true).pushNamed(route);
    }

    Widget item(
      IconData icon,
      String label,
      VoidCallback onTap, {
      bool selected = false,
      Widget? trailing,
    }) {
      return ListTile(
        leading: Icon(icon),
        title: Text(label),
        selected: selected,
        selectedTileColor: context.colors.primaryContainer.withValues(
          alpha: 0.6,
        ),
        trailing: trailing,
        onTap: onTap,
      );
    }

    return Drawer(
      child: Column(
        children: [
          _DrawerHeader(auth: auth),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                item(
                  Icons.explore_outlined,
                  l10n.navExplore,
                  () => goToTab(HomeTab.explore),
                  selected: shell.tab == HomeTab.explore,
                ),
                item(
                  Icons.confirmation_number_outlined,
                  l10n.ticketsTitle,
                  () => goToTab(HomeTab.tickets),
                  selected: shell.tab == HomeTab.tickets,
                ),
                item(
                  Icons.auto_awesome_outlined,
                  l10n.assistantTitle,
                  () => goToTab(HomeTab.assistant),
                  selected: shell.tab == HomeTab.assistant,
                ),
                item(
                  Icons.person_outline_rounded,
                  l10n.profileTitle,
                  () => goToTab(HomeTab.profile),
                  selected: shell.tab == HomeTab.profile,
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Divider(),
                ),
                item(
                  Icons.favorite_border_rounded,
                  l10n.drawerFavorites,
                  () => open(Routes.favorites),
                ),
                item(
                  Icons.notifications_none_rounded,
                  l10n.drawerNotifications,
                  () => open(Routes.notifications),
                  trailing: unread > 0 ? Badge(label: Text('$unread')) : null,
                ),
                item(
                  Icons.receipt_long_outlined,
                  l10n.drawerPayments,
                  () => open(Routes.transactions),
                ),
                item(
                  Icons.settings_outlined,
                  l10n.drawerSettings,
                  () => open(Routes.settings),
                ),
                if (auth.isAdmin)
                  item(
                    Icons.dashboard_customize_outlined,
                    l10n.drawerOrganizer,
                    () => open(Routes.admin),
                  ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Divider(),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: Text(l10n.drawerDarkMode),
                  value: theme.isDark(context),
                  onChanged: (dark) =>
                      theme.setMode(dark ? ThemeMode.dark : ThemeMode.light),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: LanguageSegmentedButton(),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: ListTile(
                leading: Icon(
                  Icons.logout_rounded,
                  color: context.colors.error,
                ),
                title: Text(
                  l10n.drawerLogout,
                  style: TextStyle(color: context.colors.error),
                ),
                onTap: () => confirmLogout(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader({required this.auth});

  final AuthProvider auth;

  @override
  Widget build(BuildContext context) {
    final profile = auth.profile;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: SahraPalette.nuit,
        border: Border(
          bottom: BorderSide(color: context.sahra.brass, width: 3),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.paddingOf(context).top + 20,
        20,
        20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UserAvatar(
            initials: profile?.initials ?? '?',
            photoUrl: profile?.photoUrl ?? auth.user?.photoURL,
            radius: 30,
          ),
          const SizedBox(height: 14),
          Text(
            auth.displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.titleLarge?.copyWith(color: Colors.white),
          ),
          Text(
            auth.email,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodySmall?.copyWith(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

/// FR / EN / ع : change la langue (et le sens de lecture pour l'arabe).
class LanguageSegmentedButton extends StatelessWidget {
  const LanguageSegmentedButton({super.key});

  @override
  Widget build(BuildContext context) {
    final current = Localizations.localeOf(context).languageCode;
    return SegmentedButton<String>(
      showSelectedIcon: false,
      segments: const [
        ButtonSegment(value: 'fr', label: Text('FR')),
        ButtonSegment(value: 'en', label: Text('EN')),
        ButtonSegment(value: 'ar', label: Text('عربي')),
      ],
      selected: {current},
      onSelectionChanged: (selection) =>
          changeLanguage(context, selection.first),
    );
  }
}

Future<void> confirmLogout(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.logoutConfirmTitle),
      content: Text(l10n.logoutConfirmBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          child: Text(l10n.drawerLogout),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  final navigator = Navigator.of(context, rootNavigator: true);
  final auth = context.read<AuthProvider>();
  // Indicateur bloquant pendant la déconnexion (quelques secondes au plus
  // hors ligne). Il part avec les autres routes quand la coquille ouvre
  // l'écran de connexion : MainShell le fait à chaque fin de session, y
  // compris une session révoquée par Firebase.
  unawaited(
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PopScope(
        canPop: false,
        child: Center(child: CircularProgressIndicator()),
      ),
    ),
  );
  try {
    await auth.signOut();
  } catch (error) {
    navigator.pop();
    if (!context.mounted) return;
    showAppSnackBar(context, describeError(l10n, error), kind: SnackKind.error);
  }
}
