import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/language/language_menu_button.dart';
import '../../../../core/theme/theme_menu_button.dart';
import '../../domain/enums/rejection_reason.dart';
import '../checkout_texts.dart';
import '../controller/checkout_controller.dart';
import '../mobx/checkout_state.dart';
import '../widgets/outcome_view.dart';
import '../widgets/payment_form.dart';
import '../widgets/processing_view.dart';
import '../widgets/receipt_view.dart';

/// Checkout screen: form → live terminal messages → receipt or error.
class CheckoutPage extends StatefulWidget {
  /// Creates the screen.
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _controller = Modular.get<CheckoutController>();

  static IconData _iconFor(RejectionReason reason) => switch (reason) {
        RejectionReason.timedOut => Icons.timer_off,
        RejectionReason.cancelledByCustomer => Icons.cancel_outlined,
        RejectionReason.terminalError => Icons.report_problem_outlined,
        RejectionReason.declined ||
        RejectionReason.insufficientFunds =>
          Icons.credit_card_off,
      };

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final l10n = context.l10n;
    return Observer(
      builder: (_) {
        final state = controller.store.state;
        // No way back while the terminal runs the payment.
        return PopScope(
          canPop: !controller.store.isProcessing,
          child: Scaffold(
            appBar: AppBar(
              title: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.storefront_rounded),
                  SizedBox(width: 10),
                  Text('Café Aurora'),
                ],
              ),
              automaticallyImplyLeading: false,
              actions: [
                // Hidden while the terminal runs a payment.
                if (!controller.store.isProcessing) ...[
                  const LanguageMenuButton(),
                  const ThemeMenuButton(),
                  IconButton(
                    key: const Key('open-history'),
                    tooltip: l10n.checkoutHistoryTooltip,
                    onPressed: () => Modular.to.pushNamed('/transactions/'),
                    icon: const Icon(Icons.receipt_long),
                  ),
                  IconButton(
                    key: const Key('open-settings'),
                    tooltip: l10n.checkoutSettingsTooltip,
                    onPressed: () => Modular.to.pushNamed('/settings/'),
                    icon: const Icon(Icons.settings),
                  ),
                ],
              ],
            ),
            body: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: switch (state) {
                      EnteringPayment(:final error) => PaymentForm(
                          error: error,
                          onSubmit: (amount, method, installments) =>
                              controller.submit(
                            amountText: amount,
                            method: method,
                            installments: installments,
                          ),
                        ),
                      final ProcessingPayment state =>
                        ProcessingView(state: state),
                      ShowingReceipt(:final receipt) => ReceiptView(
                          receipt: receipt,
                          onNewPayment: controller.newPayment,
                        ),
                      PaymentNotApproved(:final reason) => OutcomeView(
                          key: const Key('not-approved'),
                          icon: _iconFor(reason),
                          title: l10n.rejectionTitle(reason),
                          subtitle: l10n.rejectionText(reason),
                          onRetry: controller.retry,
                          onNewPayment: controller.newPayment,
                        ),
                      CheckoutFailed(:final failure, :final canRetry) =>
                        OutcomeView(
                          key: const Key('failed'),
                          icon: Icons.error_outline,
                          title: l10n.failedTitle,
                          subtitle: l10n.checkoutFailure(failure),
                          onRetry: canRetry ? controller.retry : null,
                          onNewPayment: controller.newPayment,
                        ),
                    },
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
