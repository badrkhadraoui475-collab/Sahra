import 'package:flutter/material.dart';

import '../core/widgets/state_views.dart';
import '../l10n/app_localizations.dart';

/// Route inconnue ou arguments manquants.
class UnknownRouteScreen extends StatelessWidget {
  const UnknownRouteScreen({super.key, this.name});

  final String? name;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(),
      body: EmptyState(
        lottie: 'error',
        title: l10n.errorNotFound,
        message: name ?? '',
        actionLabel: l10n.commonBack,
        onAction: () => Navigator.of(context).maybePop(),
      ),
    );
  }
}
