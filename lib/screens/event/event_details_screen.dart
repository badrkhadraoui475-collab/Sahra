import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/l10n_helpers.dart';
import '../../core/routing/route_args.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/bidi.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/content_text.dart';
import '../../core/widgets/event_widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/event.dart';
import '../../models/weather.dart';
import '../../services/ad_service.dart';
import '../../services/events_repository.dart';
import '../../services/weather_api.dart';

/// Détail d'un événement : affiche partagée (Hero), météo du jour J via
/// l'API REST Open-Meteo (FutureBuilder), places mises à jour en temps réel
/// (StreamBuilder Firestore), accès à l'artiste et à la réservation.
class EventDetailsScreen extends StatefulWidget {
  const EventDetailsScreen({super.key, required this.args});

  final EventDetailsArgs args;

  @override
  State<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  final _scroll = ScrollController();
  late Future<DailyForecast?> _weather;
  late final Stream<Event?> _live;
  late final AdService _ads;
  bool _collapsed = false;
  bool _descriptionExpanded = false;

  Event get _initial => widget.args.event;

  @override
  void initState() {
    super.initState();
    _weather = _loadWeather();
    _live = context.read<EventsRepository>().watch(_initial.id);
    _ads = context.read<AdService>();
    _scroll.addListener(() {
      final collapsed = _scroll.hasClients && _scroll.offset > 230;
      if (collapsed != _collapsed) setState(() => _collapsed = collapsed);
    });
  }

  Future<DailyForecast?> _loadWeather() async {
    if (!_initial.hasLocation) return null;
    return context.read<WeatherApi>().forecastFor(_initial);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _openMap(Event event) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${event.latitude},${event.longitude}',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Retour à la liste : point de transition pour l'interstitielle
      // automatique (une fiche sur trois, au plus toutes les 2 minutes).
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _ads.eventDetailsClosed();
      },
      child: StreamBuilder<Event?>(
        stream: _live,
        initialData: _initial,
        builder: (context, snapshot) {
          final event = snapshot.data ?? _initial;
          return Scaffold(
            body: CustomScrollView(
              controller: _scroll,
              slivers: [
                _buildAppBar(context, event),
                SliverToBoxAdapter(child: _buildBody(context, event)),
              ],
            ),
            bottomNavigationBar: _BookingBar(event: event),
          );
        },
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, Event event) {
    final language = Localizations.localeOf(context).languageCode;
    final canPop = ModalRoute.canPopOf(context) ?? false;
    return SliverAppBar(
      pinned: true,
      leading: canPop ? _BackButton(onImage: !_collapsed) : null,
      expandedHeight: 300,
      stretch: true,
      backgroundColor: context.colors.surface,
      title: AnimatedOpacity(
        opacity: _collapsed ? 1 : 0,
        duration: const Duration(milliseconds: 200),
        child: ContentText(
          event.titleIn(language),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      actions: [FavoriteButton(event: event, onImage: !_collapsed)],
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.zoomBackground],
        background: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: widget.args.heroTag,
              child: AppNetworkImage(url: event.imageUrl),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.35),
                    Colors.transparent,
                    Colors.transparent,
                  ],
                  stops: const [0, 0.35, 1],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, Event event) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final description = event.descriptionIn(language);
    final artist = event.artist;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              StatusPill(
                label: l10n.category(event.category),
                color: context.colors.primary,
                icon: categoryIcon(event.category),
              ),
              if (event.isPast)
                StatusPill(
                  label: l10n.eventPast,
                  color: context.colors.onSurfaceVariant,
                ),
              if (event.isSoldOut)
                StatusPill(label: l10n.soldOut, color: context.colors.error),
            ],
          ),
          const SizedBox(height: 12),
          ContentText(
            event.titleIn(language),
            style: context.text.headlineMedium,
          ),
          const SizedBox(height: 16),
          _InfoRow(
            icon: Icons.event_rounded,
            title: Formatters.fullDate(context, event.startInTunis),
            subtitle: Formatters.time(context, event.startInTunis),
          ),
          _InfoRow(
            icon: Icons.place_rounded,
            title: event.venue,
            subtitle: event.cityIn(language),
            // Une icône : le texte du bouton prenait la place du lieu.
            action: event.hasLocation
                ? IconButton(
                    tooltip: l10n.eventOpenMap,
                    color: context.colors.primary,
                    icon: const Icon(Icons.directions_outlined),
                    onPressed: () => _openMap(event),
                  )
                : null,
          ),
          _InfoRow(
            icon: Icons.storefront_outlined,
            title: l10n.eventOrganizer(event.organizer),
          ),
          const SizedBox(height: 12),
          _WeatherCard(
            future: _weather,
            hasLocation: event.hasLocation,
            onRetry: () => setState(() => _weather = _loadWeather()),
          ),
          const SizedBox(height: 24),
          Text(l10n.eventDetailsAbout, style: context.text.titleLarge),
          const SizedBox(height: 8),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            alignment: AlignmentDirectional.topStart,
            child: Text(
              description,
              // Une description française se lit, et s'aligne, de gauche à
              // droite même dans l'interface arabe.
              textDirection: contentDirection(context, description),
              maxLines: _descriptionExpanded ? null : 4,
              overflow: _descriptionExpanded
                  ? TextOverflow.visible
                  : TextOverflow.ellipsis,
              style: context.text.bodyLarge,
            ),
          ),
          if (description.length > 160)
            TextButton(
              onPressed: () =>
                  setState(() => _descriptionExpanded = !_descriptionExpanded),
              child: Text(
                _descriptionExpanded ? l10n.eventReadLess : l10n.eventReadMore,
              ),
            ),
          if (artist != null) ...[
            const SizedBox(height: 16),
            _ArtistCard(
              name: artist,
              onTap: () => Navigator.of(
                context,
              ).pushNamed(Routes.artist, arguments: ArtistArgs(name: artist)),
            ),
          ],
          const SizedBox(height: 24),
          Text(l10n.eventTickets, style: context.text.titleLarge),
          const SizedBox(height: 10),
          for (final tier in event.tiers) _TierRow(tier: tier),
        ],
      ),
    );
  }
}

