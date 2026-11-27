import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../domain/enums/transaction_status.dart';
import '../transactions_texts.dart';

/// Small label with the status of a transaction.
class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});

  final TransactionStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (background, foreground) = switch (status) {
      TransactionStatus.approved => (
          colors.primaryContainer,
          colors.onPrimaryContainer
        ),
      TransactionStatus.cancelled => (
          colors.errorContainer,
          colors.onErrorContainer
        ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        context.l10n.transactionStatus(status),
        style: Theme.of(context)
            .textTheme
            .labelMedium
            ?.copyWith(color: foreground),
      ),
    );
  }
}
