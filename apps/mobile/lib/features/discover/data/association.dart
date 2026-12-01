import 'package:flutter/foundation.dart';
import 'package:lia_core/lia_core.dart';

/// One thing an association is asking for ("Cahiers grand format, 26 of 40").
@immutable
class NeedLine {
  const NeedLine({
    required this.id,
    required this.label,
    required this.categoryId,
    required this.illustration,
    required this.wanted,
    required this.received,
    required this.unitPlural,
    required this.unitSingular,
    this.urgent = false,
    this.note,
    this.itemId,
    this.weightKg = 0,
  });

  final String id;
  final String label;
  final String categoryId;
  final String illustration;
  final int wanted;
  final int received;
  final String unitPlural;
  final String unitSingular;
  final bool urgent;
  final String? note;

  /// The need item an offer is attached to (null in the demo).
  final String? itemId;

  /// Weight of one unit, to estimate the parcel (0: carries no weight).
  final double weightKg;

  int get missing => (wanted - received).clamp(0, wanted);

  LiaIllustration get picture => LiaIllustration.fromName(illustration);

  /// "11 cahiers", "1 paire": what is still missing, with the right unit.
  String get missingLabel =>
      '$missing ${missing == 1 ? unitSingular : unitPlural}';
}

/// An association as shown in Explore and on its page.
@immutable
class Association {
  const Association({
    required this.slug,
    required this.name,
    required this.shortName,
    required this.city,
    required this.needs,
    this.area,
    this.beneficiaries,
    this.verifiedAt,
    this.foundedYear,
    this.story,
    this.mission = const [],
    this.leadName,
    this.staffLabel,
    this.photo,
  });

  final String slug;
  final String name;
  final String shortName;
  final String city;
  final String? area;

  /// "38 enfants de 3 à 16 ans".
  final String? beneficiaries;

  /// Day of the on-site visit and verification. Null: visit still to come.
  final DateTime? verifiedAt;
  final int? foundedYear;
  final String? story;
  final List<String> mission;
  final String? leadName;
  final String? staffLabel;
  final List<NeedLine> needs;

  /// A photo of the place (null: the mango banner with the objects).
  final LiaPhoto? photo;

  bool get verified => verifiedAt != null;

  String get place => area == null || area!.isEmpty ? city : '$city, $area';

  /// Up to three different pictures, taken from the needs.
  List<LiaIllustration> get pictures {
    final seen = <LiaIllustration>[];
    for (final n in needs) {
      if (!seen.contains(n.picture)) seen.add(n.picture);
      if (seen.length == 3) break;
    }
    return seen.isEmpty ? [LiaIllustration.colis] : seen;
  }

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    final haystack = [
      name,
      city,
      area ?? '',
      for (final n in needs) n.label,
    ].join(' ').toLowerCase();
    return haystack.contains(q);
  }
}
