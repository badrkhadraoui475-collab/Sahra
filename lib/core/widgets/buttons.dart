import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/theme_provider.dart';
import '../l10n_helpers.dart';
import '../routing/shell_controller.dart';

/// Bouton principal qui affiche un CircularProgressIndicator pendant
/// l'action et ignore les appuis répétés.
class LoadingButton extends StatelessWidget {
  const LoadingButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AbsorbPointer(
      absorbing: loading,
      child: FilledButton(
        onPressed: onPressed,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: loading
              ? SizedBox.square(
                  key: const ValueKey('loading'),
                  dimension: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: scheme.onPrimary,
                  ),
                )
              : Row(
                  key: const ValueKey('label'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 20),
                      const SizedBox(width: 10),
                    ],
                    Flexible(
                      child: Text(label, overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Bouton soleil / lune : change le thème, conservé à la réouverture.
class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final dark = theme.isDark(context);
    return IconButton(
      tooltip: AppLocalizations.of(context).themeToggleTooltip,
      onPressed: () => theme.toggle(context),
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        transitionBuilder: (child, animation) => RotationTransition(
          turns: Tween<double>(begin: 0.6, end: 1).animate(animation),
          child: FadeTransition(opacity: animation, child: child),
        ),
        child: Icon(
          dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          key: ValueKey(dark),
        ),
      ),
    );
  }
}

/// Change la langue de l'interface et l'enregistre dans le profil (pour les
/// notifications envoyées par le serveur).
Future<void> changeLanguage(BuildContext context, String code) async {
  final localeProvider = context.read<LocaleProvider>();
  final auth = context.read<AuthProvider>();
  await localeProvider.setLocale(Locale(code));
  await auth.saveLocale(code);
}

class LanguageMenuButton extends StatelessWidget {
  const LanguageMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final current = Localizations.localeOf(context).languageCode;
    return PopupMenuButton<String>(
      tooltip: l10n.languageTooltip,
      icon: const Icon(Icons.translate_rounded),
      onSelected: (code) => changeLanguage(context, code),
      itemBuilder: (context) => [
        for (final code in const ['fr', 'en', 'ar'])
          CheckedPopupMenuItem(
            value: code,
            checked: code == current,
            child: Text(l10n.languageName(code)),
          ),
      ],
    );
  }
}

/// Bouton « menu » des écrans racines d'onglet : ouvre le Drawer de la
/// coquille principale (le Scaffold parent).
class ShellMenuButton extends StatelessWidget {
  const ShellMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: AppLocalizations.of(context).menuOpen,
      icon: const Icon(Icons.menu_rounded),
      onPressed: () => context.read<ShellController>().openDrawer(),
    );
  }
}
