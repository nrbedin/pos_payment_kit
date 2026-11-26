/// Why a payment was not approved.
enum RejectionReason {
  declined('Payment declined', 'The card issuer declined the payment.'),
  insufficientFunds(
    'Insufficient funds',
    'The card does not have enough balance or limit.',
  ),
  timedOut(
    'The terminal did not answer',
    'Check the terminal before you charge again.',
  ),
  cancelledByCustomer(
    'Cancelled on the terminal',
    'The customer cancelled the payment.',
  ),
  terminalError(
    'Terminal error',
    'The terminal could not finish the payment.',
  );

  const RejectionReason(this.title, this.description);

  /// Short text for the UI.
  final String title;

  /// What it means for the operator.
  final String description;
}
