import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config/tunisia.dart';
import '../../core/utils/error_messages.dart';
import '../../core/utils/snackbars.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/phone_field.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';

/// Modification du profil (nom, téléphone, ville) avec validation.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _email;
  String? _city;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    final profile = auth.profile;
    _name = TextEditingController(text: auth.displayName);
    _phone = TextEditingController(
      text: profile?.phone?.replaceFirst('+216', ''),
    );
    _email = TextEditingController(text: auth.email);
    _city = tunisianGovernorates.contains(profile?.city) ? profile?.city : null;
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!validateForm(_formKey)) return;
    final l10n = AppLocalizations.of(context);
    final auth = context.read<AuthProvider>();
    setState(() => _saving = true);
    try {
      await auth.updateProfile(
        displayName: _name.text,
        phone: _phone.text.trim().isEmpty
            ? null
            : Validators.normalizePhone(_phone.text),
        city: _city,
      );
      if (!mounted) return;
      showAppSnackBar(context, l10n.profileSaved, kind: SnackKind.success);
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final validators = Validators.of(context);
    final language = Localizations.localeOf(context).languageCode;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.editProfileTitle)),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: l10n.fullNameLabel,
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                ),
                validator: validators.fullName,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _email,
                enabled: false,
                decoration: InputDecoration(
                  labelText: l10n.emailLabel,
                  helperText: l10n.emailReadOnly,
                  prefixIcon: const Icon(Icons.alternate_email_rounded),
                ),
              ),
              const SizedBox(height: 14),
              PhoneFormField(
                controller: _phone,
                validator: validators.optionalPhone,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _city,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.cityLabel,
                  prefixIcon: const Icon(Icons.location_city_outlined),
                ),
                items: [
                  // Le nom français reste enregistré ; seul le libellé suit la
                  // langue.
                  for (final city in tunisianGovernorates)
                    DropdownMenuItem(
                      value: city,
                      child: Text(cityName(city, language)),
                    ),
                ],
                onChanged: (value) => setState(() => _city = value),
                validator: (value) =>
                    value == null ? l10n.validationCityRequired : null,
              ),
              const SizedBox(height: 28),
              LoadingButton(
                label: l10n.commonSave,
                loading: _saving,
                icon: Icons.check_rounded,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
