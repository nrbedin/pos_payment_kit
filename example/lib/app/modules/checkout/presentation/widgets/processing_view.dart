import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/brand_theme.dart';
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
    final success = SuccessColors.of(context);
    final l10n = context.l10n;
    final request = state.request;
    final steps = state.messages
        .where((m) => m.kind != TerminalMessageKind.display)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.money(request.amountInCents),
          textAlign: TextAlign.center,
          style: theme.textTheme.displaySmall,
        ),
        const SizedBox(height: 4),
        Text(
          l10n.paymentMethodWithInstallments(
              request.method, request.installments),
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium
              ?.copyWith(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 24),
        // Looks like the terminal display.
        Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          decoration: BoxDecoration(
            color: BrandColors.night,
            borderRadius: BorderRadius.circular(BrandTheme.cardRadius),
            border: Border.all(
              color: BrandColors.mint.withValues(alpha: 0.35),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: BrandColors.mint.withValues(alpha: 0.12),
                blurRadius: 24,
              ),
            ],
          ),
          child: Column(
            children: [
              const Align(
                alignment: Alignment.centerRight,
                child:
                    Icon(Icons.contactless, size: 22, color: BrandColors.mint),
              ),
              const SizedBox(height: 8),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Text(
                  state.screenText ?? l10n.processingConnecting,
                  key: ValueKey(state.screenText),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: BrandColors.mint,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: const LinearProgressIndicator(),
        ),
        const SizedBox(height: 12),
        for (final step in steps)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.check_circle, color: success.success),
            title:
                Text(l10n.terminalStep(step), style: theme.textTheme.bodyLarge),
          ),
        const SizedBox(height: 8),
        Text(
          l10n.processingHint,
          key: const Key('processing-hint'),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall
              ?.copyWith(color: colors.onSurfaceVariant),
        ),
      ],
    );
  }
}
