import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/l10n_helpers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/error_messages.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/snackbars.dart';
import '../../core/widgets/buttons.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/events_provider.dart';
import '../../providers/theme_provider.dart';
import '../../services/ad_service.dart';
import '../../services/api_client.dart';
import '../../services/payment_service.dart';

/// Paramètres : thème (conservé), langue, notification et publicité de
/// test, cache.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _sendingTest = false;

  Future<void> _sendTestNotification() async {
    final l10n = AppLocalizations.of(context);
    final payments = context.read<PaymentService>();
    if (!context.read<ConnectivityProvider>().isOnline) {
      showAppSnackBar(context, l10n.errorNetwork, kind: SnackKind.error);
      return;
    }
    setState(() => _sendingTest = true);
    // Annoncé avant l'attente : le serveur patiente 5 secondes, le temps de
    // passer l'app en arrière-plan.
    showAppSnackBar(context, l10n.settingsTestNotificationScheduled);
    try {
      final sent = await payments.sendTestNotification();
      if (!mounted) return;
      if (sent == 0) {
        showAppSnackBar(
          context,
          l10n.settingsTestNotificationNotDelivered,
          kind: SnackKind.error,
        );
      }
    } catch (error) {
      if (!mounted) return;
      final tooSoon = error is ApiException && error.statusCode == 429;
      showAppSnackBar(
        context,
        tooSoon
            ? l10n.settingsTestNotificationTooSoon
            : describeNotificationError(l10n, error),
        kind: SnackKind.error,
      );
    } finally {
      if (mounted) setState(() => _sendingTest = false);
    }
  }

  /// Interstitielle de test à la demande : visible sans réservation ni
  /// paiement (identifiants de test Google).
  Future<void> _showTestAd() async {
    final l10n = AppLocalizations.of(context);
    final shown = await context.read<AdService>().showInterstitial(
      onClosed: () {},
    );
    if (!shown && mounted) {
      showAppSnackBar(context, l10n.settingsTestAdNotReady);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.watch<ThemeProvider>();
    final events = context.watch<EventsProvider>();
    final language = Localizations.localeOf(context).languageCode;
    final syncedAt = events.syncedAt;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _SectionTitle(l10n.settingsAppearance),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              // Sans icônes, et réduits si le texte est agrandi : chaque
              // choix reste sur une ligne dans les trois langues.
              child: SegmentedButton<ThemeMode>(
                showSelectedIcon: false,
                segments: [
                  for (final (mode, label) in [
                    (ThemeMode.light, l10n.themeLight),
                    (ThemeMode.dark, l10n.themeDark),
                    (ThemeMode.system, l10n.themeSystem),
                  ])
                    ButtonSegment(
                      value: mode,
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(label),
                      ),
                    ),
                ],
                selected: {theme.mode},
                onSelectionChanged: (selection) =>
                    theme.setMode(selection.first),
              ),
            ),
          ),
          _SectionTitle(l10n.settingsLanguage),
          Card(
            child: Column(
              children: [
                for (final code in const ['fr', 'en', 'ar'])
                  ListTile(
                    title: Text(l10n.languageName(code)),
                    trailing: code == language
                        ? Icon(
                            Icons.check_circle_rounded,
                            color: context.colors.primary,
                          )
                        : null,
                    onTap: () => changeLanguage(context, code),
                  ),
              ],
            ),
          ),
          _SectionTitle(l10n.settingsNotifications),
          Card(
            child: ListTile(
              leading: const Icon(Icons.notifications_active_outlined),
              title: Text(l10n.settingsTestNotification),
              subtitle: Text(l10n.settingsTestNotificationHint),
              trailing: _sendingTest
                  ? const SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.4),
                    )
                  : const Icon(Icons.send_rounded),
              onTap: _sendingTest ? null : _sendTestNotification,
            ),
          ),
          _SectionTitle(l10n.settingsAds),
          Card(
            child: ListTile(
              leading: const Icon(Icons.ad_units_outlined),
              title: Text(l10n.settingsTestAd),
              subtitle: Text(l10n.settingsTestAdHint),
              trailing: const Icon(Icons.play_circle_outline_rounded),
              onTap: _showTestAd,
            ),
          ),
          _SectionTitle(l10n.settingsOfflineData),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.storage_rounded),
                  title: Text(
                    syncedAt == null
                        ? l10n.settingsNeverSynced
                        : l10n.settingsLastSync(
                            Formatters.dateTime(context, syncedAt),
                          ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.delete_sweep_outlined),
                  title: Text(l10n.settingsClearCache),
                  onTap: () async {
                    await events.clearCache();
                    if (!context.mounted) return;
                    showAppSnackBar(context, l10n.settingsCacheCleared);
                  },
                ),
              ],
            ),
          ),
          _SectionTitle(l10n.settingsAbout),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline_rounded),
              title: Text(l10n.settingsVersion(AppConfig.version)),
              subtitle: Text(l10n.appTagline),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 20, 8, 8),
      child: Text(title, style: context.text.titleMedium),
    );
  }
}
