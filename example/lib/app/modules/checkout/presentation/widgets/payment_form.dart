import 'package:flutter/material.dart';

import '../../../../core/formatters/money.dart';
import '../../domain/enums/payment_method.dart';

/// A shortcut that fills in a "magic amount" of the simulated gateways.
class MagicAmount {
  const MagicAmount(this.label, this.cents);

  /// What the amount does.
  final String label;

  /// Amount in cents. The cents pick the outcome.
  final int cents;

  /// Shortcuts shown under the form.
  static const all = [
    MagicAmount('Approved', 2590),
    MagicAmount('Declined', 2505),
    MagicAmount('Timeout', 2513),
    MagicAmount('Terminal error', 2566),
    MagicAmount('Customer cancels', 2577),
  ];
}

/// Form with the amount, the method and the installments.
class PaymentForm extends StatefulWidget {
  /// Creates the form.
  const PaymentForm({required this.onSubmit, this.error, super.key});

  /// Error from the last submit, if any.
  final String? error;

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

  void _fill(MagicAmount magic) {
    final text = formatCents(magic.cents).replaceAll('R\$ ', '');
    setState(() => _amount.text = text.replaceAll(',', ''));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('New payment', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 24),
        TextField(
          key: const Key('amount-field'),
          controller: _amount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
          style: theme.textTheme.headlineMedium,
          decoration: InputDecoration(
            labelText: 'Amount',
            prefixText: 'R\$ ',
            hintText: '0.00',
            errorText: widget.error,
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
                label: Text(method.label, key: Key('method-${method.name}')),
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
            decoration: const InputDecoration(
              labelText: 'Installments',
              border: OutlineInputBorder(),
            ),
            items: [
              for (var n = 1; n <= _maxInstallments; n++)
                DropdownMenuItem(
                  value: n,
                  child: Text(n == 1 ? 'Single payment' : '${n}x'),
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
          label: const Text('Charge'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
        ),
        const SizedBox(height: 32),
        Text('Test amounts', style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        Text(
          'The simulated gateways pick the outcome from the cents.',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final magic in MagicAmount.all)
              ActionChip(
                key: Key('magic-${magic.cents % 100}'),
                label: Text('${magic.label} · ,'
                    '${(magic.cents % 100).toString().padLeft(2, '0')}'),
                onPressed: () => _fill(magic),
              ),
          ],
        ),
      ],
    );
  }
}
