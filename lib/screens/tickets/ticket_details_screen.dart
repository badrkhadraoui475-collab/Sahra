import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routing/route_args.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/error_messages.dart';
import '../../core/utils/snackbars.dart';
import '../../core/widgets/state_views.dart';
import '../../l10n/app_localizations.dart';
import '../../models/booking.dart';
import '../../providers/auth_provider.dart';
import '../../providers/connectivity_provider.dart';
import '../../services/booking_repository.dart';
import '../../services/payment_service.dart';
import 'ticket_widgets.dart';

/// Billet avec QR code. Ouvert depuis la liste (billet passé en argument)
/// ou depuis une notification push (identifiant seul : le billet est lu
/// dans Firestore, ou dans SQLite hors ligne).
class TicketDetailsScreen extends StatefulWidget {
  const TicketDetailsScreen({super.key, required this.args});

  final TicketDetailsArgs args;

  @override
  State<TicketDetailsScreen> createState() => _TicketDetailsScreenState();
}

class _TicketDetailsScreenState extends State<TicketDetailsScreen> {
  late Future<Booking?> _future;
  bool _cancelling = false;
  bool _verifying = false;

  /// Réseau disponible lors de la dernière lecture : un billet absent est
  /// alors inconnu de ce compte, et pas seulement absent du téléphone.
  bool _fetchedOnline = true;

  @override
  void initState() {
    super.initState();
    final initial = widget.args.booking;
    _future = initial != null ? Future.value(initial) : _fetch();
  }

  /// Seuls les billets du compte connecté s'affichent : une notification
  /// d'un compte précédent ne doit pas ouvrir son QR code.
  Future<Booking?> _fetch() {
    final uid = context.read<AuthProvider>().uid;
    _fetchedOnline = context.read<ConnectivityProvider>().isOnline;
    if (uid == null) return Future.value();
    return context.read<BookingRepository>().getBooking(
      uid,
      widget.args.bookingId,
    );
  }

  Future<void> _cancel(Booking booking) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.ticketCancelTitle),
        content: Text(l10n.ticketCancelBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonBack),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 44),
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.ticketCancel),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final payments = context.read<PaymentService>();
    setState(() => _cancelling = true);
    try {
      await payments.cancelBooking(booking.id);
      if (!mounted) return;
      showAppSnackBar(context, l10n.ticketCancelled, kind: SnackKind.success);
      setState(() => _future = _fetch());
    } catch (error) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        describeError(l10n, error),
        kind: SnackKind.error,
      );
    } finally {
      if (mounted) setState(() => _cancelling = false);
    }
  }

  /// Billet « en attente » : redemande au serveur de vérifier le paiement
  /// (par exemple après une coupure réseau juste après avoir payé). Sans
  /// risque : la confirmation est idempotente et ne débite jamais.
  Future<void> _verifyPayment(Booking booking) async {
    final l10n = AppLocalizations.of(context);
    final payments = context.read<PaymentService>();
    setState(() => _verifying = true);
    try {
      final status = await payments.confirm(booking.id);
      if (!mounted) return;
      if (status == BookingStatus.confirmed) {
        showAppSnackBar(
          context,
          l10n.ticketPaymentConfirmed,
          kind: SnackKind.success,
        );
      }
    } catch (error) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        describePaymentError(l10n, error),
        kind: SnackKind.error,
      );
    } finally {
      // Le statut a pu changer dans tous les cas : on relit le billet.
      if (mounted) {
        setState(() {
          _verifying = false;
          _future = _fetch();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.ticketDetailsTitle)),
      body: FutureBuilder<Booking?>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return LoadingView(message: l10n.commonLoading);
          }
          if (snapshot.hasError) {
            return ErrorState(
              message: describeError(l10n, snapshot.error!),
              onRetry: () => setState(() => _future = _fetch()),
            );
          }
          final booking = snapshot.data;
          if (booking == null) {
            return ErrorState(
              message: _fetchedOnline
                  ? l10n.ticketNotOnAccount
                  : l10n.ticketNotFound,
              onRetry: () => setState(() => _future = _fetch()),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              TicketCard(booking: booking, heroTag: widget.args.heroTag),
              // Date écrite quand le paiement aboutit, gardée après une
              // annulation : absente d'un billet en attente ou échoué.
              if (booking.confirmedAt != null) ...[
                const SizedBox(height: 16),
                Text(
                  l10n.ticketPaidWith(booking.gateway.label),
                  textAlign: TextAlign.center,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
              if (booking.status == BookingStatus.pending) ...[
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: _verifying ? null : () => _verifyPayment(booking),
                  icon: _verifying
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh_rounded),
                  label: Text(l10n.checkoutVerifyPayment),
                ),
              ],
              if (booking.canCancel) ...[
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: _cancelling ? null : () => _cancel(booking),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: context.colors.error,
                    side: BorderSide(color: context.colors.error),
                  ),
                  icon: _cancelling
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.event_busy_rounded),
                  label: Text(l10n.ticketCancel),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
