import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lia_core/lia_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'association.dart';
import 'demo_data.dart';

abstract class DiscoverRepository {
  /// Every published association, with its open needs.
  Future<List<Association>> associations();
}

class SupabaseDiscoverRepository implements DiscoverRepository {
  SupabaseDiscoverRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Association>> associations() async {
    final rows = await _client
        .from('organizations')
        .select(
          'slug, name, short_name, city, area, beneficiaries_label, '
          'verified_at, founded_year, story, mission, lead_name, staff_label, '
          'needs(id, title, category_id, illustration, urgent, note, status, '
          'need_items(id, unit_plural, unit_singular, quantity_wanted, quantity_received, weight_kg, sort))',
        )
        .not('published_at', 'is', null)
        .order('name');
    return [for (final r in rows) _association(r)];
  }

  static Association _association(Map<String, dynamic> r) {
    final needs = <NeedLine>[];
    for (final n
        in (r['needs'] as List? ?? const []).cast<Map<String, dynamic>>()) {
      if (n['status'] != 'open') continue;
      final items = (n['need_items'] as List? ?? const [])
          .cast<Map<String, dynamic>>();
      if (items.isEmpty) continue;
      items.sort(
        (a, b) => (a['sort'] as int? ?? 0).compareTo(b['sort'] as int? ?? 0),
      );
      final wanted = items.fold<int>(
        0,
        (s, i) => s + (i['quantity_wanted'] as int),
      );
      final received = items.fold<int>(
        0,
        (s, i) => s + (i['quantity_received'] as int),
      );
      needs.add(
        NeedLine(
          id: n['id'] as String,
          label: n['title'] as String,
          categoryId: n['category_id'] as String,
          illustration: (n['illustration'] as String?) ?? 'cahier',
          wanted: wanted,
          received: received,
          unitPlural: items.first['unit_plural'] as String,
          unitSingular: items.first['unit_singular'] as String,
          urgent: n['urgent'] == true,
          note: n['note'] as String?,
          itemId: items.first['id'] as String?,
          weightKg: (items.first['weight_kg'] as num?)?.toDouble() ?? 0,
        ),
      );
    }
    final verified = r['verified_at'] as String?;
    return Association(
      slug: r['slug'] as String,
      name: r['name'] as String,
      shortName: r['short_name'] as String,
      city: r['city'] as String,
      area: r['area'] as String?,
      beneficiaries: r['beneficiaries_label'] as String?,
      verifiedAt: verified == null ? null : DateTime.parse(verified),
      foundedYear: r['founded_year'] as int?,
      story: r['story'] as String?,
      mission: (r['mission'] as List? ?? const []).cast<String>(),
      leadName: r['lead_name'] as String?,
      staffLabel: r['staff_label'] as String?,
      needs: needs,
    );
  }
}

/// Examples from the prototype, shown when no Supabase project is configured
/// (the public preview). Never mixed with real data.
class DemoDiscoverRepository implements DiscoverRepository {
  const DemoDiscoverRepository();

  @override
  Future<List<Association>> associations() async => demoAssociations;
}

final discoverRepositoryProvider = Provider<DiscoverRepository>(
  (ref) => LiaEnv.hasSupabase
      ? SupabaseDiscoverRepository(ref.watch(supabaseProvider))
      : const DemoDiscoverRepository(),
);

final associationsProvider = FutureProvider<List<Association>>(
  (ref) => ref.watch(discoverRepositoryProvider).associations(),
);
