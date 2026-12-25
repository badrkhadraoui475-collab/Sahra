import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routing/route_args.dart';
import '../../core/routing/routes.dart';
import '../../core/routing/shell_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/error_messages.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/state_views.dart';
import '../../l10n/app_localizations.dart';
import '../../models/booking.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/tickets_provider.dart';
import 'ticket_widgets.dart';

/// Mes billets : TabBar « À venir / Passés / Annulés ». Les billets sont
/// recopiés dans SQLite et restent consultables hors ligne.
class MyTicketsScreen extends StatelessWidget {
  const MyTicketsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tickets = context.watch<TicketsProvider>();
    // En ligne, le premier instantané vient aussi du cache de Firestore : la
    // note ne s'affiche que sans réseau.
    final offline = !context.watch<ConnectivityProvider>().isOnline;
    final upcoming = tickets.upcoming;
    final past = tickets.past;
    final cancelled = tickets.cancelled;

    // Le libellé rétrécit au lieu d'être coupé avant le nombre de billets.
    Widget tab(String title, int count) => Tab(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(count == 0 ? title : '$title ($count)'),
      ),
    );

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          leading: const ShellMenuButton(),
          title: Text(l10n.ticketsTitle),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(60),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: context.colors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: TabBar(
                  labelPadding: const EdgeInsets.symmetric(horizontal: 6),
                  tabs: [
                    tab(l10n.ticketsUpcoming, upcoming.length),
                    tab(l10n.ticketsPast, past.length),
                    tab(l10n.ticketsCancelled, cancelled.length),
                  ],
                ),
              ),
            ),
          ),
        ),
        body: Column(
          children: [
            if (tickets.fromCache && offline)
              Container(
                width: double.infinity,
                color: context.colors.secondaryContainer,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.offline_pin_rounded,
                      size: 18,
                      color: context.colors.onSecondaryContainer,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.ticketsOfflineNote,
                        style: context.text.labelMedium?.copyWith(
                          color: context.colors.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: TabBarView(
                children: [
                  _TicketList(
                    bookings: upcoming,
                    tickets: tickets,
                    emptyTitle: l10n.ticketsEmptyUpcomingTitle,
                    emptyBody: l10n.ticketsEmptyUpcomingBody,
                  ),
                  _TicketList(
                    bookings: past,
                    tickets: tickets,
                    emptyTitle: l10n.ticketsEmptyPastTitle,
                    emptyBody: l10n.ticketsEmptyPastBody,
                  ),
                  _TicketList(
                    bookings: cancelled,
                    tickets: tickets,
                    emptyTitle: l10n.ticketsEmptyCancelledTitle,
                    emptyBody: l10n.ticketsEmptyCancelledBody,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TicketList extends StatelessWidget {
  const _TicketList({
    required this.bookings,
    required this.tickets,
    required this.emptyTitle,
    required this.emptyBody,
  });

  final List<Booking> bookings;
  final TicketsProvider tickets;
  final String emptyTitle;
  final String emptyBody;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (tickets.loading && bookings.isEmpty) {
      return LoadingView(message: l10n.commonLoading);
    }
    final error = tickets.error;
    if (error != null && bookings.isEmpty) {
      return ErrorState(
        message: describeError(l10n, error),
        onRetry: tickets.retry,
      );
    }
    if (bookings.isEmpty) {
      return EmptyState(
        title: emptyTitle,
        message: emptyBody,
        actionLabel: l10n.ticketsExplore,
        onAction: () => context.read<ShellController>().selectTab(
          HomeTab.explore,
          popToRoot: true,
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final booking = bookings[index];
        final heroTag = 'ticket-${booking.id}';
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: TicketListCard(
            booking: booking,
            heroTag: heroTag,
            onTap: () => Navigator.of(context).pushNamed(
              Routes.ticketDetails,
              arguments: TicketDetailsArgs(
                bookingId: booking.id,
                booking: booking,
                heroTag: heroTag,
              ),
            ),
          ),
        );
      },
    );
  }
}
