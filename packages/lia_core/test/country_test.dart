import 'package:flutter_test/flutter_test.dart';
import 'package:lia_core/lia_core.dart';

void main() {
  test('Benin: Mobile Money and card, relay point or in person, F CFA', () {
    final c = CountryContext.of(Country.benin);
    expect(c.currency, Currency.xof);
    expect(c.payments, [
      PaymentMethod.mtnMomo,
      PaymentMethod.moovMoney,
      PaymentMethod.celtiisCash,
      PaymentMethod.card,
    ]);
    expect(c.deliveries, [DeliveryMode.relay, DeliveryMode.inPerson]);
    expect(c.isLocal, isTrue);
  });

  test('Togo: Flooz, T-Money, card; coach or traveller', () {
    final c = CountryContext.of(Country.togo);
    expect(c.currency, Currency.xof);
    expect(c.payments, contains(PaymentMethod.flooz));
    expect(c.payments, contains(PaymentMethod.tMoney));
    expect(c.deliveries, [DeliveryMode.coach, DeliveryMode.trip]);
  });

  test('France and other countries: card, parcels, euros', () {
    for (final code in ['FR', 'CA', 'NG']) {
      final c = CountryContext.of(Country.byCode(code));
      expect(c.currency, Currency.eur, reason: code);
      expect(c.deliveries, [
        DeliveryMode.groupedParcel,
        DeliveryMode.suitcase,
        DeliveryMode.trip,
      ]);
    }
  });

  test('amounts are shown in euros abroad with the F CFA equivalent', () {
    const nnbsp = ' ';
    final fr = CountryContext.of(Country.france);
    expect(fr.displayXof(10000), '15,24$nnbsp€ (≈ 10${nnbsp}000 F CFA)');
    expect(
      CountryContext.of(Country.benin).displayXof(10000),
      '10${nnbsp}000 F CFA',
    );
  });

  test('unknown country codes fall back to France', () {
    expect(Country.byCode('ZZ'), Country.france);
  });
}
