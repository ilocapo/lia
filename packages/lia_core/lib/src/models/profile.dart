import 'package:flutter/foundation.dart';

import '../config/country.dart';

enum AppRole { donor, orgMember, admin }

/// The signed-in user's row in `public.profiles`.
@immutable
class Profile {
  const Profile({
    required this.id,
    this.role = AppRole.donor,
    this.firstName,
    this.lastInitial,
    this.city,
    this.countryCode = 'BJ',
    this.language = 'fr',
    this.phone,
    this.adultConfirmedAt,
    this.consentNewsEmail = false,
    this.consentAnalytics = false,
    this.deletionRequestedAt,
  });

  final String id;
  final AppRole role;
  final String? firstName;
  final String? lastInitial;
  final String? city;
  final String countryCode;
  final String language;
  final String? phone;
  final DateTime? adultConfirmedAt;
  final bool consentNewsEmail;
  final bool consentAnalytics;
  final DateTime? deletionRequestedAt;

  /// "Faisons connaissance" is done: first name given and 18+ confirmed.
  bool get isComplete =>
      (firstName?.trim().isNotEmpty ?? false) && adultConfirmedAt != null;

  Country get country => Country.byCode(countryCode);

  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
    id: j['id'] as String,
    role: switch (j['role']) {
      'admin' => AppRole.admin,
      'org_member' => AppRole.orgMember,
      _ => AppRole.donor,
    },
    firstName: j['first_name'] as String?,
    lastInitial: j['last_initial'] as String?,
    city: j['city'] as String?,
    countryCode: (j['country_code'] as String?) ?? 'BJ',
    language: (j['language'] as String?) ?? 'fr',
    phone: j['phone'] as String?,
    adultConfirmedAt: _date(j['adult_confirmed_at']),
    consentNewsEmail: (j['consent_news_email'] as bool?) ?? false,
    consentAnalytics: (j['consent_analytics'] as bool?) ?? false,
    deletionRequestedAt: _date(j['deletion_requested_at']),
  );

  static DateTime? _date(Object? v) =>
      v is String ? DateTime.tryParse(v) : null;
}
