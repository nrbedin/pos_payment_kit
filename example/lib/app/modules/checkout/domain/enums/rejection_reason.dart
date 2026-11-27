/// Why a payment was not approved. The UI texts come from the
/// localizations.
enum RejectionReason {
  declined,
  insufficientFunds,
  timedOut,
  cancelledByCustomer,
  terminalError,
}
