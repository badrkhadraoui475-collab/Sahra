import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n_helpers.dart';
import '../../core/routing/route_args.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/bidi.dart';
import '../../core/utils/error_messages.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/snackbars.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/content_text.dart';
import '../../core/widgets/event_widgets.dart';
import '../../core/widgets/state_views.dart';
import '../../l10n/app_localizations.dart';
import '../../models/booking.dart';
import '../../models/event.dart';
import '../../providers/auth_provider.dart';
import '../../providers/events_provider.dart';
import '../../services/booking_repository.dart';
import '../../services/demo_data.dart';
import '../../services/events_repository.dart';
import '../tickets/ticket_widgets.dart';

/// Espace organisateur (rôle `admin`) : TabBar « Événements / Réservations ».
class AdminEventsScreen extends StatefulWidget {
  const AdminEventsScreen({super.key});

  @override
  State<AdminEventsScreen> createState() => _AdminEventsScreenState();
}

class _AdminEventsScreenState extends State<AdminEventsScreen> {
  bool _importing = false;

  Future<void> _importDemo() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(l10n.adminImportTitle),
        content: Text(l10n.adminImportBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.adminImportConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final repository = context.read<EventsRepository>();
    final events = context.read<EventsProvider>();
    setState(() => _importing = true);
    try {
      final demo = await DemoData.load();
      final count = await repository.importAll(demo);
      await events.refresh();
      if (!mounted) return;
      showAppSnackBar(
        context,
        l10n.adminImportDone(count),
        kind: count > 0 ? SnackKind.success : SnackKind.info,
      );
    } catch (error) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        describeError(l10n, error),
        kind: SnackKind.error,
      );
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isAdmin = context.watch<AuthProvider>().isAdmin;
    if (!isAdmin) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.adminTitle)),
        body: EmptyState(
          lottie: 'error',
          title: l10n.adminTitle,
          message: l10n.adminForbidden,
        ),
      );
    }
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.adminTitle),
          actions: [
            IconButton(
              tooltip: l10n.adminImportDemo,
              onPressed: _importing ? null : _importDemo,
              icon: _importing
                  ? const SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.4),
                    )
                  : const Icon(Icons.cloud_download_outlined),
            ),
          ],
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
                  tabs: [
                    Tab(text: l10n.adminEvents),
                    Tab(text: l10n.adminBookings),
                  ],
                ),
              ),
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => Navigator.of(context).pushNamed(Routes.eventForm),
          icon: const Icon(Icons.add_rounded),
          label: Text(l10n.adminNewEvent),
        ),
        body: TabBarView(
          children: [
            _EventsTab(importing: _importing, onImport: _importDemo),
            const _BookingsTab(),
          ],
        ),
      ),
    );
  }
}

class _EventsTab extends StatelessWidget {
  const _EventsTab({required this.importing, required this.onImport});

  final bool importing;
  final VoidCallback onImport;

  Future<void> _delete(BuildContext context, Event event) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.adminDeleteTitle),
        content: Text(l10n.adminDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 44),
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final repository = context.read<EventsRepository>();
    final events = context.read<EventsProvider>();
    try {
      await repository.delete(event.id);
      await events.refresh();
      if (!context.mounted) return;
      showAppSnackBar(context, l10n.adminDeleted);
    } catch (error) {
      if (!context.mounted) return;
      showAppSnackBar(
        context,
        describeError(l10n, error),
        kind: SnackKind.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = context.watch<EventsProvider>();
    final language = Localizations.localeOf(context).languageCode;
    final events = [...provider.all]
      ..sort((a, b) => b.startDate.compareTo(a.startDate));

    if (provider.loading && events.isEmpty) return const LoadingView();
    if (events.isEmpty) {
      final error = provider.error;
      return Padding(
        // Place du bouton flottant, comme sous la liste.
        padding: const EdgeInsets.only(bottom: 80),
        child: error != null
            ? ErrorState(
                message: describeError(l10n, error),
                onRetry: provider.refresh,
              )
            : EmptyState(
                title: l10n.adminEmptyTitle,
                message: l10n.adminEmptyBody,
                actionLabel: importing ? null : l10n.adminImportDemo,
                onAction: importing ? null : onImport,
              ),
      );
    }
    return RefreshIndicator(
      onRefresh: provider.refresh,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        itemCount: events.length,
        itemBuilder: (context, index) {
          final event = events[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                contentPadding: const EdgeInsetsDirectional.fromSTEB(
                  12,
                  8,
                  4,
                  8,
                ),
                onTap: () => Navigator.of(context).pushNamed(
                  Routes.eventForm,
                  arguments: EventFormArgs(event: event),
                ),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: AppNetworkImage(
                    url: event.imageUrl,
                    width: 56,
                    height: 56,
                  ),
                ),
                title: ContentText(
                  event.titleIn(language),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '${Formatters.dateTime(context, event.startInTunis)}\n${l10n.adminSold(event.sold, event.capacity)}',
                ),
                isThreeLine: true,
                trailing: IconButton(
                  tooltip: l10n.commonDelete,
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () => _delete(context, event),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BookingsTab extends StatefulWidget {
  const _BookingsTab();

  @override
  State<_BookingsTab> createState() => _BookingsTabState();
}

class _BookingsTabState extends State<_BookingsTab> {
  late final Stream<List<Booking>> _stream = context
      .read<BookingRepository>()
      .watchRecentBookings();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    return StreamBuilder<List<Booking>>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return ErrorState(message: describeError(l10n, snapshot.error!));
        }
        if (!snapshot.hasData) return const LoadingView();
        final bookings = snapshot.data!;
        if (bookings.isEmpty) {
          return EmptyState(
            title: l10n.adminBookings,
            message: l10n.adminNoBookings,
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          itemCount: bookings.length,
          itemBuilder: (context, index) {
            final booking = bookings[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  title: ContentText(
                    booking.titleIn(language),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    [
                      isolate(context, booking.attendee.name),
                      Formatters.list(context, [
                        l10n.ticketCount(booking.quantity),
                        l10n.tier(booking.tierId),
                        Formatters.price(context, booking.total),
                      ]),
                    ].join('\n'),
                  ),
                  isThreeLine: true,
                  trailing: StatusPill(
                    label: l10n.bookingStatus(booking.status),
                    color: bookingStatusColor(context, booking.status),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
