import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/l10n_helpers.dart';
import '../../core/routing/route_args.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/phone_field.dart';
import '../../l10n/app_localizations.dart';
import '../../models/booking.dart';
import '../../models/event.dart';
import '../../providers/auth_provider.dart';
import '../../services/events_repository.dart';
import 'booking_widgets.dart';

/// Étape 1 : type de billet, quantité et titulaire (formulaire validé).
class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key, required this.args});

  final BookingArgs args;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _quantityField = GlobalKey<FormFieldState<int>>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  late final Stream<Event?> _live;
  TicketTier? _tier;
  int _quantity = 1;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    final profile = auth.profile;
    _name = TextEditingController(text: auth.displayName);
    _email = TextEditingController(text: auth.email);
    _phone = TextEditingController(
      text: profile?.phone?.replaceFirst('+216', ''),
    );
    _live = context.read<EventsRepository>().watch(widget.args.event.id);
    _tier = widget.args.event.tiers
        .where((tier) => !tier.isSoldOut)
        .firstOrNull;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  int _maxFor(TicketTier? tier) =>
      math.max(1, math.min(AppConfig.maxTicketsPerOrder, tier?.available ?? 1));

  void _continue(Event event) {
    setState(() => _submitted = true);
    if (!validateForm(_formKey)) return;
    final tier = event.tickets[_tier!.id] ?? _tier!;
    Navigator.of(context).pushNamed(
      Routes.checkout,
      arguments: CheckoutArgs(
        event: event,
        tier: tier,
        quantity: _quantity,
        attendee: Attendee(
          name: _name.text.trim(),
          email: _email.text.trim(),
          phone: Validators.normalizePhone(_phone.text),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final validators = Validators.of(context);
    return StreamBuilder<Event?>(
      stream: _live,
      initialData: widget.args.event,
      builder: (context, snapshot) {
        final event = snapshot.data ?? widget.args.event;
        final selected = _tier == null ? null : event.tickets[_tier!.id];
        final max = _maxFor(selected);
        return Scaffold(
          appBar: AppBar(title: Text(l10n.bookingTitle)),
          body: Form(
            key: _formKey,
            autovalidateMode: _submitted
                ? AutovalidateMode.onUserInteraction
                : AutovalidateMode.disabled,
            // Pas de ListView : il démonte les champs loin de l'écran, que la
            // validation ignorerait (téléphone vide sur un petit écran).
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              // Le clavier couvre le bouton « Continuer » et le pavé
              // téléphonique d'iOS n'a pas de touche « OK » : faire glisser
              // la page le ferme.
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const BookingSteps(current: 0),
                  const SizedBox(height: 24),
                  BookingEventSummary(event: event),
                  const SizedBox(height: 28),
                  Text(l10n.bookingChooseTier, style: context.text.titleLarge),
                  const SizedBox(height: 10),
                  FormField<String>(
                    initialValue: _tier?.id,
                    validator: (id) {
                      final tier = id == null ? null : event.tickets[id];
                      return tier == null || tier.isSoldOut
                          ? l10n.validationTierRequired
                          : null;
                    },
                    builder: (field) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final tier in event.tiers)
                          SelectableOption(
                            selected: field.value == tier.id,
                            title: l10n.tier(tier.id),
                            subtitle: tier.isSoldOut
                                ? l10n.soldOut
                                : l10n.seatsLeft(tier.available),
                            trailing: Text(
                              Formatters.price(context, tier.price),
                              style: context.text.titleMedium?.copyWith(
                                color: context.sahra.brass,
                              ),
                            ),
                            onTap: tier.isSoldOut
                                ? null
                                : () {
                                    field.didChange(tier.id);
                                    setState(() {
                                      _tier = tier;
                                      _quantity = math.min(
                                        _quantity,
                                        _maxFor(tier),
                                      );
                                    });
                                    _quantityField.currentState?.didChange(
                                      _quantity,
                                    );
                                  },
                          ),
                        if (field.hasError)
                          _FieldError(message: field.errorText!),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(l10n.bookingQuantity, style: context.text.titleLarge),
                  const SizedBox(height: 10),
                  FormField<int>(
                    key: _quantityField,
                    initialValue: _quantity,
                    validator: (value) => validators.quantity(value, max: max),
                    builder: (field) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _QuantityStepper(
                          value: _quantity,
                          max: max,
                          onChanged: (value) {
                            setState(() => _quantity = value);
                            field.didChange(value);
                          },
                        ),
                        if (field.hasError)
                          _FieldError(message: field.errorText!),
                        const SizedBox(height: 4),
                        Text(
                          l10n.bookingMaxPerOrder,
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(l10n.bookingAttendee, style: context.text.titleLarge),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: l10n.fullNameLabel,
                      prefixIcon: const Icon(Icons.badge_outlined),
                    ),
                    validator: validators.fullName,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: l10n.emailLabel,
                      prefixIcon: const Icon(Icons.alternate_email_rounded),
                    ),
                    validator: validators.email,
                  ),
                  const SizedBox(height: 14),
                  PhoneFormField(
                    controller: _phone,
                    textInputAction: TextInputAction.done,
                    validator: validators.phone,
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: TotalBar(
            total: (selected?.price ?? 0) * _quantity,
            action: FilledButton(
              onPressed: selected == null ? null : () => _continue(event),
              child: Text(l10n.bookingContinue, textAlign: TextAlign.center),
            ),
          ),
        );
      },
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({
    required this.value,
    required this.max,
    required this.onChanged,
  });

  final int value;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        IconButton.filledTonal(
          tooltip: l10n.bookingDecrease,
          onPressed: value > 1 ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove_rounded),
        ),
        SizedBox(
          width: 64,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: Text(
              '$value',
              key: ValueKey(value),
              textAlign: TextAlign.center,
              style: context.text.headlineMedium,
            ),
          ),
        ),
        IconButton.filledTonal(
          tooltip: l10n.bookingIncrease,
          onPressed: value < max ? () => onChanged(value + 1) : null,
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    );
  }
}

class _FieldError extends StatelessWidget {
  const _FieldError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 12, top: 4),
      child: Text(
        message,
        style: context.text.bodySmall?.copyWith(color: context.colors.error),
      ),
    );
  }
}
