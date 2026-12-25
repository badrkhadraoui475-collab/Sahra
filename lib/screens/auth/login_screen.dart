import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routing/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/error_messages.dart';
import '../../core/utils/snackbars.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/brand.dart';
import '../../core/widgets/buttons.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';

enum _AuthAction { none, email, google }

/// Connexion : formulaire e-mail / mot de passe validé, ou Google Sign-In.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _submitted = false;
  _AuthAction _action = _AuthAction.none;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _run(_AuthAction action, Future<void> Function() task) async {
    if (_action != _AuthAction.none) return;
    FocusScope.of(context).unfocus();
    final l10n = AppLocalizations.of(context);
    setState(() => _action = action);
    try {
      await task();
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(Routes.home, (_) => false);
    } catch (error) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        describeError(l10n, error),
        kind: SnackKind.error,
      );
    } finally {
      if (mounted) setState(() => _action = _AuthAction.none);
    }
  }

  void _submitEmail() {
    setState(() => _submitted = true);
    if (!validateForm(_formKey)) return;
    final auth = context.read<AuthProvider>();
    _run(_AuthAction.email, () => auth.signIn(_email.text, _password.text));
  }

  void _submitGoogle() {
    final auth = context.read<AuthProvider>();
    _run(_AuthAction.google, auth.signInWithGoogle);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final validators = Validators.of(context);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: const [LanguageMenuButton(), ThemeToggleButton()],
      ),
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
                      const Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Hero(
                          tag: 'sahra-logo',
                          child: Material(
                            type: MaterialType.transparency,
                            child: SahraLogo(size: 40),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      Text(l10n.loginTitle, style: context.text.displaySmall),
                      const SizedBox(height: 6),
                      Text(
                        l10n.loginSubtitle,
                        style: context.text.bodyLarge?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 28),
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
                      TextFormField(
                        controller: _password,
                        obscureText: _obscure,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.password],
                        onFieldSubmitted: (_) => _submitEmail(),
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
                        validator: validators.loginPassword,
                      ),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton(
                          onPressed: () => Navigator.of(context).pushNamed(
                            Routes.forgotPassword,
                            arguments: _email.text.trim(),
                          ),
                          child: Text(l10n.loginForgotPassword),
                        ),
                      ),
                      const SizedBox(height: 8),
                      LoadingButton(
                        label: l10n.loginButton,
                        loading: _action == _AuthAction.email,
                        onPressed: _submitEmail,
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          const Expanded(child: Divider()),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              l10n.commonOr,
                              style: context.text.bodySmall?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                          const Expanded(child: Divider()),
                        ],
                      ),
                      const SizedBox(height: 20),
                      OutlinedButton(
                        onPressed: _submitGoogle,
                        child: _action == _AuthAction.google
                            ? const SizedBox.square(
                                dimension: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.4,
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const GoogleLogo(),
                                  const SizedBox(width: 12),
                                  Flexible(child: Text(l10n.loginWithGoogle)),
                                ],
                              ),
                      ),
                      const SizedBox(height: 24),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(l10n.loginNoAccount),
                          TextButton(
                            onPressed: () => Navigator.of(
                              context,
                            ).pushNamed(Routes.register),
                            child: Text(l10n.loginCreateAccount),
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
