import 'package:lia_core/lia_core.dart';

import 'give_models.dart';

// Examples from the prototype (docs/lia-prototype.html: DEPS, POINTS), with
// dates relative to today so the preview always looks current.

DateTime _day(DateTime from, int plus) =>
    DateTime(from.year, from.month, from.day).add(Duration(days: plus));

String _arrival(DateTime d) => 'vers le ${d.day} ${_months[d.month - 1]}';

const _months = [
  'janvier',
  'février',
  'mars',
  'avril',
  'mai',
  'juin',
  'juillet',
  'août',
  'septembre',
  'octobre',
  'novembre',
  'décembre',
];

List<Departure> demoDepartures(DateTime now, DeliveryMode mode) {
  switch (mode) {
    case DeliveryMode.groupedParcel:
      return [
        Departure(
          id: 'g1',
          mode: mode,
          title: 'Colis groupé · ${_months[_day(now, 15).month - 1]}',
          depositBy: _day(now, 11),
          departsOn: _day(now, 15),
          arrival: _arrival(_day(now, 22)),
          currency: Currency.eur,
          pricePerKg: 700,
          availability: '180 kg encore disponibles',
          fill: 0.62,
        ),
        Departure(
          id: 'g2',
          mode: mode,
          title: 'Colis groupé · ${_months[_day(now, 43).month - 1]}',
          depositBy: _day(now, 39),
          departsOn: _day(now, 43),
          arrival: _arrival(_day(now, 50)),
          currency: Currency.eur,
          pricePerKg: 700,
          availability: 'Places ouvertes',
          fill: 0.08,
        ),
        Departure(
          id: 'm1',
          mode: mode,
          title: 'Conteneur maritime · hiver',
          depositBy: _day(now, 62),
          departsOn: _day(now, 67),
          arrival: 'dans environ deux mois',
          currency: Currency.eur,
          pricePerKg: 200,
          availability: 'Pour les gros volumes : vêtements, livres',
          fill: 0.3,
          sea: true,
        ),
      ];
    case DeliveryMode.suitcase:
      return [
        Departure(
          id: 'v1',
          mode: mode,
          title: 'Koffi part à Cotonou',
          depositBy: _day(now, 13),
          departsOn: _day(now, 15),
          arrival:
              'le ${_day(now, 15).day} ${_months[_day(now, 15).month - 1]}',
          currency: Currency.eur,
          availability: '12 kg libres',
          fill: 0.4,
          traveller: 'Koffi D.',
          route: 'Paris CDG → Cotonou',
          meeting: 'Remise à Paris 11e ou à Montreuil',
        ),
        Departure(
          id: 'v2',
          mode: mode,
          title: 'Mireille part à Cotonou',
          depositBy: _day(now, 21),
          departsOn: _day(now, 23),
          arrival:
              'le ${_day(now, 23).day} ${_months[_day(now, 23).month - 1]}',
          currency: Currency.eur,
          availability: '8 kg libres',
          fill: 0.2,
          traveller: 'Mireille A.',
          route: 'Lyon → Cotonou via Paris',
          meeting: 'Remise à Lyon 7e',
        ),
      ];
    case DeliveryMode.coach:
      // The next Tuesday and the next Friday.
      DateTime next(int weekday) {
        var d = _day(now, 1);
        while (d.weekday != weekday) {
          d = d.add(const Duration(days: 1));
        }
        return d;
      }

      return [
        for (final (id, title, weekday) in [
          ('c1', 'Car du mardi', DateTime.tuesday),
          ('c2', 'Car du vendredi', DateTime.friday),
        ])
          Departure(
            id: id,
            mode: mode,
            title: title,
            depositBy: next(weekday),
            departsOn: next(weekday),
            arrival: 'le lendemain',
            currency: Currency.xof,
            flatPrice: 2000,
            availability: 'Tous les mardis et vendredis',
          ),
      ];
    default:
      return const [];
  }
}

List<DropOffPoint> demoDropOffPoints(DeliveryMode mode) {
  switch (mode) {
    case DeliveryMode.groupedParcel:
      return [
        DropOffPoint(
          id: 'paris',
          mode: mode,
          city: 'Paris 18e',
          name: 'Afro Market, 12 rue Myrha',
          hours: 'du mardi au samedi, 10 h à 19 h',
        ),
        DropOffPoint(
          id: 'lyon',
          mode: mode,
          city: 'Lyon 7e',
          name: 'Association Racines, 4 rue Béchevelin',
          hours: 'le samedi, 10 h à 16 h',
        ),
        DropOffPoint(
          id: 'marseille',
          mode: mode,
          city: 'Marseille 3e',
          name: 'Épicerie Dantokpa, 88 bd National',
          hours: 'du lundi au samedi',
        ),
        DropOffPoint(
          id: 'bruxelles',
          mode: mode,
          city: 'Bruxelles',
          name: 'Maison des Béninois, Ixelles',
          hours: 'mercredi et samedi',
        ),
      ];
    case DeliveryMode.coach:
      return [
        DropOffPoint(
          id: 'lome',
          mode: mode,
          city: 'Lomé',
          name: "Gare routière d'Agbalépédogan, guichet partenaire",
          hours: '8 h à 16 h',
        ),
      ];
    default:
      return const [];
  }
}

/// The next five open days (never Sunday), a morning and an afternoon slot each.
List<DropSlot> demoVisitSlots(DateTime now) {
  final slots = <DropSlot>[];
  var d = _day(now, 0);
  while (slots.length < 10) {
    if (d.weekday != DateTime.sunday && !d.isBefore(_day(now, 0))) {
      slots.add(
        DropSlot(
          start: DateTime(d.year, d.month, d.day, 9),
          end: DateTime(d.year, d.month, d.day, 12),
        ),
      );
      slots.add(
        DropSlot(
          start: DateTime(d.year, d.month, d.day, 14),
          end: DateTime(d.year, d.month, d.day, 18),
        ),
      );
    }
    d = d.add(const Duration(days: 1));
  }
  return slots;
}
