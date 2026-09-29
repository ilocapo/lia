import '../utils/money.dart';

/// How a donor can pay, by country (see docs/PROMPT_LIA_V1.md §2 "Pays et contexte").
enum PaymentMethod {
  mtnMomo,
  moovMoney,
  celtiisCash,
  flooz,
  tMoney,
  card,
  wallet,
}

/// How a donor can send an object.
enum DeliveryMode {
  /// Lia relay point in Cotonou (Fidjrossè).
  relay,

  /// Handed over in person at the association.
  inPerson,

  /// Parcel on a coach from Lomé to Cotonou.
  coach,

  /// Grouped parcel with a dated departure from France.
  groupedParcel,

  /// Solidarity suitcase carried by a traveller.
  suitcase,

  /// Handed over during the donor's own trip.
  trip,
}

/// Countries offered on the entry screen. Codes are ISO 3166-1 alpha-2.
/// Dialling codes are kept for the optional WhatsApp phone field.
class Country {
  const Country(this.code, this.nameFr, this.nameEn, this.dialCode);

  final String code;
  final String nameFr;
  final String nameEn;
  final String dialCode;

  String name(String languageCode) => languageCode == 'en' ? nameEn : nameFr;

  static const benin = Country('BJ', 'Bénin', 'Benin', '+229');
  static const togo = Country('TG', 'Togo', 'Togo', '+228');
  static const france = Country('FR', 'France', 'France', '+33');

  /// Same order as the prototype (`COUNTRIES`).
  static const all = [
    benin,
    france,
    togo,
    Country('CI', "Côte d'Ivoire", "Côte d'Ivoire", '+225'),
    Country('SN', 'Sénégal', 'Senegal', '+221'),
    Country('BE', 'Belgique', 'Belgium', '+32'),
    Country('CH', 'Suisse', 'Switzerland', '+41'),
    Country('CA', 'Canada', 'Canada', '+1'),
    Country('US', 'États-Unis', 'United States', '+1'),
    Country('GB', 'Royaume-Uni', 'United Kingdom', '+44'),
    Country('DE', 'Allemagne', 'Germany', '+49'),
    Country('NG', 'Nigeria', 'Nigeria', '+234'),
  ];

  static Country byCode(String code) =>
      all.firstWhere((c) => c.code == code, orElse: () => france);

  @override
  bool operator ==(Object other) => other is Country && other.code == code;

  @override
  int get hashCode => code.hashCode;
}

/// Everything the donor's country decides: payment, delivery, currency.
class CountryContext {
  const CountryContext._(
    this.country,
    this.currency,
    this.payments,
    this.deliveries,
  );

  factory CountryContext.of(Country country) {
    switch (country.code) {
      case 'BJ':
        return CountryContext._(
          country,
          Currency.xof,
          const [
            PaymentMethod.mtnMomo,
            PaymentMethod.moovMoney,
            PaymentMethod.celtiisCash,
            PaymentMethod.card,
          ],
          const [DeliveryMode.relay, DeliveryMode.inPerson],
        );
      case 'TG':
        return CountryContext._(
          country,
          Currency.xof,
          const [PaymentMethod.flooz, PaymentMethod.tMoney, PaymentMethod.card],
          const [DeliveryMode.coach, DeliveryMode.trip],
        );
      default:
        // France and every other country: card, amounts in euros.
        return CountryContext._(
          country,
          Currency.eur,
          const [PaymentMethod.card, PaymentMethod.wallet],
          const [
            DeliveryMode.groupedParcel,
            DeliveryMode.suitcase,
            DeliveryMode.trip,
          ],
        );
    }
  }

  final Country country;
  final Currency currency;
  final List<PaymentMethod> payments;
  final List<DeliveryMode> deliveries;

  /// Donor lives in Benin, where the associations are.
  bool get isLocal => country.code == 'BJ';

  /// Donor lives abroad (objects travel in grouped parcels or suitcases).
  bool get isAbroad => currency == Currency.eur;

  /// Displays an amount stored in F CFA in the donor's currency.
  /// Abroad: `15,24 € (≈ 10 000 F CFA)`; in Benin and Togo: `10 000 F CFA`.
  String displayXof(
    int xof, {
    String locale = 'fr',
    bool withEquivalent = true,
  }) {
    if (currency == Currency.xof) return formatXof(xof);
    final eur = formatEur(xofToEurCents(xof), locale: locale);
    return withEquivalent ? '$eur (≈ ${formatXof(xof)})' : eur;
  }
}
