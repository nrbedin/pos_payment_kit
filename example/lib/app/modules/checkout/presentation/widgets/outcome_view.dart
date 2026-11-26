import 'package:flutter/material.dart';

/// A payment that did not go through: icon, title, explanation and actions.
class OutcomeView extends StatelessWidget {
  /// Creates the view.
  const OutcomeView({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onNewPayment,
    this.onRetry,
    this.detail,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  /// Extra text from the terminal, if any.
  final String? detail;

  /// Tries the same payment again. Null hides the button.
  final VoidCallback? onRetry;

  /// Goes back to the form.
  final VoidCallback onNewPayment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Icon(icon, size: 72, color: theme.colorScheme.error),
        const SizedBox(height: 8),
        Text(title,
            textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(subtitle,
            textAlign: TextAlign.center, style: theme.textTheme.bodyLarge),
        if (detail != null) ...[
          const SizedBox(height: 8),
          Text('Terminal: $detail',
              textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
        ],
        const SizedBox(height: 32),
        if (onRetry != null) ...[
          FilledButton(
            key: const Key('retry'),
            onPressed: onRetry,
            style:
                FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            child: const Text('Try again'),
          ),
          const SizedBox(height: 8),
        ],
        OutlinedButton(
          key: const Key('new-payment'),
          onPressed: onNewPayment,
          style:
              OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          child: const Text('Change payment'),
        ),
      ],
    );
  }
}
