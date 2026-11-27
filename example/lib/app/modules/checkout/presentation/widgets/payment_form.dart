import 'package:flutter/material.dart';

import '../../../../core/domain/payment_method.dart';
import '../../../../core/formatters/money.dart';
import '../../../../core/l10n/l10n.dart';
import '../checkout_texts.dart';
import '../mobx/checkout_state.dart';

/// What a "magic amount" of the simulated gateways does.
enum MagicOutcome {
  approved,
  declined,
  timeout,
  terminalError,
  customerCancels
}

/// A shortcut that fills in a magic amount.
class MagicAmount {
  const MagicAmount(this.outcome, this.cents);

  final MagicOutcome outcome;

  /// Amount in cents. The cents pick the outcome.
  final int cents;

  /// Shortcuts shown under the form.
  static const all = [
    MagicAmount(MagicOutcome.approved, 2590),
    MagicAmount(MagicOutcome.declined, 2505),
    MagicAmount(MagicOutcome.timeout, 2513),
    MagicAmount(MagicOutcome.terminalError, 2566),
    MagicAmount(MagicOutcome.customerCancels, 2577),
  ];

  String label(AppLocalizations l10n) => switch (outcome) {
        MagicOutcome.approved => l10n.magicApproved,
        MagicOutcome.declined => l10n.magicDeclined,
        MagicOutcome.timeout => l10n.magicTimeout,
        MagicOutcome.terminalError => l10n.magicTerminalError,
        MagicOutcome.customerCancels => l10n.magicCustomerCancels,
      };
}

/// Form with the amount, the method and the installments.
class PaymentForm extends StatefulWidget {
  /// Creates the form.
  const PaymentForm({required this.onSubmit, this.error, super.key});

  /// Error from the last submit, if any.
  final PaymentFormError? error;

  /// Called with the typed amount, the method and the installments.
  final void Function(String amountText, PaymentMethod method, int installments)
      onSubmit;

  @override
  State<PaymentForm> createState() => _PaymentFormState();
}

class _PaymentFormState extends State<PaymentForm> {
  static const _maxInstallments = 12;

  final _amount = TextEditingController();
  var _method = PaymentMethod.credit;
  var _installments = 1;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _submit() => widget.onSubmit(
        _amount.text,
        _method,
        _method.allowsInstallments ? _installments : 1,
      );

  void _fill(MagicAmount magic) =>
      setState(() => _amount.text = formatCentsForInput(magic.cents));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final error = widget.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.formTitle, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 24),
        TextField(
          key: const Key('amount-field'),
          controller: _amount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
          style: theme.textTheme.headlineMedium,
          decoration: InputDecoration(
            labelText: l10n.formAmountLabel,
            prefixText: 'R\$ ',
            hintText: l10n.formAmountHint,
            errorText: error == null ? null : l10n.formError(error),
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        SegmentedButton<PaymentMethod>(
          key: const Key('method'),
          segments: [
            for (final method in PaymentMethod.values)
              ButtonSegment(
                value: method,
                label: Text(
                  l10n.paymentMethod(method),
                  key: Key('method-${method.name}'),
                ),
              ),
          ],
          selected: {_method},
          showSelectedIcon: false,
          onSelectionChanged: (selection) =>
              setState(() => _method = selection.single),
        ),
        if (_method.allowsInstallments) ...[
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(
            key: const Key('installments'),
            value: _installments,
            decoration: InputDecoration(
              labelText: l10n.formInstallmentsLabel,
              border: const OutlineInputBorder(),
            ),
            items: [
              for (var n = 1; n <= _maxInstallments; n++)
                DropdownMenuItem(
                  value: n,
                  child: Text(
                    n == 1
                        ? l10n.formSinglePayment
                        : l10n.formInstallmentOption(n),
                  ),
                ),
            ],
            onChanged: (value) => setState(() => _installments = value ?? 1),
          ),
        ],
        const SizedBox(height: 24),
        FilledButton.icon(
          key: const Key('charge'),
          onPressed: _submit,
          icon: const Icon(Icons.point_of_sale),
          label: Text(l10n.formChargeButton),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
        ),
        const SizedBox(height: 32),
        Text(l10n.formTestAmountsTitle, style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        Text(l10n.formTestAmountsHint, style: theme.textTheme.bodySmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final magic in MagicAmount.all)
              ActionChip(
                key: Key('magic-${magic.cents % 100}'),
                label: Text(l10n.magicChip(
                  magic.label(l10n),
                  (magic.cents % 100).toString().padLeft(2, '0'),
                )),
                onPressed: () => _fill(magic),
              ),
          ],
        ),
      ],
    );
  }
}
