import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart'
    show FailureCode, StripeException;
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/l10n_helpers.dart';
import '../../core/routing/route_args.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/error_messages.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/snackbars.dart';
import '../../core/widgets/buttons.dart';
import '../../l10n/app_localizations.dart';
import '../../models/booking.dart';
import '../../models/checkout_session.dart';
import '../../services/api_client.dart';
import '../../services/payment_service.dart';
import '../tickets/ticket_widgets.dart';
import 'booking_widgets.dart';

enum _Stage { idle, preparing, paying, confirming }

/// Étape 2 : récapitulatif, choix de la passerelle (Stripe test ou Konnect
/// sandbox) et paiement. La réservation n'est confirmée qu'après
/// vérification du paiement par le serveur.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key, required this.args});

  final CheckoutArgs args;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  late final PaymentService _payments;
  late PaymentGateway _gateway = AppConfig.stripeConfigured
      ? PaymentGateway.stripe
      : PaymentGateway.konnect;
  _Stage _stage = _Stage.idle;

  CheckoutArgs get _args => widget.args;

  /// Paiement qui a peut-être abouti (PaymentSheet réussie, page Konnect
  /// encore ouverte, ou issue inconnue après une erreur). Tant qu'il est
  /// renseigné, l'écran propose de le vérifier ou de le reprendre, jamais
  /// d'en lancer un second. [PaymentService] le garde après la fermeture de
  /// l'écran.
  CheckoutSession? get _unverified => _payments.unverifiedFor(_args.event.id);

  @override
  void initState() {
    super.initState();
    _payments = context.read<PaymentService>();
  }

  /// Fin de l'action en cours. [unverified] : paiement à revérifier, ou `null`
  /// si son issue est connue.
  void _stop(
    String message, {
    CheckoutSession? unverified,
    SnackKind kind = SnackKind.error,
  }) {
    _payments.setUnverified(_args.event.id, unverified);
    if (!mounted) return;
    setState(() => _stage = _Stage.idle);
    showAppSnackBar(context, message, kind: kind);
  }

  void _openConfirmation(String bookingId) {
    _payments.setUnverified(_args.event.id, null);
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      Routes.bookingConfirmation,
      (route) => route.settings.name == Routes.home,
      arguments: BookingConfirmationArgs(bookingId: bookingId),
    );
  }

  /// Message quand l'issue reste inconnue : la cause si elle est côté
  /// téléphone (réseau, délai, session), sinon l'explication de la
  /// vérification différée.
  String _unverifiedMessage(AppLocalizations l10n, Object error) =>
      error is ApiException &&
          (error.type == ApiErrorType.network ||
              error.type == ApiErrorType.timeout ||
              error.type == ApiErrorType.unauthorized)
      ? describeError(l10n, error)
      : l10n.checkoutVerificationUnavailable;

  /// Nouvelle commande, puis ouverture de la passerelle choisie.
  Future<void> _pay() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _stage = _Stage.preparing);
    final CheckoutSession session;
    try {
      session = await _payments.startCheckout(
        eventId: _args.event.id,
        tierId: _args.tier.id,
        quantity: _args.quantity,
        attendee: _args.attendee,
        gateway: _gateway,
      );
    } catch (error) {
      final message = describePaymentError(l10n, error);
      if (error is! ApiException || error.data['bookingId'] is! String) {
        _stop(message);
        return;
      }
      // Paiement précédent pour cet événement (application fermée, réponse
      // perdue) : le serveur renvoie sa réservation au lieu d'en créer une.
      final previous = CheckoutSession.fromJson(error.data);
      if (error.serverCode == 'booking_already_paid') {
        _openConfirmation(previous.bookingId);
        if (mounted) showAppSnackBar(context, message);
      } else {
        _stop(message, unverified: previous);
      }
      return;
    }
    if (mounted) await _openGateway(session);
  }

  /// Ouvre la PaymentSheet ou la page Konnect, puis fait vérifier le paiement.
  /// Reprendre un paiement Konnect rouvre la même page : il ne peut pas être
  /// débité deux fois.
  Future<void> _openGateway(CheckoutSession session) async {
    final l10n = AppLocalizations.of(context);
    // À vérifier dès que la passerelle est ouverte, quoi qu'il arrive ensuite.
    _payments.setUnverified(_args.event.id, session);
    setState(() => _stage = _Stage.paying);
    final bool paid;
    try {
      if (session.gateway == PaymentGateway.stripe) {
        paid = await _payments.payWithStripe(
          session,
          brightness: Theme.of(context).brightness,
        );
      } else {
        // Sans argument de type : les routes nommées sont des Route<dynamic>,
        // un pushNamed<bool> lèverait une TypeError avant d'ouvrir la page.
        final returned = await Navigator.of(context).pushNamed(
          Routes.konnectPayment,
          arguments: KonnectPaymentArgs(session: session),
        );
        paid = returned == true;
      }
    } on StripeException catch (error) {
      // Le texte du SDK suit la langue du téléphone, pas celle de l'app.
      debugPrint('Stripe ${error.error.code} : ${error.error.message}');
      // Le paiement a pu aboutir juste avant l'erreur (coupure réseau) : le
      // serveur annule le PaymentIntent puis vérifie.
      await _abandon(
        session,
        l10n,
        reason: 'stripe_error',
        message: error.error.code == FailureCode.Timeout
            ? l10n.errorTimeout
            : l10n.checkoutFailed,
      );
      return;
    } catch (error) {
      // Erreur avant la fin du paiement : la réservation « pending » est
      // libérée tout de suite plutôt qu'à son expiration.
      await _abandon(
        session,
        l10n,
        reason: 'client_error',
        message: describePaymentError(l10n, error),
      );
      return;
    }
    if (!paid) {
      await _abandon(
        session,
        l10n,
        reason: 'cancelled',
        message: l10n.checkoutCancelled,
        kind: SnackKind.info,
      );
    } else if (mounted) {
      await _confirm(session);
    }
  }

  /// Fait vérifier le paiement et confirmer la réservation par le serveur
  /// (`/confirm` est idempotent). Une réponse non définitive (réseau, délai,
  /// passerelle injoignable) garde le paiement à vérifier.
  Future<void> _confirm(CheckoutSession session) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _stage = _Stage.confirming);
    final BookingStatus status;
    try {
      status = await _payments.confirmWithRetry(session.bookingId);
    } catch (error) {
      if (error is ApiException &&
          error.serverCode == 'payment_not_completed') {
        // Toujours pas payé après plusieurs vérifications.
        await _abandon(
          session,
          l10n,
          reason: 'not_completed',
          message: l10n.checkoutNotCompleted,
        );
      } else if (error is ApiException && PaymentService.isConclusive(error)) {
        // Complet, réservation close… : plus rien à vérifier.
        _stop(describePaymentError(l10n, error));
      } else {
        _stop(_unverifiedMessage(l10n, error), unverified: session);
      }
      return;
    }
    if (status == BookingStatus.confirmed) {
      _openConfirmation(session.bookingId);
    } else {
      _stop(l10n.checkoutVerificationUnavailable, unverified: session);
    }
  }

  /// Paiement non terminé : le serveur le revérifie avant de libérer la
  /// réservation. Sans réponse claire (`null`), ou s'il peut encore aboutir
  /// (`pending` : débit en cours, page Konnect encore ouverte), il reste à
  /// vérifier. [message] : la réservation est libérée, rien n'est débité.
  Future<void> _abandon(
    CheckoutSession session,
    AppLocalizations l10n, {
    required String reason,
    required String message,
    SnackKind kind = SnackKind.error,
  }) async {
    final status = await _payments.abandon(session.bookingId, reason: reason);
    if (status == BookingStatus.confirmed) {
      _openConfirmation(session.bookingId);
    } else if (status == null || status == BookingStatus.pending) {
      _stop(
        status != null && session.payUrl != null
            ? l10n.checkoutKonnectPending
            : l10n.checkoutVerificationUnavailable,
        unverified: session,
      );
    } else {
      _stop(message, kind: kind);
    }
  }

  String _buttonLabel(AppLocalizations l10n) => switch (_stage) {
    _Stage.preparing => l10n.checkoutPreparing,
    _Stage.confirming => l10n.checkoutConfirming,
    _ when _unverified != null => l10n.checkoutVerifyPayment,
    _ => l10n.checkoutPay(Formatters.price(context, _args.total)),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final busy = _stage != _Stage.idle;
    final unverified = _unverified;
    // Paiement peut-être déjà fait : plus de changement de passerelle.
    final locked = busy || unverified != null;
    final gateway = unverified?.gateway ?? _gateway;
    final euros = Formatters.money(
      context,
      _args.total / AppConfig.displayTndPerEur,
      'EUR',
    );
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.checkoutTitle)),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            const BookingSteps(current: 1),
            const SizedBox(height: 24),
            Text(l10n.checkoutSummary, style: context.text.titleLarge),
            const SizedBox(height: 12),
            _SummaryTicket(args: _args),
            const SizedBox(height: 28),
            Text(l10n.checkoutMethod, style: context.text.titleLarge),
            const SizedBox(height: 12),
            SelectableOption(
              selected: gateway == PaymentGateway.stripe,
              leading: const Icon(Icons.credit_card_rounded),
              title: l10n.checkoutStripe,
              subtitle: AppConfig.stripeConfigured
                  ? l10n.checkoutStripeHint('≈ $euros')
                  : l10n.checkoutStripeMissing,
              onTap: AppConfig.stripeConfigured && !locked
                  ? () => setState(() => _gateway = PaymentGateway.stripe)
                  : null,
            ),
            SelectableOption(
              selected: gateway == PaymentGateway.konnect,
              leading: const Icon(Icons.account_balance_wallet_outlined),
              title: l10n.checkoutKonnect,
              subtitle: l10n.checkoutKonnectHint,
              onTap: locked
                  ? null
                  : () => setState(() => _gateway = PaymentGateway.konnect),
            ),
            const SizedBox(height: 8),
            _Notice(
              icon: Icons.science_outlined,
              text: gateway == PaymentGateway.stripe
                  ? l10n.checkoutTestModeStripe
                  : l10n.checkoutTestModeKonnect,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  size: 16,
                  color: context.colors.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.checkoutSecure,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: busy && _stage != _Stage.paying
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const LinearProgressIndicator(),
                      const SizedBox(height: 10),
                      Text(_buttonLabel(l10n)),
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (unverified != null && !busy) ...[
                        _Notice(
                          icon: Icons.hourglass_top_rounded,
                          text: unverified.payUrl != null
                              ? l10n.checkoutKonnectPending
                              : l10n.checkoutPaymentUnverified,
                        ),
                        const SizedBox(height: 10),
                      ],
                      LoadingButton(
                        label: _buttonLabel(l10n),
                        loading: busy,
                        icon: unverified != null
                            ? Icons.refresh_rounded
                            : Icons.lock_rounded,
                        onPressed: unverified != null
                            ? () => _confirm(unverified)
                            : _pay,
                      ),
                      if (unverified?.payUrl != null && !busy)
                        TextButton(
                          onPressed: () => _openGateway(unverified!),
                          child: Text(l10n.checkoutResumePayment),
                        ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Encadré d'information : mode test, ou paiement à revérifier.
class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.colors.secondaryContainer,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: context.colors.onSecondaryContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryTicket extends StatelessWidget {
  const _SummaryTicket({required this.args});

  final CheckoutArgs args;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sahra = context.sahra;
    return Card(
      color: sahra.stub,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: BookingEventSummary(event: args.event),
          ),
          TicketPerforation(
            background: Theme.of(context).scaffoldBackgroundColor,
            color: sahra.perforation,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
            child: Column(
              children: [
                _Line(
                  label: '${l10n.tier(args.tier.id)} × ${args.quantity}',
                  value: Formatters.price(context, args.tier.price),
                ),
                const SizedBox(height: 6),
                _Line(label: l10n.ticketHolder, value: args.attendee.name),
                const Divider(height: 24),
                _Line(
                  label: l10n.bookingTotal,
                  value: Formatters.price(context, args.total),
                  emphasize: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    // Un nom long passe sous son libellé, sans déborder ni le repousser.
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        children: [
          Text(
            label,
            style: emphasize
                ? context.text.titleMedium
                : context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
          ),
          Text(
            value,
            style: emphasize
                ? context.text.titleLarge?.copyWith(color: context.sahra.brass)
                : context.text.bodyMedium,
          ),
        ],
      ),
    );
  }
}
