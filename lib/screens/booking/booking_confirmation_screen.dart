import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routing/route_args.dart';
import '../../core/routing/routes.dart';
import '../../core/routing/shell_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/state_views.dart';
import '../../l10n/app_localizations.dart';
import '../../models/booking.dart';
import '../../services/ad_service.dart';
import '../../services/booking_repository.dart';
import '../tickets/ticket_widgets.dart';
import 'booking_widgets.dart';

/// Étape 3 : confirmation. L'animation Lottie valide la réservation, puis
/// le billet « sort de l'imprimante ». La publicité interstitielle s'affiche
/// avant d'ouvrir « Mes billets ».
class BookingConfirmationScreen extends StatefulWidget {
  const BookingConfirmationScreen({super.key, required this.args});

  final BookingConfirmationArgs args;

  @override
  State<BookingConfirmationScreen> createState() =>
      _BookingConfirmationScreenState();
}

class _BookingConfirmationScreenState extends State<BookingConfirmationScreen> {
  late final Stream<Booking?> _booking;
  Timer? _printTimer;
  bool _printed = false;

  @override
  void initState() {
    super.initState();
    _booking = context.read<BookingRepository>().watchBooking(
      widget.args.bookingId,
    );
    context.read<AdService>().preloadInterstitial();
    final reduceMotion = WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations;
    _printTimer = Timer(Duration(milliseconds: reduceMotion ? 0 : 1100), () {
      if (mounted) setState(() => _printed = true);
    });
  }

  @override
  void dispose() {
    _printTimer?.cancel();
    super.dispose();
  }

  void _backToShell(HomeTab tab) {
    context.read<ShellController>().selectTab(tab, popToRoot: true);
    Navigator.of(
      context,
    ).popUntil((route) => route.settings.name == Routes.home);
  }

  void _viewTickets() {
    context.read<AdService>().showInterstitial(
      onClosed: () {
        if (mounted) _backToShell(HomeTab.tickets);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _backToShell(HomeTab.explore);
      },
      child: Scaffold(
        body: SafeArea(
          child: StreamBuilder<Booking?>(
            stream: _booking,
            builder: (context, snapshot) {
              final booking = snapshot.data;
              // L'écran ne s'ouvre qu'après la confirmation par le serveur :
              // si le flux échoue, on ne reste pas bloqué sur l'attente (le
              // billet reste accessible depuis « Mes billets »).
              final confirmed =
                  booking?.status == BookingStatus.confirmed ||
                  snapshot.hasError;
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                children: [
                  const BookingSteps(current: 2),
                  const SizedBox(height: 8),
                  const Center(
                    child: SahraLottie('success', size: 140, repeat: false),
                  ),
                  Text(
                    confirmed
                        ? l10n.confirmationTitle
                        : l10n.confirmationPending,
                    textAlign: TextAlign.center,
                    style: context.text.headlineMedium,
                  ),
                  // « Votre billet est prêt » seulement une fois le billet
                  // émis, jamais sous le titre d'attente.
                  if (confirmed) ...[
                    const SizedBox(height: 8),
                    Text(
                      l10n.confirmationBody,
                      textAlign: TextAlign.center,
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  AnimatedSlide(
                    offset: _printed ? Offset.zero : const Offset(0, -0.08),
                    duration: const Duration(milliseconds: 650),
                    curve: Curves.easeOutCubic,
                    child: AnimatedOpacity(
                      opacity: _printed ? 1 : 0,
                      duration: const Duration(milliseconds: 500),
                      child: booking != null
                          ? TicketCard(booking: booking)
                          : snapshot.hasError
                          ? const SizedBox.shrink()
                          : const Padding(
                              padding: EdgeInsets.all(32),
                              child: LoadingView(),
                            ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _viewTickets,
                    icon: const Icon(Icons.confirmation_number_outlined),
                    label: Text(l10n.confirmationViewTickets),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => _backToShell(HomeTab.explore),
                    child: Text(l10n.confirmationBackHome),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
