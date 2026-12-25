import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/event.dart';
import '../../providers/favorites_provider.dart';
import '../l10n_helpers.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/snackbars.dart';
import 'app_image.dart';
import 'content_text.dart';
import 'ticket_shape.dart';

/// Carrousel « à l'affiche ». Un PageView ne connaît pas la hauteur de ses
/// pages : les talons, mis en page mais jamais dessinés, lui donnent celle de
/// la carte la plus haute, quelles que soient la langue et la taille du texte.
class FeaturedCarousel extends StatefulWidget {
  const FeaturedCarousel({
    super.key,
    required this.events,
    required this.onOpen,
  });

  final List<Event> events;

  /// Carte touchée et étiquette `Hero` de son affiche.
  final void Function(Event event, String heroTag) onOpen;

  @override
  State<FeaturedCarousel> createState() => _FeaturedCarouselState();
}

class _FeaturedCarouselState extends State<FeaturedCarousel> {
  static const _viewportFraction = 0.86;
  static const _pageStart = 16.0;
  static const _pageEnd = 4.0;

  /// Place laissée à l'ombre de la carte.
  static const _pageBottom = 10.0;

  final _controller = PageController(viewportFraction: _viewportFraction);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Stack(
        children: [
          for (final event in widget.events)
            Visibility(
              visible: false,
              maintainState: true,
              maintainAnimation: true,
              maintainSize: true,
              child: FractionallySizedBox(
                widthFactor: _viewportFraction,
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    _pageStart,
                    FeaturedEventCard.imageHeight,
                    _pageEnd,
                    _pageBottom,
                  ),
                  child: _FeaturedStub(event: event),
                ),
              ),
            ),
          Positioned.fill(
            child: PageView.builder(
              controller: _controller,
              padEnds: false,
              itemCount: widget.events.length,
              itemBuilder: (context, index) {
                final event = widget.events[index];
                final heroTag = 'featured-${event.id}';
                return Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    _pageStart,
                    0,
                    _pageEnd,
                    _pageBottom,
                  ),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: FeaturedEventCard(
                      event: event,
                      heroTag: heroTag,
                      onTap: () => widget.onOpen(event, heroTag),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Carte « à l'affiche » en forme de billet : l'affiche, la ligne de
/// découpe, puis le talon avec le titre, le lieu et le prix.
class FeaturedEventCard extends StatelessWidget {
  const FeaturedEventCard({
    super.key,
    required this.event,
    required this.heroTag,
    required this.onTap,
  });

  static const imageHeight = 190.0;

  final Event event;
  final String heroTag;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.sahra.stub,
      shape: const TicketShapeBorder(
        radius: AppTheme.radiusLarge,
        notchRadius: 13,
        notchTop: imageHeight,
      ),
      clipBehavior: Clip.antiAlias,
      elevation: 3,
      shadowColor: Colors.black.withValues(alpha: 0.3),
      surfaceTintColor: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: imageHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: heroTag,
                    child: AppNetworkImage(url: event.imageUrl),
                  ),
                  PositionedDirectional(
                    top: 14,
                    start: 14,
                    child: DateStamp(date: event.startInTunis),
                  ),
                  PositionedDirectional(
                    top: 6,
                    end: 6,
                    child: FavoriteButton(event: event, onImage: true),
                  ),
                ],
              ),
            ),
            _FeaturedStub(event: event),
          ],
        ),
      ),
    );
  }
}

/// Talon de la carte « à l'affiche ». Même structure pour toutes les cartes :
/// [PriceLabel] indique déjà qu'un événement est complet.
class _FeaturedStub extends StatelessWidget {
  const _FeaturedStub({required this.event});

