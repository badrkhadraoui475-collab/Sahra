import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routing/route_args.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/error_messages.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/banner_ad_widget.dart';
import '../../core/widgets/brand.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/event_widgets.dart';
import '../../core/widgets/notification_bell.dart';
import '../../core/widgets/state_views.dart';
import '../../l10n/app_localizations.dart';
import '../../models/event.dart';
import '../../providers/auth_provider.dart';
import '../../providers/events_provider.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/tickets_provider.dart';
import '../../services/recommendation_service.dart';

/// Accueil : recherche, catégories, événements à l'affiche, recommandations
/// « Pour vous » et liste complète. Bannière publicitaire en bas.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _search = TextEditingController();
  Timer? _debounce;

  static const _recommender = RecommendationService();

  @override
  void initState() {
    super.initState();
    _search.text = context.read<EventsProvider>().query;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) context.read<EventsProvider>().setQuery(value);
    });
  }

  void _clearFilters() {
    // Une frappe récente ne doit pas réappliquer l'ancienne recherche.
    _debounce?.cancel();
    _search.clear();
    context.read<EventsProvider>().clearFilters();
    setState(() {});
  }

  void _open(Event event, String heroTag) {
    context.read<EventsProvider>().markViewed(event.id);
    Navigator.of(context).pushNamed(
      Routes.eventDetails,
      arguments: EventDetailsArgs(event: event, heroTag: heroTag),
    );
  }

  String _greeting(AppLocalizations l10n, String name) {
    final hour = DateTime.now().hour;
    final text = hour < 12
        ? l10n.greetingMorning(name)
        : hour < 18
        ? l10n.greetingAfternoon(name)
        : l10n.greetingEvening(name);
    return text.trim();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final events = context.watch<EventsProvider>();
    final auth = context.watch<AuthProvider>();
    final favorites = context.watch<FavoritesProvider>();
    final tickets = context.watch<TicketsProvider>();

    final booked = tickets.bookedEventIds
        .map(events.byId)
        .whereType<Event>()
        .toList();
    final recommendations = _recommender.recommend(
      catalog: events.upcoming,
      booked: booked,
      liked: favorites.favorites,
      viewed: events.viewedEvents.take(8).toList(),
    );

    return Scaffold(
      appBar: AppBar(
        leading: const ShellMenuButton(),
        titleSpacing: 0,
        title: const SahraLogo(size: 26),
        actions: const [NotificationBell(), ThemeToggleButton()],
      ),
      bottomNavigationBar: const BannerAdWidget(),
      body: RefreshIndicator(
        onRefresh: events.refresh,
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: _buildHeader(context, l10n, auth, events),
            ),
            ..._buildContent(context, l10n, auth, events, recommendations),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    AppLocalizations l10n,
    AuthProvider auth,
    EventsProvider events,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
          child: Text(
            _greeting(l10n, auth.firstName),
            style: context.text.headlineLarge,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 2, 20, 16),
          child: Text(
            l10n.exploreSubtitle,
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _search,
            onChanged: _onSearchChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l10n.searchHint,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: l10n.clearSearch,
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _search.clear();
                        _onSearchChanged('');
                      },
                    ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        CategoryChips(
          selected: events.category,
          onSelected: events.setCategory,
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  List<Widget> _buildContent(
    BuildContext context,
    AppLocalizations l10n,
    AuthProvider auth,
    EventsProvider events,
    List<Event> recommendations,
  ) {
    if (events.loading && events.all.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: LoadingView(message: l10n.commonLoading),
        ),
      ];
    }
    final error = events.error;
    if (error != null && events.all.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: ErrorState(
            message: describeError(l10n, error),
            onRetry: events.refresh,
          ),
        ),
      ];
    }
    if (events.upcoming.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyState(
            title: l10n.exploreEmptyTitle,
            message: l10n.exploreEmptyBody,
            actionLabel: auth.isAdmin ? l10n.adminImportDemo : null,
            onAction: auth.isAdmin
                ? () => Navigator.of(
                    context,
                    rootNavigator: true,
                  ).pushNamed(Routes.admin)
                : null,
          ),
        ),
      ];
    }

    final filtered = events.filtered;
    final featured = events.featured;
    final syncedAt = events.syncedAt;
    return [
      if (events.fromCache && syncedAt != null)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Row(
              children: [
                Icon(
                  Icons.cloud_off_rounded,
                  size: 16,
                  color: context.colors.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.exploreCachedData(
                      Formatters.dateTime(context, syncedAt),
                    ),
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      if (!events.hasFilters && featured.isNotEmpty)
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(title: l10n.exploreFeatured),
              FeaturedCarousel(events: featured, onOpen: _open),
            ],
          ),
        ),
      if (!events.hasFilters && recommendations.isNotEmpty)
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: l10n.exploreForYou,
                subtitle: l10n.exploreForYouHint,
              ),
              // Six cartes au plus : une Row prend la hauteur du texte, un
              // ListView horizontal imposerait une hauteur fixe.
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final event in recommendations)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          end: 12,
                          bottom: 8,
                        ),
                        child: CompactEventCard(
                          event: event,
                          heroTag: 'reco-${event.id}',
                          onTap: () => _open(event, 'reco-${event.id}'),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      SliverToBoxAdapter(
        child: SectionHeader(
          title: events.hasFilters
              ? l10n.exploreResults(filtered.length)
              : l10n.exploreUpcoming,
          actionLabel: events.hasFilters ? l10n.exploreClearFilters : null,
          onAction: events.hasFilters ? _clearFilters : null,
        ),
      ),
      if (filtered.isEmpty)
        SliverToBoxAdapter(
          child: EmptyState(
            compact: true,
            title: l10n.exploreNoResultsTitle,
            message: l10n.exploreNoResultsBody,
            actionLabel: l10n.exploreClearFilters,
            onAction: _clearFilters,
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          sliver: SliverList.builder(
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              final event = filtered[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: EventListTile(
                  event: event,
                  heroTag: 'list-${event.id}',
                  onTap: () => _open(event, 'list-${event.id}'),
                ),
              );
            },
          ),
        ),
    ];
  }
}
