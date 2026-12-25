import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/connectivity_provider.dart';
import '../theme/app_theme.dart';

/// Bandeau affiché au-dessus de la barre de navigation quand le téléphone
/// perd le réseau (AnimatedAlign + AnimatedOpacity). Sa hauteur suit le
/// message, qui passe à la ligne si la police est agrandie.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final online = context.watch<ConnectivityProvider>().isOnline;
    final scheme = context.colors;
    return ColoredBox(
      color: scheme.inverseSurface,
      child: ClipRect(
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          heightFactor: online ? 0 : 1,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 250),
            opacity: online ? 0 : 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Icon(
                    Icons.cloud_off_rounded,
                    size: 18,
                    color: scheme.onInverseSurface,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context).offlineBanner,
                      style: context.text.labelMedium?.copyWith(
                        color: scheme.onInverseSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
