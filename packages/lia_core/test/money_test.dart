import 'package:flutter_test/flutter_test.dart';
import 'package:lia_core/lia_core.dart';

void main() {
  const nnbsp = ' ';

  group('conversion EUR ↔ F CFA (1 € = 655,957 F)', () {
    test('1 € is 656 F CFA once rounded', () {
      expect(eurCentsToXof(100), 656);
    });
    test('10 000 F CFA is 15,24 €', () {
      expect(xofToEurCents(10000), 1524);
    });
    test('the parity is exact for 655 957 F', () {
      expect(xofToEurCents(655957), 100000);
    });
  });

  group('formatting', () {
    test('F CFA uses narrow no-break spaces', () {
      expect(formatXof(12500), '12${nnbsp}500 F CFA');
      expect(formatXof(1250000), '1${nnbsp}250${nnbsp}000 F CFA');
      expect(formatXof(500), '500 F CFA');
    });
    test('euros without cents have no decimals', () {
      expect(formatEur(1500), '15$nnbsp€');
    });
    test('euros with cents use a comma in French', () {
      expect(formatEur(1524), '15,24$nnbsp€');
      expect(formatEur(123405), '1${nnbsp}234,05$nnbsp€');
    });
    test('euros in English', () {
      expect(formatEur(123405, locale: 'en'), '€1,234.05');
      expect(formatEur(1500, locale: 'en'), '€15');
    });
  });
}
