package dev.nrbedin.pos_payment_kit.core;

/**
 * Error codes shared by every gateway.
 *
 * <p>Each adapter turns its SDK errors into one of these codes. {@link #name()} is the value sent
 * to Dart, where it becomes a {@code PosErrorCode}.
 */
public enum ErrorCode {
  /** A command was sent before {@code initialize}. */
  NOT_INITIALIZED,
  /** A command got an invalid argument. */
  INVALID_ARGUMENT,
  /** The gateway name is not known or not available. */
  UNKNOWN_GATEWAY,
  /** Another operation is in progress. Only one runs at a time. */
  GATEWAY_BUSY,
  /** The card issuer declined the payment. */
  DECLINED,
  /** The card does not have enough balance or limit. */
  INSUFFICIENT_FUNDS,
  /** The terminal did not answer in time. */
  TIMEOUT,
  /** The terminal or its SDK failed. */
  TERMINAL_ERROR,
  /** The customer cancelled the payment on the terminal. */
  CANCELLED_BY_CUSTOMER,
  /** No approved transaction has this id. */
  TRANSACTION_NOT_FOUND,
  /** The transaction was already cancelled. */
  ALREADY_CANCELLED
}
