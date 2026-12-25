import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n_helpers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/error_messages.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/content_text.dart';
import '../../core/widgets/event_widgets.dart';
import '../../core/widgets/state_views.dart';
import '../../l10n/app_localizations.dart';
import '../../models/booking.dart';
import '../../models/payment_transaction.dart';
import '../../providers/auth_provider.dart';
import '../../services/booking_repository.dart';

/// Historique des transactions enregistrées dans Firestore par les Cloud
/// Functions (réussies, échouées, remboursées).
class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  Stream<List<PaymentTransaction>>? _stream;

  @override
  void initState() {
    super.initState();
    final uid = context.read<AuthProvider>().uid;
    if (uid != null) {
      _stream = context.read<BookingRepository>().watchUserTransactions(uid);
    }
  }

  Color _statusColor(BuildContext context, TransactionStatus status) =>
      switch (status) {
        TransactionStatus.succeeded => context.sahra.success,
        TransactionStatus.pending ||
        TransactionStatus.refundPending => context.sahra.brass,
        TransactionStatus.refunded => context.colors.primary,
        TransactionStatus.failed => context.colors.error,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stream = _stream;
    // Session terminée (révoquée par Firebase, par exemple) : pas de flux à
    // attendre, la coquille ramène à l'écran de connexion.
    if (stream == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.transactionsTitle)),
        body: ErrorState(message: l10n.errorUnauthorized),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.transactionsTitle)),
      body: StreamBuilder<List<PaymentTransaction>>(
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return ErrorState(message: describeError(l10n, snapshot.error!));
          }
          if (!snapshot.hasData) {
            return LoadingView(message: l10n.commonLoading);
          }
          final transactions = snapshot.data!;
          if (transactions.isEmpty) {
            return EmptyState(
              title: l10n.transactionsEmptyTitle,
              message: l10n.transactionsEmptyBody,
            );
          }
          final total = transactions
              .where((tx) => tx.status == TransactionStatus.succeeded)
              .fold<double>(0, (sum, tx) => sum + tx.amount);
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: transactions.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Card(
                  color: context.colors.primaryContainer,
                  margin: const EdgeInsets.only(bottom: 14),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.transactionsTotal,
                            style: context.text.titleMedium?.copyWith(
                              color: context.colors.onPrimaryContainer,
                            ),
                          ),
                        ),
                        Text(
                          Formatters.price(context, total),
                          style: context.text.headlineSmall?.copyWith(
                            color: context.colors.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
              final tx = transactions[index - 1];
              final title = tx.titleIn(
                Localizations.localeOf(context).languageCode,
              );
              final charged = tx.chargedAmount;
              final chargedCurrency = tx.chargedCurrency;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: context.colors.surfaceContainerHigh,
                      child: Icon(
                        tx.gateway == PaymentGateway.stripe
                            ? Icons.credit_card_rounded
                            : Icons.account_balance_wallet_outlined,
                      ),
                    ),
                    // Pas de trailing : sa hauteur est limitée et sa largeur
                    // manque au statut, long dans certaines langues.
                    title: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ContentText(
                            title.isEmpty ? tx.gateway.label : title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          Formatters.price(context, tx.amount),
                          style: context.text.titleSmall,
                        ),
                      ],
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          [
                            tx.gateway.label,
                            Formatters.dateTime(context, tx.createdAt),
                            if (charged != null &&
                                chargedCurrency != null &&
                                chargedCurrency != tx.currency)
                              Formatters.money(
                                context,
                                charged,
                                chargedCurrency,
                              ),
                          ].join('\n'),
                        ),
                        const SizedBox(height: 6),
                        StatusPill(
                          label: l10n.transactionStatus(tx.status),
                          color: _statusColor(context, tx.status),
                        ),
                      ],
                    ),
                    isThreeLine: true,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
