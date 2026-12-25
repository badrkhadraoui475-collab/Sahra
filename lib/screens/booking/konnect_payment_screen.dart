import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/config/app_config.dart';
import '../../core/routing/route_args.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/state_views.dart';
import '../../l10n/app_localizations.dart';

/// Ce que dit l'adresse d'une page du parcours Konnect : `true` si le paiement
/// est terminé (notre webhook ou la page de succès), `false` s'il est refusé,
/// `null` pour toute autre page.
bool? konnectOutcome(String url) {
  final path = Uri.tryParse(url)?.path ?? '';
  if (path.endsWith(AppConfig.konnectReturnPath) ||
      path.contains('payment-success')) {
    return true;
  }
  return path.contains('payment-failure') ? false : null;
}

/// Page de paiement Konnect (sandbox) dans une WebView.
///
/// Après le paiement, Konnect redirige vers notre webhook
/// (`/payments/konnect/webhook?payment_ref=…`) : on intercepte cette URL et on
/// rend la main au récapitulatif, qui demande au serveur de vérifier le
/// paiement. Un paiement refusé peut être retenté sur la même page. Renvoie
/// `true` si le parcours Konnect est allé jusqu'au bout.
class KonnectPaymentScreen extends StatefulWidget {
  const KonnectPaymentScreen({super.key, required this.args});

  final KonnectPaymentArgs args;

  @override
  State<KonnectPaymentScreen> createState() => _KonnectPaymentScreenState();
}

class _KonnectPaymentScreenState extends State<KonnectPaymentScreen> {
  late final WebViewController _controller;
  int _progress = 0;
  bool _loadError = false;
  bool _refused = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) {
            if (mounted) setState(() => _progress = progress);
          },
          onNavigationRequest: (request) {
            if (konnectOutcome(request.url) == true) {
              _finish(true);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
          onPageStarted: (url) {
            final outcome = konnectOutcome(url);
            if (outcome == true) {
              _finish(true);
            } else if (mounted) {
              setState(() => _refused = outcome == false);
            }
          },
          onWebResourceError: (error) {
            if ((error.isForMainFrame ?? true) && mounted && !_finished) {
              setState(() => _loadError = true);
            }
          },
        ),
      );
    _load();
  }

  void _load() {
    setState(() => _loadError = false);
    _controller.loadRequest(Uri.parse(widget.args.session.payUrl!));
  }

  void _finish(bool returned) {
    if (_finished || !mounted) return;
    _finished = true;
    Navigator.of(context).pop(returned);
  }

  Future<void> _confirmAbandon() async {
    final l10n = AppLocalizations.of(context);
    final abandon = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.konnectAbandonTitle),
        content: Text(l10n.konnectAbandonBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.konnectStay),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.konnectAbandon),
          ),
        ],
      ),
    );
    if (abandon == true) _finish(false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmAbandon();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: l10n.commonClose,
            icon: const Icon(Icons.close_rounded),
            onPressed: _confirmAbandon,
          ),
          title: Text(l10n.konnectTitle),
          actions: [
            TextButton(
              onPressed: () => _finish(true),
              child: Text(l10n.konnectVerify),
            ),
          ],
          bottom: _progress < 100 && !_loadError
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(3),
                  child: LinearProgressIndicator(
                    value: _progress == 0 ? null : _progress / 100,
                    minHeight: 3,
                  ),
                )
              : null,
        ),
        body: _loadError
            ? ErrorState(message: l10n.konnectLoadError, onRetry: _load)
            : Column(
                children: [
                  if (_refused)
                    MaterialBanner(
                      leading: Icon(
                        Icons.error_rounded,
                        color: context.colors.error,
                      ),
                      content: Text(l10n.konnectRefused),
                      actions: [
                        TextButton(
                          onPressed: _load,
                          child: Text(l10n.commonRetry),
                        ),
                      ],
                    ),
                  Expanded(child: WebViewWidget(controller: _controller)),
                ],
              ),
      ),
    );
  }
}
