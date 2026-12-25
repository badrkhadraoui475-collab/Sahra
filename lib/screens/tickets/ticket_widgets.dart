import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/l10n_helpers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/content_text.dart';
import '../../core/widgets/event_widgets.dart';
import '../../core/widgets/ticket_shape.dart';
import '../../l10n/app_localizations.dart';
import '../../models/booking.dart';

Color bookingStatusColor(BuildContext context, BookingStatus status) =>
    switch (status) {
      BookingStatus.confirmed => context.sahra.success,
      BookingStatus.pending => context.sahra.brass,
      _ => context.colors.error,
    };

/// Billet complet : affiche, informations, découpe, QR code et référence.
class TicketCard extends StatelessWidget {
  const TicketCard({super.key, required this.booking, this.heroTag});

  final Booking booking;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final sahra = context.sahra;
    final active = booking.status == BookingStatus.confirmed;
    final image = AppNetworkImage(url: booking.eventImage);

    return Card(
      color: sahra.stub,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 16 / 8,
                child: heroTag == null
                    ? image
                    : Hero(tag: heroTag!, child: image),
              ),
              PositionedDirectional(
                top: 12,
                start: 12,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: context.colors.surface,
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: StatusPill(
                    label: l10n.bookingStatus(booking.status),
                    color: bookingStatusColor(context, booking.status),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ContentText(
                  booking.titleIn(language),
                  style: context.text.headlineSmall,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _Field(
                        label: l10n.eventFormDate,
                        value: Formatters.dayAndDate(
                          context,
                          booking.eventDateInTunis,
                        ),
                      ),
                    ),
                    Expanded(
                      child: _Field(
                        label: l10n.eventFormTime,
                        value: Formatters.time(
                          context,
                          booking.eventDateInTunis,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _Field(
                  label: l10n.eventFormVenue,
                  value: Formatters.list(context, [
                    booking.venue,
                    booking.cityIn(language),
                  ]),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _Field(
                        label: l10n.ticketTier,
                        value: l10n.tier(booking.tierId),
                      ),
                    ),
                    Expanded(
                      child: _Field(
                        label: l10n.ticketQuantity,
                        value: l10n.ticketCount(booking.quantity),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _Field(label: l10n.ticketHolder, value: booking.attendee.name),
              ],
            ),
          ),
          TicketPerforation(
            background: Theme.of(context).scaffoldBackgroundColor,
            color: sahra.perforation,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
            child: Column(
              children: [
                Opacity(
                  opacity: active ? 1 : 0.25,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      // Fond blanc dans les deux thèmes : lisible par les
                      // lecteurs de QR code.
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(
                        AppTheme.radiusMedium,
                      ),
                    ),
                    child: QrImageView(
                      data: booking.qrPayload,
                      size: 180,
                      semanticsLabel: l10n.ticketQrLabel,
                      backgroundColor: Colors.white,
                      eyeStyle: const QrEyeStyle(
                        eyeShape: QrEyeShape.square,
                        color: SahraPalette.ink,
                      ),
                      dataModuleStyle: const QrDataModuleStyle(
                        dataModuleShape: QrDataModuleShape.square,
                        color: SahraPalette.ink,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  active
                      ? l10n.ticketShowAtEntrance
                      : l10n.bookingStatus(booking.status),
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text.rich(
                  _spacedReference(
                    l10n.bookingReference(booking.reference),
                    booking.reference,
                  ),
                  style: context.text.titleMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// « Réf. AB12CD34 » avec le seul code espacé : un espacement couperait les
/// liaisons entre les lettres du libellé arabe.
TextSpan _spacedReference(String text, String reference) {
  final start = text.lastIndexOf(reference);
  if (start < 0) return TextSpan(text: text);
  return TextSpan(
    children: [
      TextSpan(text: text.substring(0, start)),
      TextSpan(text: reference, style: const TextStyle(letterSpacing: 2)),
      TextSpan(text: text.substring(start + reference.length)),
    ],
  );
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.text.labelSmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(value, style: context.text.titleSmall),
      ],
    );
  }
}

/// Ligne de découpe avec deux demi-cercles de la couleur du fond, pour les
/// billets dont la hauteur dépend du contenu.
class TicketPerforation extends StatelessWidget {
  const TicketPerforation({
    super.key,
    required this.background,
    required this.color,
  });

  final Color background;
  final Color color;

  @override
  Widget build(BuildContext context) {
    Widget notch(BorderRadiusDirectional radius) => SizedBox(
      width: 12,
      height: 24,
      child: DecoratedBox(
        decoration: BoxDecoration(color: background, borderRadius: radius),
      ),
    );
    return Row(
      children: [
        notch(
          const BorderRadiusDirectional.horizontal(end: Radius.circular(12)),
        ),
        Expanded(child: DashedDivider(color: color, indent: 8)),
        notch(
          const BorderRadiusDirectional.horizontal(start: Radius.circular(12)),
        ),
      ],
    );
  }
}

/// Billet horizontal pour les listes : vignette, découpe verticale, détails.
///
/// Le texte seul fixe la hauteur (titre sur deux lignes, police agrandie) ;
/// l'affiche et la découpe s'étirent à côté. Un `IntrinsicHeight` prendrait
/// aussi la hauteur propre de l'affiche, trop grande pour un format vertical.
class TicketListCard extends StatelessWidget {
  const TicketListCard({
    super.key,
    required this.booking,
    required this.heroTag,
    required this.onTap,
  });

  static const _stubWidth = 104.0;
  static const _minHeight = 128.0;

  final Booking booking;
  final String heroTag;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    return Material(
      color: context.sahra.stub,
      shape: const TicketShapeBorder(
        axis: Axis.horizontal,
        notchTop: _stubWidth,
        notchRadius: 10,
        radius: 20,
      ),
      clipBehavior: Clip.antiAlias,
      elevation: 1,
      shadowColor: Colors.black26,
      surfaceTintColor: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: _minHeight),
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              PositionedDirectional(
                top: 0,
                bottom: 0,
                start: 0,
                width: _stubWidth,
                child: Hero(
                  tag: heroTag,
                  child: AppNetworkImage(url: booking.eventImage),
                ),
              ),
              PositionedDirectional(
                top: 0,
                bottom: 0,
                start: _stubWidth,
                child: DashedDivider(
                  color: context.sahra.perforation,
                  axis: Axis.vertical,
                  indent: 14,
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  _stubWidth + 15,
                  12,
                  14,
                  12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ContentText(
                          booking.titleIn(language),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        IconLine(
                          icon: Icons.event_outlined,
                          text: Formatters.dayAndTime(
                            context,
                            booking.eventDateInTunis,
                          ),
                          maxLines: 2,
                        ),
                        const SizedBox(height: 2),
                        IconLine(
                          icon: Icons.place_outlined,
                          text: booking.cityIn(language),
                        ),
                        const SizedBox(height: 6),
                      ],
                    ),
                    // Sur un écran étroit, le statut passe à la ligne au lieu
                    // de couper la catégorie du billet.
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Text(
                          Formatters.list(context, [
                            l10n.ticketCount(booking.quantity),
                            l10n.tier(booking.tierId),
                          ]),
                          style: context.text.labelMedium,
                        ),
                        StatusPill(
                          label: l10n.bookingStatus(booking.status),
                          color: bookingStatusColor(context, booking.status),
                        ),
                      ],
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