/// Retour : sur l'affiche, le même disque sombre que [FavoriteButton], pour
/// rester lisible quelle que soit l'image.
class _BackButton extends StatelessWidget {
  const _BackButton({required this.onImage});

  final bool onImage;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: BackButton(
        style: IconButton.styleFrom(
          fixedSize: const Size.square(36),
          minimumSize: Size.zero,
          padding: EdgeInsets.zero,
          iconSize: 22,
          foregroundColor: onImage ? Colors.white : context.colors.onSurface,
          backgroundColor: onImage
              ? Colors.black.withValues(alpha: 0.35)
              : Colors.transparent,
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: context.colors.primaryContainer,
              borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
            ),
            child: Icon(icon, color: context.colors.onPrimaryContainer),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ContentText(title, style: context.text.titleMedium),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}

class _WeatherCard extends StatelessWidget {
  const _WeatherCard({
    required this.future,
    required this.hasLocation,
    required this.onRetry,
  });

  final Future<DailyForecast?> future;
  final bool hasLocation;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(l10n.weatherTitle, style: context.text.titleMedium),
                const Spacer(),
                Text(
                  'Open-Meteo',
                  style: context.text.labelSmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            FutureBuilder<DailyForecast?>(
              future: future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Center(
                      child: SizedBox.square(
                        dimension: 26,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      ),
                    ),
                  );
                }
                if (snapshot.hasError) {
                  if (snapshot.error is ForecastOutOfRange) {
                    return _WeatherMessage(
                      icon: Icons.schedule_rounded,
                      text: l10n.weatherUnavailable,
                    );
                  }
                  return _WeatherMessage(
                    icon: Icons.cloud_off_rounded,
                    text: l10n.weatherError,
                    action: TextButton(
                      onPressed: onRetry,
                      child: Text(l10n.commonRetry),
                    ),
                  );
                }
                final forecast = snapshot.data;
                if (forecast == null) {
                  return _WeatherMessage(
                    icon: Icons.location_off_outlined,
                    text: l10n.weatherNoLocation,
                  );
                }
                return Row(
                  children: [
                    Icon(
                      weatherIcon(forecast.kind),
                      size: 40,
                      color: context.sahra.brass,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.weather(forecast.kind),
                            style: context.text.titleMedium,
                          ),
                          Text(
                            '${forecast.maxTemperature.round()}° / ${forecast.minTemperature.round()}°',
                            style: context.text.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    if (forecast.rainProbability != null)
                      Text(
                        l10n.weatherRain(forecast.rainProbability!),
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _WeatherMessage extends StatelessWidget {
  const _WeatherMessage({required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: context.colors.onSurfaceVariant),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
        ?action,
      ],
    );
  }
}

class _ArtistCard extends StatelessWidget {
  const _ArtistCard({required this.name, required this.onTap});

  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      color: context.colors.secondaryContainer,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Icon(
          Icons.graphic_eq_rounded,
          color: context.colors.onSecondaryContainer,
        ),
        title: ContentText(
          name,
          style: context.text.titleMedium?.copyWith(
            color: context.colors.onSecondaryContainer,
          ),
        ),
        subtitle: Text(
          l10n.eventArtistCta,
          style: TextStyle(color: context.colors.onSecondaryContainer),
        ),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: context.colors.onSecondaryContainer,
        ),
        onTap: onTap,
      ),
    );
  }
}

class _TierRow extends StatelessWidget {
  const _TierRow({required this.tier});

  final TicketTier tier;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.tier(tier.id),
                          style: context.text.titleMedium,
                        ),
                        Text(
                          tier.isSoldOut
                              ? l10n.soldOut
                              : l10n.tierAvailability(
                                  tier.available,
                                  tier.capacity,
                                ),
                          style: context.text.bodySmall?.copyWith(
                            color: tier.isSoldOut
                                ? context.colors.error
                                : context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    Formatters.price(context, tier.price),
                    style: context.text.titleLarge?.copyWith(
                      color: context.sahra.brass,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: tier.fillRatio,
                  minHeight: 5,
                  backgroundColor: context.colors.surfaceContainerHighest,
                  color: tier.fillRatio > 0.85
                      ? context.colors.error
                      : context.colors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookingBar extends StatelessWidget {
  const _BookingBar({required this.event});

  final Event event;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canBook = !event.isPast && !event.isSoldOut;
    return Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border(top: BorderSide(color: context.colors.outlineVariant)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PriceLabel(event: event),
                  if (canBook)
                    Text(
                      l10n.seatsLeft(event.available),
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(160, 54)),
              onPressed: canBook
                  ? () => Navigator.of(context, rootNavigator: true).pushNamed(
                      Routes.booking,
                      arguments: BookingArgs(event: event),
                    )
                  : null,
              icon: const Icon(Icons.confirmation_number_outlined),
              label: Text(event.isPast ? l10n.eventPast : l10n.eventBook),
            ),
          ],
        ),
      ),
    );
  }
}
