/// How the customer pays.
///
/// The enum [name] is the value sent over the platform channel.
enum PaymentMethod {
  /// Credit card. The only method that accepts installments.
  credit,

  /// Debit card.
  debit,

  /// Meal or food voucher card.
  voucher,

  /// Pix, paid with a QR code shown on the terminal.
  pix,
}
