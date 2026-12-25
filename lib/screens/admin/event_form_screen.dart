import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n_helpers.dart';
import '../../core/routing/route_args.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/dates.dart';
import '../../core/utils/error_messages.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/localized_text.dart';
import '../../core/utils/snackbars.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/buttons.dart';
import '../../l10n/app_localizations.dart';
import '../../models/event.dart';
import '../../providers/events_provider.dart';
import '../../services/events_repository.dart';

/// Création / modification d'un événement. Titre et description en trois
/// langues (TabBar FR / EN / AR), tous les champs validés.
class EventFormScreen extends StatefulWidget {
  const EventFormScreen({super.key, required this.args});

  final EventFormArgs args;

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen>
    with SingleTickerProviderStateMixin {
  static const _languages = ['fr', 'en', 'ar'];

  final _formKey = GlobalKey<FormState>();
  late final TabController _languageTabs;
  late final Map<String, TextEditingController> _titles;
  late final Map<String, TextEditingController> _descriptions;
  late final TextEditingController _city;
  late final TextEditingController _venue;
  late final TextEditingController _imageUrl;
  late final TextEditingController _artist;
  late final TextEditingController _latitude;
  late final TextEditingController _longitude;
  late final TextEditingController _standardPrice;
  late final TextEditingController _standardCapacity;
  late final TextEditingController _vipPrice;
  late final TextEditingController _vipCapacity;
  late final TextEditingController _organizer;
  EventCategory? _category;

  /// Jour et heure lus à Tunis, comme partout dans l'application : un
  /// organisateur en déplacement saisit l'heure affichée sur les billets.
  DateTime? _date;
  TimeOfDay _time = const TimeOfDay(hour: 20, minute: 30);
  bool _featured = false;
  bool _saving = false;
  bool _submitted = false;

  Event? get _original => widget.args.event;

  static String _number(num? value) {
    if (value == null) return '';
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toString();
  }

  @override
  void initState() {
    super.initState();
    _languageTabs = TabController(length: _languages.length, vsync: this);
    final event = _original;
    _titles = {
      for (final code in _languages)
        code: TextEditingController(text: event?.title[code]),
    };
    _descriptions = {
      for (final code in _languages)
        code: TextEditingController(text: event?.description[code]),
    };
    final standard = event?.tickets[TicketTier.standard];
    final vip = event?.tickets[TicketTier.vip];
    _city = TextEditingController(text: event?.city);
    _venue = TextEditingController(text: event?.venue);
    _imageUrl = TextEditingController(text: event?.imageUrl)
      ..addListener(() => setState(() {}));
    _artist = TextEditingController(text: event?.artist);
    _latitude = TextEditingController(text: _number(event?.latitude));
    _longitude = TextEditingController(text: _number(event?.longitude));
    _standardPrice = TextEditingController(text: _number(standard?.price));
    _standardCapacity = TextEditingController(
      text: _number(standard?.capacity),
    );
    _vipPrice = TextEditingController(text: _number(vip?.price));
    _vipCapacity = TextEditingController(text: _number(vip?.capacity));
    _organizer = TextEditingController(text: event?.organizer ?? 'Sahra');
    _category = event?.category;
    if (event != null) {
      _date = event.startInTunis;
      _time = TimeOfDay.fromDateTime(event.startInTunis);
      _featured = event.featured;
    }
  }

  @override
  void dispose() {
    _languageTabs.dispose();
    for (final controller in [
      ..._titles.values,
      ..._descriptions.values,
      _city,
      _venue,
      _imageUrl,
      _artist,
      _latitude,
      _longitude,
      _standardPrice,
      _standardCapacity,
      _vipPrice,
      _vipCapacity,
      _organizer,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Champs côte à côte : sur une demi-largeur, un message d'erreur a besoin
  /// de plus de lignes que les trois prévues par le thème.
  static InputDecoration _halfWidth(String label) =>
      InputDecoration(labelText: label, errorMaxLines: 6);

  DateTime? get _startDate {
    final date = _date;
    if (date == null) return null;
    return fromTunisTime(
      date.year,
      date.month,
      date.day,
      _time.hour,
      _time.minute,
    );
  }

  Future<void> _save() async {
    setState(() => _submitted = true);
    final l10n = AppLocalizations.of(context);
    // Tous les champs restent montés (Column et IndexedStack) : ceux qui sont
    // hors de l'écran ou dans un onglet de langue masqué sont validés aussi.
    final invalid =
        _formKey.currentState?.validateGranularly() ??
        const <FormFieldState<Object?>>{};
    final category = _category;
    final startDate = _startDate;
    if (invalid.isNotEmpty || category == null || startDate == null) {
      _showFirstError(invalid);
      return;
    }

    final original = _original;
    final tickets = <String, TicketTier>{
      TicketTier.standard: TicketTier(
        id: TicketTier.standard,
        price: Validators.parsePrice(_standardPrice.text)!,
        capacity: Validators.parseInt(_standardCapacity.text)!,
        sold: original?.tickets[TicketTier.standard]?.sold ?? 0,
      ),
      if (_vipPrice.text.trim().isNotEmpty)
        TicketTier.vip: TicketTier(
          id: TicketTier.vip,
          price: Validators.parsePrice(_vipPrice.text)!,
          capacity: Validators.parseInt(_vipCapacity.text)!,
          sold: original?.tickets[TicketTier.vip]?.sold ?? 0,
        ),
    };
    final artist = _artist.text.trim();
    final event = Event(
      id: original?.id ?? '',
      title: LocalizedText.clean({
        for (final code in _languages) code: _titles[code]!.text,
      }),
      description: LocalizedText.clean({
        for (final code in _languages) code: _descriptions[code]!.text,
      }),
      category: category,
      city: _city.text.trim(),
      venue: _venue.text.trim(),
      latitude: Validators.parsePrice(_latitude.text),
      longitude: Validators.parsePrice(_longitude.text),
      startDate: startDate,
      imageUrl: _imageUrl.text.trim(),
      artist: artist.isEmpty ? null : artist,
      organizer: _organizer.text.trim().isEmpty
          ? 'Sahra'
          : _organizer.text.trim(),
      tickets: tickets,
      featured: _featured,
      tags: original?.tags ?? const [],
    );

    final repository = context.read<EventsRepository>();
    final events = context.read<EventsProvider>();
    setState(() => _saving = true);
    try {
      if (original == null) {
        await repository.create(event);
      } else {
        await repository.update(original, event);
      }
      await events.refresh();
      if (!mounted) return;
      showAppSnackBar(context, l10n.eventFormSaved, kind: SnackKind.success);
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        describeError(l10n, error),
        kind: SnackKind.error,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Validation ratée : ouvre l'onglet de langue du premier champ en erreur,
  /// l'amène à l'écran et rappelle l'erreur dans un message. Sinon, une
  /// erreur hors de l'écran ou dans un onglet masqué passe inaperçue et le
  /// bouton semble sans effet.
  void _showFirstError(Set<FormFieldState<Object?>> invalid) {
    final l10n = AppLocalizations.of(context);
    if (invalid.isEmpty) {
      // Filet de sécurité : catégorie et date ont normalement leur champ.
      showAppSnackBar(
        context,
        _category == null
            ? l10n.validationCategoryRequired
            : l10n.validationDateRequired,
        kind: SnackKind.error,
      );
      return;
    }
    // Les champs sont inscrits dans l'ordre du formulaire (titres et
    // descriptions en tête) : le premier est le plus haut.
    final field = invalid.first;
    final error = field.errorText ?? l10n.validationRequired;
    final language = field.context
        .findAncestorWidgetOfExactType<_LanguageFields>()
        ?.code;
    if (language != null) {
      _languageTabs.animateTo(_languages.indexOf(language));
    }
    revealField(field);
    showAppSnackBar(
      context,
      language == null
          ? error
          : l10n.eventFormLanguageError(l10n.languageName(language), error),
      kind: SnackKind.error,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final validators = Validators.of(context);
    final original = _original;
    final imageUri = Uri.tryParse(_imageUrl.text.trim());
    final showPreview =
        imageUri != null &&
        imageUri.scheme == 'https' &&
        imageUri.host.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          original == null
              ? l10n.eventFormCreateTitle
              : l10n.eventFormEditTitle,
        ),
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: _submitted
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        // Pas de ListView : il démonte les champs hors de l'écran, que
        // validate() ne verrait plus (catégorie oubliée, titre vide…).
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.eventFormTranslationsHint,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: context.colors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: TabBar(
                  controller: _languageTabs,
                  tabs: [
                    for (final code in _languages)
                      Tab(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(l10n.languageName(code)),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              AnimatedBuilder(
                animation: _languageTabs,
                builder: (context, _) => IndexedStack(
                  index: _languageTabs.index,
                  children: [
                    for (final code in _languages)
                      _LanguageFields(
                        code: code,
                        title: _titles[code]!,
                        description: _descriptions[code]!,
                        titleValidator: validators.maxLength(
                          80,
                          isRequired: code == 'fr',
                        ),
                        descriptionValidator: validators.maxLength(
                          1500,
                          isRequired: code == 'fr',
                        ),
                      ),
                  ],
                ),
              ),
              _Section(title: l10n.eventFormLocation),
              DropdownButtonFormField<EventCategory>(
                initialValue: _category,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.eventFormCategory,
                  prefixIcon: const Icon(Icons.category_outlined),
                ),
                items: [
                  for (final category in EventCategory.values)
                    DropdownMenuItem(
                      value: category,
                      child: Row(
                        children: [
                          Icon(categoryIcon(category), size: 18),
                          const SizedBox(width: 10),
                          Text(l10n.category(category)),
                        ],
                      ),
                    ),
                ],
                onChanged: (value) => setState(() => _category = value),
                validator: (value) =>
                    value == null ? l10n.validationCategoryRequired : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _venue,
                decoration: InputDecoration(
                  labelText: l10n.eventFormVenue,
                  prefixIcon: const Icon(Icons.stadium_outlined),
                ),
                validator: validators.maxLength(80, isRequired: true),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _city,
                decoration: InputDecoration(
                  labelText: l10n.cityLabel,
                  prefixIcon: const Icon(Icons.location_city_outlined),
                ),
                validator: validators.maxLength(40, isRequired: true),
              ),
              const SizedBox(height: 14),
              FormField<DateTime>(
                initialValue: _date,
                validator: (value) {
                  if (value == null) return l10n.validationDateRequired;
                  final start = _startDate!;
                  if (original != null &&
                      start.isAtSameMomentAs(original.startDate)) {
                    return null;
                  }
                  return start.isBefore(DateTime.now())
                      ? l10n.validationDateFuture
                      : null;
                },
                builder: (field) => InkWell(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                  onTap: () async {
                    final now = toTunisTime(DateTime.now());
                    final first = DateUtils.dateOnly(now);
                    final last = DateUtils.dateOnly(
                      now.add(const Duration(days: 730)),
                    );
                    // showDatePicker exige une date initiale comprise
                    // entre first et last : un événement passé (ou trop
                    // lointain) s'ouvre sur la date par défaut.
                    final current = field.value == null
                        ? null
                        : DateUtils.dateOnly(field.value!);
                    final inRange =
                        current != null &&
                        !current.isBefore(first) &&
                        !current.isAfter(last);
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: inRange
                          ? current
                          : now.add(const Duration(days: 7)),
                      firstDate: first,
                      lastDate: last,
                      currentDate: first,
                    );
                    if (picked == null) return;
                    setState(() => _date = picked);
                    field.didChange(picked);
                  },
                  child: InputDecorator(
                    isEmpty: field.value == null,
                    decoration: InputDecoration(
                      labelText: l10n.eventFormDate,
                      errorText: field.errorText,
                      prefixIcon: const Icon(Icons.calendar_month_outlined),
                    ),
                    child: Text(
                      field.value == null
                          ? ''
                          : Formatters.dayAndDate(context, field.value!),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              InkWell(
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: _time,
                    // 24 heures, comme partout dans l'application. Sur
                    // un téléphone réglé en 12 heures, le sélecteur en
                    // français refusait « 20 » au clavier.
                    builder: (context, child) => MediaQuery(
                      data: MediaQuery.of(
                        context,
                      ).copyWith(alwaysUse24HourFormat: true),
                      child: child!,
                    ),
                  );
                  if (picked != null) setState(() => _time = picked);
                },
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: l10n.eventFormTime,
                    prefixIcon: const Icon(Icons.schedule_rounded),
                  ),
                  child: Text(
                    MaterialLocalizations.of(
                      context,
                    ).formatTimeOfDay(_time, alwaysUse24HourFormat: true),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _latitude,
                      // « -36.8 » : en RTL, le signe passerait à droite.
                      textDirection: TextDirection.ltr,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      decoration: _halfWidth(l10n.eventFormLatitude),
                      validator: validators.latitude,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _longitude,
                      textDirection: TextDirection.ltr,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      decoration: _halfWidth(l10n.eventFormLongitude),
                      validator: validators.longitude,
                    ),
                  ),
                ],
              ),
              _Section(title: l10n.eventFormMedia),
              TextFormField(
                controller: _imageUrl,
                textDirection: TextDirection.ltr,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  labelText: l10n.eventFormImageUrl,
                  prefixIcon: const Icon(Icons.image_outlined),
                ),
                validator: validators.httpsUrl,
              ),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: showPreview ? 1 : 0,
                child: showPreview
                    ? Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            AppTheme.radiusMedium,
                          ),
                          child: AspectRatio(
                            aspectRatio: 16 / 9,
                            child: AppNetworkImage(url: _imageUrl.text.trim()),
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _artist,
                decoration: InputDecoration(
                  labelText: l10n.eventFormArtist,
                  helperText: l10n.eventFormArtistHint,
                  prefixIcon: const Icon(Icons.graphic_eq_rounded),
                ),
                validator: validators.maxLength(60),
              ),
              _Section(title: l10n.eventFormPricing),
              TextFormField(
                controller: _standardPrice,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.eventFormStandardPrice,
                ),
                validator: validators.price,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _standardCapacity,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.eventFormStandardCapacity,
                ),
                validator: validators.capacity(
                  minimum: original?.tickets[TicketTier.standard]?.sold ?? 0,
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _vipPrice,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(labelText: l10n.eventFormVipPrice),
                validator: (value) {
                  final empty = value == null || value.trim().isEmpty;
                  if (empty && _vipCapacity.text.trim().isNotEmpty) {
                    return l10n.validationRequired;
                  }
                  return validators.price(value, isRequired: false);
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _vipCapacity,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.eventFormVipCapacity,
                ),
                validator: (value) {
                  final sold = original?.tickets[TicketTier.vip]?.sold ?? 0;
                  final empty = value == null || value.trim().isEmpty;
                  if (empty && _vipPrice.text.trim().isNotEmpty) {
                    return l10n.validationVipCapacity;
                  }
                  // Champs VIP vidés : le type de billet est retiré, sauf si
                  // des billets sont déjà vendus.
                  if (empty) {
                    return sold == 0
                        ? null
                        : l10n.validationCapacityBelowSold(sold);
                  }
                  return validators.capacity(minimum: sold)(value);
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _organizer,
                decoration: InputDecoration(
                  labelText: l10n.eventFormOrganizer,
                  prefixIcon: const Icon(Icons.storefront_outlined),
                ),
                validator: validators.maxLength(60, isRequired: true),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.eventFormFeatured),
                value: _featured,
                onChanged: (value) => setState(() => _featured = value),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: LoadingButton(
            label: l10n.commonSave,
            loading: _saving,
            icon: Icons.check_rounded,
            onPressed: _save,
          ),
        ),
      ),
    );
  }
}

class _LanguageFields extends StatelessWidget {
  const _LanguageFields({
    required this.code,
    required this.title,
    required this.description,
    required this.titleValidator,
    required this.descriptionValidator,
  });

  /// Langue de l'onglet (`fr`, `en`, `ar`) : sert aussi à retrouver l'onglet
  /// d'un champ en erreur.
  final String code;
  final TextEditingController title;
  final TextEditingController description;
  final FormFieldValidator<String> titleValidator;
  final FormFieldValidator<String> descriptionValidator;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final direction = code == 'ar' ? TextDirection.rtl : TextDirection.ltr;
    return Column(
      children: [
        TextFormField(
          controller: title,
          textDirection: direction,
          decoration: InputDecoration(labelText: l10n.eventFormTitleLabel),
          validator: titleValidator,
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: description,
          textDirection: direction,
          minLines: 3,
          maxLines: 6,
          decoration: InputDecoration(
            labelText: l10n.eventFormDescriptionLabel,
            alignLabelWithHint: true,
          ),
          validator: descriptionValidator,
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 12),
      child: Text(title, style: context.text.titleLarge),
    );
  }
}
