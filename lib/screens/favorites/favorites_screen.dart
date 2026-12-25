import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routing/route_args.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/snackbars.dart';
import '../../core/widgets/event_widgets.dart';
import '../../core/widgets/state_views.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/favorites_provider.dart';

/// Favoris lus dans SQLite : disponibles hors ligne. Glisser pour retirer.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = context.watch<FavoritesProvider>();
    final favorites = provider.favorites;

    Widget body;
    if (provider.loading && favorites.isEmpty) {
      body = LoadingView(message: l10n.commonLoading);
    } else if (favorites.isEmpty) {
      body = EmptyState(
        title: l10n.favoritesEmptyTitle,
        message: l10n.favoritesEmptyBody,
      );
    } else {
      body = ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: favorites.length,
        itemBuilder: (context, index) {
          final event = favorites[index];
          final heroTag = 'fav-${event.id}';
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Dismissible(
              key: ValueKey(event.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: AlignmentDirectional.centerEnd,
                padding: const EdgeInsetsDirectional.only(end: 24),
                decoration: BoxDecoration(
                  color: context.colors.errorContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  Icons.delete_outline_rounded,
                  color: context.colors.onErrorContainer,
                ),
              ),
              onDismissed: (_) async {
                await provider.remove(event);
                if (!context.mounted) return;
                showAppSnackBar(
                  context,
                  l10n.favoriteRemoved,
                  action: SnackBarAction(
                    label: l10n.commonUndo,
                    onPressed: () => provider.add(event),
                  ),
                );
              },
              child: EventListTile(
                event: event,
                heroTag: heroTag,
                onTap: () => Navigator.of(context).pushNamed(
                  Routes.eventDetails,
                  arguments: EventDetailsArgs(event: event, heroTag: heroTag),
                ),
              ),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.favoritesTitle)),
      body: body,
    );
  }
}
