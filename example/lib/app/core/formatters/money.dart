/// Formats cents as reais. The currency is always the Brazilian real; only
/// the separators follow the language: `R$ 1.234,56` with [decimalComma]
/// (Portuguese), `R$ 1,234.56` without it (English).
String formatCents(int cents, {bool decimalComma = true}) {
  final (group, decimal) = decimalComma ? ('.', ',') : (',', '.');
  final sign = cents < 0 ? '-' : '';
  final absolute = cents.abs();
  final whole = (absolute ~/ 100).toString();
  final fraction = (absolute % 100).toString().padLeft(2, '0');
  final grouped = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) grouped.write(group);
    grouped.write(whole[i]);
  }
  return '${sign}R\$ $grouped$decimal$fraction';
}

/// Formats cents for the amount field, without the currency or groups:
/// `1234,56` with [decimalComma], `1234.56` without it.
String formatCentsForInput(int cents, {bool decimalComma = true}) =>
    '${cents ~/ 100}${decimalComma ? ',' : '.'}'
    '${(cents % 100).toString().padLeft(2, '0')}';

/// Reads an amount typed by the operator and returns it in cents, or null
/// when the text is not an amount.
///
/// Works in both languages: the last `,` or `.` followed by one or two
/// digits marks the cents, and the other one may group thousands. So
/// `1.234,56`, `1,234.56`, `25,90`, `25.90` and `25` are all accepted.
int? parseAmountToCents(String text) {
  final clean = text.trim().replaceAll('R\$', '').trim();
  final match = RegExp(
    r'^(\d{1,3}(?:([.,])\d{3})*|\d+)(?:([.,])(\d{1,2}))?$',
  ).firstMatch(clean);
  if (match == null) return null;
  final groupSeparator = match.group(2);
  final decimalSeparator = match.group(3);
  // The same sign cannot group thousands and mark the cents.
  if (groupSeparator != null && groupSeparator == decimalSeparator) {
    return null;
  }
  final whole = match.group(1)!.replaceAll(RegExp('[.,]'), '');
  if (whole.length > 9) return null;
  final fraction = (match.group(4) ?? '').padRight(2, '0');
  return int.parse(whole) * 100 + int.parse(fraction);
}
