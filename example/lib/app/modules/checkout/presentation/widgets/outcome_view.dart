import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';

/// A payment that did not go through: icon, title, explanation and actions.
class OutcomeView extends StatelessWidget {
  /// Creates the view.
  const OutcomeView({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onNewPayment,
    this.onRetry,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  /// Tries the same payment again. Null hides the button.
  final VoidCallback? onRetry;

  /// Goes back to the form.
  final VoidCallback onNewPayment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colors.errorContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 48, color: colors.error),
          ),
        ),
        const SizedBox(height: 16),
        Text(title,
            textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(subtitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge
                ?.copyWith(color: colors.onSurfaceVariant)),
        const SizedBox(height: 32),
        if (onRetry != null) ...[
          FilledButton.icon(
            key: const Key('retry'),
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(context.l10n.retryButton),
          ),
          const SizedBox(height: 12),
        ],
        OutlinedButton(
          key: const Key('new-payment'),
          onPressed: onNewPayment,
          child: Text(context.l10n.changePaymentButton),
        ),
      ],
    );
  }
}
