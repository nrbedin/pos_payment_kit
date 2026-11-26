/// How the customer pays.
enum PaymentMethod {
  credit('Credit'),
  debit('Debit'),
  voucher('Voucher'),
  pix('Pix');

  const PaymentMethod(this.label);

  /// Name shown in the UI.
  final String label;

  /// Whether the customer can split the payment in installments.
  bool get allowsInstallments => this == PaymentMethod.credit;
}
