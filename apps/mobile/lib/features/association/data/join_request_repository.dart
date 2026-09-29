import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lia_core/lia_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum OrgKind { orphanage, dayCentre, association, other }

/// "Nous voulons rejoindre Lia": a contact request, not a sign-up.
abstract class JoinRequestRepository {
  Future<void> send({
    required String orgName,
    required OrgKind kind,
    required String city,
    required String managerName,
    required String whatsappPhone,
    String? message,
  });
}

class SupabaseJoinRequestRepository implements JoinRequestRepository {
  SupabaseJoinRequestRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<void> send({
    required String orgName,
    required OrgKind kind,
    required String city,
    required String managerName,
    required String whatsappPhone,
    String? message,
  }) async {
    await _client.from('join_requests').insert({
      'org_name': orgName,
      'org_kind': switch (kind) {
        OrgKind.orphanage => 'orphanage',
        OrgKind.dayCentre => 'day_centre',
        OrgKind.association => 'association',
        OrgKind.other => 'other',
      },
      'city': city,
      'manager_name': managerName,
      'whatsapp_phone': whatsappPhone,
      'message': message,
    });
  }
}

final joinRequestRepositoryProvider = Provider<JoinRequestRepository>(
  (ref) => SupabaseJoinRequestRepository(ref.watch(supabaseProvider)),
);

/// Benin mobile numbers: 10 digits starting with 01 (8 digits = old format,
/// "01" is added). Returns the international form, or null when invalid.
String? normalizeBeninPhone(String input) {
  var digits = input.replaceAll(RegExp(r'\D'), '');
  if (digits.startsWith('229') && digits.length > 10) {
    digits = digits.substring(3);
  }
  if (digits.length == 8) digits = '01$digits';
  if (digits.length != 10 || !digits.startsWith('01')) return null;
  return '+229$digits';
}
