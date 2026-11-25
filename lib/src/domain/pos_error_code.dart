/// Error codes shared by every gateway.
///
/// Each native adapter turns its SDK errors into one of these codes, so the
/// app handles errors the same way for any gateway. [code] is the value sent
/// over the platform channel.
enum PosErrorCode {
  /// A command was sent before `initialize`.
  notInitialized('NOT_INITIALIZED'),

  /// A command got an invalid argument.
  invalidArgument('INVALID_ARGUMENT'),

  /// The gateway name is not known by the native side.
  unknownGateway('UNKNOWN_GATEWAY'),

  /// Another transaction is in progress. Only one runs at a time.
  gatewayBusy('GATEWAY_BUSY'),

  /// The card issuer declined the payment.
  declined('DECLINED'),

  /// The card does not have enough balance or limit.
  insufficientFunds('INSUFFICIENT_FUNDS'),

  /// The terminal did not answer in time.
  timeout('TIMEOUT'),

  /// The terminal or its SDK failed.
  terminalError('TERMINAL_ERROR'),

  /// The customer cancelled the payment on the terminal.
  cancelledByCustomer('CANCELLED_BY_CUSTOMER'),

  /// No approved transaction has this id.
  transactionNotFound('TRANSACTION_NOT_FOUND'),

  /// The transaction was already cancelled.
  alreadyCancelled('ALREADY_CANCELLED'),

  /// The native side sent a response in an unexpected format.
  invalidResponse('INVALID_RESPONSE'),

  /// Any code this version of the plugin does not know.
  unknown('UNKNOWN');

  const PosErrorCode(this.code);

  /// Value sent over the platform channel.
  final String code;

  /// Returns the error code for [code], or [unknown] when there is none.
  static PosErrorCode fromCode(String? code) => values.firstWhere(
        (value) => value.code == code,
        orElse: () => unknown,
      );
}
