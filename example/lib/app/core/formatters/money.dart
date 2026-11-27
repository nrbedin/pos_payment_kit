/// Formats cents as Brazilian reais: `R$ 1.234,56`.
String formatCents(int cents) {
  final sign = cents < 0 ? '-' : '';
  final absolute = cents.abs();
  final whole = (absolute ~/ 100).toString();
  final fraction = (absolute % 100).toString().padLeft(2, '0');
  final grouped = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) grouped.write('.');
    grouped.write(whole[i]);
  }
  return '${sign}R\$ $grouped,$fraction';
}

/// Formats cents for the amount field, without the currency: `1234,56`.
String formatCentsForInput(int cents) =>
    '${cents ~/ 100},${(cents % 100).toString().padLeft(2, '0')}';

/// Reads an amount typed by the operator and returns it in cents, or null
/// when the text is not an amount.
///
/// Accepts the Brazilian format (`1.234,56`, `25,90`), a dot as the decimal
/// separator (`25.90`) and whole amounts (`25`).
int? parseAmountToCents(String text) {
  var clean = text.trim().replaceAll('R\$', '').trim();
  if (clean.contains(',')) {
    // Brazilian format: dots group thousands, the comma marks the cents.
    if (!RegExp(r'^\d{1,3}(\.\d{3})*,\d{1,2}$|^\d+,\d{1,2}$').hasMatch(clean)) {
      return null;
    }
    clean = clean.replaceAll('.', '').replaceAll(',', '.');
  }
  final match = RegExp(r'^(\d{1,9})(?:\.(\d{1,2}))?$').firstMatch(clean);
  if (match == null) return null;
  final whole = int.parse(match.group(1)!);
  final fraction = (match.group(2) ?? '').padRight(2, '0');
  return whole * 100 + int.parse(fraction);
}