  final Event event;

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DashedDivider(color: context.sahra.perforation),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ContentText(
                event.titleIn(language),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleLarge,
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(
                    Icons.place_outlined,
                    size: 16,
                    color: context.colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      Formatters.list(context, [
                        event.venue,
                        event.cityIn(language),
                      ]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  PriceLabel(event: event),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Ligne de liste : vignette, catégorie, titre, date, ville et prix.
class EventListTile extends StatelessWidget {
  const EventListTile({
    super.key,
    required this.event,
    required this.heroTag,
    required this.onTap,
    this.trailing,
  });

  final Event event;
  final String heroTag;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox.square(
                  dimension: 92,
                  child: Hero(
                    tag: heroTag,
                    child: AppNetworkImage(url: event.imageUrl),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          categoryIcon(event.category),
                          size: 14,
                          color: context.colors.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          l10n.category(event.category),
                          style: context.text.labelSmall?.copyWith(
                            color: context.colors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ContentText(
                      event.titleIn(language),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    IconLine(
                      icon: Icons.event_outlined,
                      text: Formatters.dayAndTime(context, event.startInTunis),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 2),
                    // Sur un écran étroit, le prix passe à la ligne au lieu
                    // de couper la ville.
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        children: [
                          IconLine(
                            icon: Icons.place_outlined,
                            text: event.cityIn(language),
                          ),
                          PriceLabel(event: event),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}

/// Petite carte des carrousels horizontaux (« Pour vous »).
class CompactEventCard extends StatelessWidget {
  const CompactEventCard({
    super.key,
    required this.event,
    required this.heroTag,
    required this.onTap,
  });

  final Event event;
  final String heroTag;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    return SizedBox(
      width: 210,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 16 / 10,
                child: Hero(
                  tag: heroTag,
                  child: AppNetworkImage(url: event.imageUrl),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ContentText(
                      event.titleIn(language),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    IconLine(
                      icon: Icons.event_outlined,
                      text: Formatters.list(context, [
                        Formatters.dayAndDate(context, event.startInTunis),
                        event.cityIn(language),
                      ]),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class IconLine extends StatelessWidget {
  const IconLine({
    super.key,
    required this.icon,
    required this.text,
    this.maxLines = 1,
  });

  final IconData icon;
  final String text;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodySmall?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

/// « Dès 35 DT » en laiton, ou « Complet ».
class PriceLabel extends StatelessWidget {
  const PriceLabel({super.key, required this.event});

  final Event event;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (event.isSoldOut) {
      return Text(
        l10n.soldOut,
        style: context.text.labelLarge?.copyWith(color: context.colors.error),
      );
    }
    return Text(
      l10n.priceFrom(Formatters.price(context, event.minPrice)),
      style: context.text.labelLarge?.copyWith(color: context.sahra.brass),
    );
  }
}

/// Tampon de date posé sur l'affiche : le jour en grand, le mois dessous.
class DateStamp extends StatelessWidget {
  const DateStamp({super.key, required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: context.colors.surface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            Formatters.day(context, date),
            style: context.text.headlineSmall?.copyWith(
              height: 1.05,
              color: context.colors.primary,
            ),
          ),
          Text(
            Formatters.month(context, date),
            style: context.text.labelSmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Cœur des favoris (enregistrés dans SQLite) avec un léger rebond.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.event, this.onImage = false});

  final Event event;

  /// Posé sur une photo : fond sombre translucide pour rester lisible.
  final bool onImage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final favorites = context.watch<FavoritesProvider>();
    final isFavorite = favorites.isFavorite(event.id);
    const heart = Color(0xFFE5484D);
    final Color background = onImage
        ? (isFavorite ? Colors.white : Colors.black.withValues(alpha: 0.35))
        : (isFavorite ? heart.withValues(alpha: 0.12) : Colors.transparent);
    return IconButton(
      tooltip: isFavorite ? l10n.eventRemoveFavorite : l10n.eventAddFavorite,
      onPressed: () async {
        final added = await favorites.toggle(event);
        if (!context.mounted) return;
        showAppSnackBar(
          context,
          added ? l10n.favoriteAdded : l10n.favoriteRemoved,
          kind: added ? SnackKind.success : SnackKind.info,
        );
      },
      icon: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutBack,
        padding: EdgeInsets.all(isFavorite ? 9 : 7),
        decoration: BoxDecoration(shape: BoxShape.circle, color: background),
        child: Icon(
          isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          size: 22,
          color: isFavorite
              ? heart
              : (onImage ? Colors.white : context.colors.onSurfaceVariant),
        ),
      ),
    );
  }
}

/// Filtres par catégorie : la puce choisie se remplit (AnimatedContainer).
class CategoryChips extends StatelessWidget {
  const CategoryChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final EventCategory? selected;
  final ValueChanged<EventCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (final category in [null, ...EventCategory.values])
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: _CategoryChip(
                label: category == null
                    ? l10n.categoryAll
                    : l10n.category(category),
                icon: category == null
                    ? Icons.apps_rounded
                    : categoryIcon(category),
                selected: category == selected,
                onTap: () => onSelected(category),
              ),
            ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final foreground = selected ? scheme.onPrimary : scheme.onSurface;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? scheme.primary : scheme.surface,
            borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: foreground),
              const SizedBox(width: 6),
              Text(
                label,
                style: context.text.labelMedium?.copyWith(color: foreground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 12, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.titleLarge),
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
          if (actionLabel != null && onAction != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}

/// Pastille de statut (réservation, paiement).
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(40),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: context.text.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
