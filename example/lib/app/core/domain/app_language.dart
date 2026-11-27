/// Language of the app UI and of the terminal display.
///
/// Only the texts change: amounts are always in reais, and the methods are
/// always the Brazilian ones (credit, debit, voucher, Pix).
enum AppLanguage {
  portuguese('Português'),
  english('English');

  const AppLanguage(this.nativeName);

  /// Name of the language in itself, for the language menu.
  final String nativeName;

  /// Language used the first time the app runs.
  static const fallback = AppLanguage.portuguese;
}
