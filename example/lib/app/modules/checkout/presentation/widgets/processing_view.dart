import 'package:flutter/material.dart';

import '../../../../core/formatters/money.dart';
import '../../../../core/l10n/l10n.dart';
import '../../domain/entities/terminal_message.dart';
import '../checkout_texts.dart';
import '../mobx/checkout_state.dart';

/// The payment runs: shows what the terminal shows, live.
class ProcessingView extends StatelessWidget {
  /// Creates the view.
  const ProcessingView({required this.state, super.key});

  /// State with the payment and its messages.
  final ProcessingPayment state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final request = state.request;
    final steps = state.messages
        .where((m) => m.kind != TerminalMessageKind.display)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          formatCents(request.amountInCents),
          textAlign: TextAlign.center,
          style: theme.textTheme.displaySmall,
        ),
        Text(
          l10n.paymentMethodWithInstallments(
              request.method, request.installments),
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 24),
        // Looks like the terminal display.
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
          decoration: BoxDecoration(
            color: colors.inverseSurface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Text(
              state.screenText ?? l10n.processingConnecting,
              key: ValueKey(state.screenText),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge
                  ?.copyWith(color: colors.onInverseSurface),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const LinearProgressIndicator(),
        const SizedBox(height: 16),
        for (final step in steps)
          ListTile(
            dense: true,
            leading: const Icon(Icons.check_circle_outline),
            title: Text(l10n.terminalStep(step)),
          ),
        const SizedBox(height: 8),
        Text(
          l10n.processingHint,
          key: const Key('processing-hint'),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}
