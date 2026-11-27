/// How the customer pays. Shared by the checkout and the transactions
/// modules; the UI names come from the localizations.
enum PaymentMethod {
  credit,
  debit,
  voucher,
  pix;

  /// Whether the customer can split the payment in installments.
  bool get allowsInstallments => this == PaymentMethod.credit;
}
