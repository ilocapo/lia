import 'package:flutter/foundation.dart';
import 'package:lia_core/lia_core.dart';

import '../../discover/data/association.dart';

/// A dated departure (grouped parcel, container, suitcase, coach).
@immutable
class Departure {
  const Departure({
    required this.id,
    required this.mode,
    required this.title,
    required this.depositBy,
    required this.departsOn,
    required this.arrival,
    required this.currency,
    this.pricePerKg,
    this.flatPrice,
    this.availability,
    this.fill = 0,
    this.traveller,
    this.route,
    this.meeting,
    this.sea = false,
  });

  final String id;

  /// [DeliveryMode.groupedParcel] (also containers), [suitcase] or [coach].
  final DeliveryMode mode;
  final String title;
  final DateTime depositBy;
  final DateTime departsOn;

  /// "vers le 21 octobre": a label, the date is only an estimate.
  final String arrival;
  final Currency currency;

  /// In the smallest unit of [currency] (euro cents, or whole F CFA).
  final int? pricePerKg;
  final int? flatPrice;
  final String? availability;

  /// 0..1: how full the departure already is.
  final double fill;
  final String? traveller;
  final String? route;
  final String? meeting;
  final bool sea;

  bool get isFree => (pricePerKg ?? 0) == 0 && (flatPrice ?? 0) == 0;

  /// What the donor pays at drop-off, in F CFA (never paid in the app).
  int costXof(int kg) {
    int xof(int amount) =>
        currency == Currency.eur ? eurCentsToXof(amount) : amount;
    if (flatPrice != null && flatPrice! > 0) return xof(flatPrice!);
    if (pricePerKg != null && pricePerKg! > 0) return xof(pricePerKg! * kg);
    return 0;
  }
}

/// Where to drop a parcel before a departure.
@immutable
class DropOffPoint {
  const DropOffPoint({
    required this.id,
    required this.mode,
    required this.city,
    required this.name,
    this.hours,
  });

  final String id;
  final DeliveryMode mode;
  final String city;
  final String name;
  final String? hours;
}

/// A slot at the relay point or at the association.
@immutable
class DropSlot {
  const DropSlot({this.id, required this.start, required this.end});

  /// Null for slots made up on the spot (no relay slot in the database).
  final String? id;
  final DateTime start;
  final DateTime end;

  bool get isMorning => start.hour < 13;
  DateTime get day => DateTime(start.year, start.month, start.day);
}

/// What the person typed so far in the "Aider" flow.
@immutable
class OfferDraft {
  const OfferDraft({
    this.slug = '',
    this.quantities = const {},
    this.custom = const [],
    this.goodCondition = false,
    this.mode,
    this.departure,
    this.dropOff,
    this.weightKg,
    this.slot,
    this.tripFrom,
    this.tripTo,
    this.engaged = false,
  });

  final String slug;

  /// Quantity by [NeedLine.id].
  final Map<String, int> quantities;

  /// "Proposer autre chose".
  final List<String> custom;

  /// False: new. True: very good condition.
  final bool goodCondition;
  final DeliveryMode? mode;
  final Departure? departure;
  final DropOffPoint? dropOff;

  /// Set when the person changes the estimate.
  final int? weightKg;
  final DropSlot? slot;
  final DateTime? tripFrom;
  final DateTime? tripTo;
  final bool engaged;

  int get itemCount =>
      quantities.values.fold(0, (s, q) => s + q) + custom.length;

  /// Estimated parcel weight: the items' weight, 500 g for "something else".
  int estimatedKg(Association a) {
    var kg = custom.length * 0.5;
    for (final n in a.needs) {
      kg += (quantities[n.id] ?? 0) * n.weightKg;
    }
    return kg.ceil().clamp(1, 999);
  }

  int kg(Association a) => weightKg ?? estimatedKg(a);

  OfferDraft copyWith({
    Map<String, int>? quantities,
    List<String>? custom,
    bool? goodCondition,
    DeliveryMode? mode,
    Departure? Function()? departure,
    DropOffPoint? Function()? dropOff,
    int? Function()? weightKg,
    DropSlot? Function()? slot,
    DateTime? tripFrom,
    DateTime? tripTo,
    bool? engaged,
  }) => OfferDraft(
    slug: slug,
    quantities: quantities ?? this.quantities,
    custom: custom ?? this.custom,
    goodCondition: goodCondition ?? this.goodCondition,
    mode: mode ?? this.mode,
    departure: departure != null ? departure() : this.departure,
    dropOff: dropOff != null ? dropOff() : this.dropOff,
    weightKg: weightKg != null ? weightKg() : this.weightKg,
    slot: slot != null ? slot() : this.slot,
    tripFrom: tripFrom ?? this.tripFrom,
    tripTo: tripTo ?? this.tripTo,
    engaged: engaged ?? this.engaged,
  );
}

/// What comes back once the offer is sent.
@immutable
class OfferReceipt {
  const OfferReceipt({
    required this.trackingCode,
    required this.orgName,
    required this.what,
    required this.abroad,
    this.depositBy,
  });

  /// Written on the parcel: LIA-0112-417.
  final String trackingCode;
  final String orgName;
  final String what;
  final bool abroad;
  final DateTime? depositBy;
}
