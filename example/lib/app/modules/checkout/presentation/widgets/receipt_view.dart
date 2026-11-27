import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/brand_theme.dart';
import '../../domain/entities/receipt.dart';

/// Receipt of an approved payment.
class ReceiptView extends StatelessWidget {
  /// Creates the view.
  const ReceiptView({
    required this.receipt,
    required this.onNewPayment,
    super.key,
  });

  /// Proof of the payment.
  final Receipt receipt;

  /// Starts a new payment.
  final VoidCallback onNewPayment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final request = receipt.request;
    final rows = <(String, String)>[
      (
        l10n.fieldMethod,
        l10n.paymentMethodWithInstallments(
            request.method, request.installments),
      ),
      if (receipt.cardBrand != null) (l10n.fieldCard, receipt.cardBrand!),
      if (receipt.maskedPan != null) (l10n.fieldNumber, receipt.maskedPan!),
      (l10n.fieldAuthorization, receipt.authorizationCode),
      (l10n.fieldTransaction, receipt.transactionId),
      (l10n.fieldOrder, request.orderId),
      (l10n.fieldDate, l10n.dateTime(receipt.approvedAt)),
    ];

    return Column(
      key: const Key('receipt'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header: the outcome and the amount.
              Container(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                decoration:
                    const BoxDecoration(gradient: BrandColors.heroGradient),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: const BoxDecoration(
                        color: BrandColors.mint,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check_rounded,
                          size: 40, color: BrandColors.night),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.receiptApproved,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.9)),
                    ),
                    Text(
                      l10n.money(request.amountInCents),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.displaySmall
                          ?.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Café Aurora',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.75)),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    for (final (label, value) in rows)
                      ListTile(
                        dense: true,
                        title: Text(label,
                            style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant)),
                        trailing: SelectableText(value,
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600)),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          key: const Key('new-payment'),
          onPressed: onNewPayment,
          icon: const Icon(Icons.add),
          label: Text(l10n.newPaymentButton),
        ),
      ],
    );
  }
}
