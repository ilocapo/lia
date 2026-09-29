/// Money helpers. Amounts are integers in the smallest unit that is really
/// used: whole francs for XOF (F CFA has no cents), cents for EUR.
library;

/// Fixed parity: 1 € = 655,957 F CFA.
const double xofPerEur = 655.957;

/// Narrow no-break space, the French thousands separator (as in the prototype).
const String _nnbsp = ' ';

enum Currency { xof, eur }

/// Converts F CFA to euro cents, rounded to the nearest cent.
int xofToEurCents(int xof) => (xof / xofPerEur * 100).round();

/// Converts euro cents to whole F CFA, rounded to the nearest franc.
int eurCentsToXof(int cents) => (cents / 100 * xofPerEur).round();

String _groupThousands(int n) {
  final s = n.abs().toString();
  final b = StringBuffer(n < 0 ? '-' : '');
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(_nnbsp);
    b.write(s[i]);
  }
  return b.toString();
}

/// `12 500 F CFA`
String formatXof(int xof) => '${_groupThousands(xof)} F CFA';

/// `15 €` or `15,24 €` (decimals only when there are cents), French style.
/// English uses `€15` / `€15.24`.
String formatEur(int cents, {String locale = 'fr'}) {
  final euros = cents ~/ 100;
  final rest = (cents % 100).abs();
  final en = locale.startsWith('en');
  final whole = en
      ? euros.abs().toString().replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (_) => ',',
        )
      : _groupThousands(euros.abs());
  final sign = cents < 0 ? '-' : '';
  final dec = rest == 0
      ? ''
      : '${en ? '.' : ','}${rest.toString().padLeft(2, '0')}';
  return en ? '$sign€$whole$dec' : '$sign$whole$dec$_nnbsp€';
}
