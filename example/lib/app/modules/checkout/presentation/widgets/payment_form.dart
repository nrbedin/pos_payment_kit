import 'package:flutter/material.dart';

import '../../../../core/domain/payment_method.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/brand_theme.dart';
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
      setState(() => _amount.text = context.l10n.amountInput(magic.cents));

  static IconData _iconOf(PaymentMethod method) => switch (method) {
        PaymentMethod.credit => Icons.credit_card,
        PaymentMethod.debit => Icons.account_balance_wallet_outlined,
        PaymentMethod.voucher => Icons.restaurant,
        PaymentMethod.pix => Icons.pix,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final error = widget.error;
    const onHero = Colors.white;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Hero card: the amount, the first thing the operator types.
        Container(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
          decoration: BoxDecoration(
            gradient: BrandColors.heroGradient,
            borderRadius: BorderRadius.circular(BrandTheme.cardRadius),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.formTitle,
                style: theme.textTheme.titleMedium
                    ?.copyWith(color: onHero.withValues(alpha: 0.85)),
              ),
              TextField(
                key: const Key('amount-field'),
                controller: _amount,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                cursorColor: BrandColors.mint,
                style: theme.textTheme.displaySmall?.copyWith(color: onHero),
                decoration: InputDecoration(
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                  labelText: l10n.formAmountLabel,
                  labelStyle: TextStyle(color: onHero.withValues(alpha: 0.7)),
                  floatingLabelStyle:
                      TextStyle(color: onHero.withValues(alpha: 0.7)),
                  prefixText: 'R\$ ',
                  prefixStyle: theme.textTheme.headlineSmall
                      ?.copyWith(color: onHero.withValues(alpha: 0.85)),
                  hintText: l10n.formAmountHint,
                  hintStyle: theme.textTheme.displaySmall
                      ?.copyWith(color: onHero.withValues(alpha: 0.35)),
                  errorText: error == null ? null : l10n.formError(error),
                  errorStyle: const TextStyle(color: Color(0xFFFECACA)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(l10n.fieldMethod, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final method in PaymentMethod.values) ...[
              if (method != PaymentMethod.values.first)
                const SizedBox(width: 8),
              Expanded(
                child: _MethodCard(
                  key: Key('method-${method.name}'),
                  icon: _iconOf(method),
                  label: l10n.paymentMethod(method),
                  selected: method == _method,
                  onTap: () => setState(() => _method = method),
                ),
              ),
            ],
          ],
        ),
        if (_method.allowsInstallments) ...[
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(
            key: const Key('installments'),
            value: _installments,
            borderRadius: BorderRadius.circular(BrandTheme.radius),
            decoration: InputDecoration(
              labelText: l10n.formInstallmentsLabel,
              prefixIcon: const Icon(Icons.calendar_view_month),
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
        ),
        const SizedBox(height: 32),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.science_outlined,
                        size: 20, color: theme.colorScheme.primary),
                    const SizedBox(width: 8),
                    Text(l10n.formTestAmountsTitle,
                        style: theme.textTheme.titleSmall),
                  ],
                ),
                const SizedBox(height: 4),
                Text(l10n.formTestAmountsHint,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                const SizedBox(height: 12),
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
            ),
          ),
        ),
      ],
    );
  }
}

/// One payment method: icon and name, highlighted when selected.
class _MethodCard extends StatelessWidget {
  const _MethodCard({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final foreground = selected ? colors.primary : colors.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color:
            selected ? colors.primary.withValues(alpha: 0.08) : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BrandTheme.radius),
          side: BorderSide(
            color: selected ? colors.primary : colors.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(BrandTheme.radius),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                Icon(icon, color: foreground),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: foreground,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
