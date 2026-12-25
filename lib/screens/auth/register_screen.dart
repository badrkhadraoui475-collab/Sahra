import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routing/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/error_messages.dart';
import '../../core/utils/snackbars.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/phone_field.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';

/// Inscription : nom, e-mail, téléphone tunisien, mot de passe robuste,
/// confirmation et acceptation des conditions (`FormField<bool>`).
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure = true;
  bool _submitted = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _password.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    for (final controller in [_name, _email, _phone, _password, _confirm]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _submitted = true);
    if (!validateForm(_formKey)) return;
    FocusScope.of(context).unfocus();
    final l10n = AppLocalizations.of(context);
    final auth = context.read<AuthProvider>();
    setState(() => _loading = true);
    try {
      await auth.register(
        name: _name.text,
        email: _email.text,
        password: _password.text,
        phone: Validators.normalizePhone(_phone.text),
      );
      if (!mounted) return;
      showAppSnackBar(
        context,
        l10n.registerSuccess(_name.text.trim().split(' ').first),
        kind: SnackKind.success,
      );
      Navigator.of(context).pushNamedAndRemoveUntil(Routes.home, (_) => false);
    } catch (error) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        describeError(l10n, error),
        kind: SnackKind.error,
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final validators = Validators.of(context);
    return Scaffold(
      appBar: AppBar(actions: const [LanguageMenuButton()]),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: AutofillGroup(
                child: Form(
                  key: _formKey,
                  autovalidateMode: _submitted
                      ? AutovalidateMode.onUserInteraction
                      : AutovalidateMode.disabled,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.registerTitle,
                        style: context.text.displaySmall,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.registerSubtitle,
                        style: context.text.bodyLarge?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _name,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        decoration: InputDecoration(
                          labelText: l10n.fullNameLabel,
                          prefixIcon: const Icon(Icons.person_outline_rounded),
                        ),
                        validator: validators.fullName,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        decoration: InputDecoration(
                          labelText: l10n.emailLabel,
                          hintText: l10n.emailHint,
                          prefixIcon: const Icon(Icons.alternate_email_rounded),
                        ),
                        validator: validators.email,
                      ),
                      const SizedBox(height: 14),
                      PhoneFormField(
                        controller: _phone,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.telephoneNumber],
                        validator: validators.phone,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _password,
                        obscureText: _obscure,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.newPassword],
                        decoration: InputDecoration(
                          labelText: l10n.passwordLabel,
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          // Exclu du parcours clavier : « Suivant » passe
                          // directement au champ suivant.
                          suffixIcon: ExcludeFocus(
                            child: IconButton(
                              tooltip: _obscure
                                  ? l10n.showPassword
                                  : l10n.hidePassword,
                              icon: Icon(
                                _obscure
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () =>
                                  setState(() => _obscure = !_obscure),
                            ),
                          ),
                        ),
                        validator: validators.newPassword,
                      ),
                      const SizedBox(height: 10),
                      _PasswordStrengthMeter(password: _password.text),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _confirm,
                        obscureText: _obscure,
                        textInputAction: TextInputAction.done,
                        decoration: InputDecoration(
                          labelText: l10n.confirmPasswordLabel,
                          prefixIcon: const Icon(Icons.lock_reset_rounded),
                        ),
                        validator: validators.confirmPassword(
                          () => _password.text,
                        ),
                      ),
                      const SizedBox(height: 8),
                      FormField<bool>(
                        initialValue: false,
                        validator: validators.terms,
                        builder: (field) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CheckboxListTile(
                              value: field.value ?? false,
                              onChanged: field.didChange,
                              contentPadding: EdgeInsets.zero,
                              controlAffinity: ListTileControlAffinity.leading,
                              title: Text(
                                l10n.registerTerms,
                                style: context.text.bodyMedium,
                              ),
                            ),
                            if (field.hasError)
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  start: 12,
                                ),
                                child: Text(
                                  field.errorText!,
                                  style: context.text.bodySmall?.copyWith(
                                    color: context.colors.error,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      LoadingButton(
                        label: l10n.registerButton,
                        loading: _loading,
                        onPressed: _submit,
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(l10n.registerHaveAccount),
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text(l10n.registerLogin),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Jauge de robustesse du mot de passe (largeur et couleur animées).
class _PasswordStrengthMeter extends StatelessWidget {
  const _PasswordStrengthMeter({required this.password});

  final String password;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final strength = passwordStrength(password);
    final (label, color) = switch (strength) {
      0 => ('', context.colors.outlineVariant),
      1 => (l10n.passwordStrengthWeak, context.colors.error),
      2 => (l10n.passwordStrengthMedium, context.sahra.brass),
      _ => (l10n.passwordStrengthStrong, context.sahra.success),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) => Stack(
            children: [
              Container(
                height: 6,
                decoration: BoxDecoration(
                  color: context.colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                height: 6,
                width: constraints.maxWidth * strength / 3,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ],
          ),
        ),
        if (strength > 0) ...[
          const SizedBox(height: 6),
          Text(
            l10n.passwordStrengthLabel(label),
            style: context.text.bodySmall?.copyWith(color: color),
          ),
        ],
      ],
    );
  }
}
