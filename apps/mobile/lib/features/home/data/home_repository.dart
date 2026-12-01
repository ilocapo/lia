import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lia_core/lia_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The need shown in the big yellow card of the home screen.
@immutable
class HeroNeed {
  const HeroNeed({
    required this.needId,
    required this.orgSlug,
    required this.orgShortName,
    required this.city,
    required this.unitPlural,
    required this.received,
    required this.wanted,
  });

  final String needId;
  final String orgSlug;
  final String orgShortName;
  final String city;
  final String unitPlural;
  final int received;
  final int wanted;

  int get missing => (wanted - received).clamp(0, wanted);
  double get ratio => wanted == 0 ? 0 : received / wanted;
}

@immutable
class Category {
  const Category({
    required this.id,
    required this.labelFr,
    required this.labelEn,
    required this.illustration,
  });

  final String id;
  final String labelFr;
  final String labelEn;
  final String illustration;

  String label(String languageCode) => languageCode == 'en' ? labelEn : labelFr;

  LiaIllustration get picture =>
      LiaIllustration.values.asNameMap()[illustration] ??
      LiaIllustration.cahier;
}

abstract class HomeRepository {
  Future<HeroNeed?> heroNeed();
  Future<List<Category>> categories();
}

class SupabaseHomeRepository implements HomeRepository {
  SupabaseHomeRepository(this._client);

  final SupabaseClient _client;

  /// "Almost there" motivates most: the open object need closest to its goal.
  @override
  Future<HeroNeed?> heroNeed() async {
    final rows = await _client
        .from('needs')
        .select(
          'id, organizations!inner(slug, short_name, city), need_items(unit_plural, quantity_wanted, quantity_received)',
        )
        .eq('status', 'open')
        .eq('kind', 'object')
        .limit(50);
    HeroNeed? best;
    for (final r in rows) {
      final items = (r['need_items'] as List).cast<Map<String, dynamic>>();
      if (items.isEmpty) continue;
      final org = r['organizations'] as Map<String, dynamic>;
      final wanted = items.fold<int>(
        0,
        (s, i) => s + (i['quantity_wanted'] as int),
      );
      final received = items.fold<int>(
        0,
        (s, i) => s + (i['quantity_received'] as int),
      );
      final need = HeroNeed(
        needId: r['id'] as String,
        orgSlug: org['slug'] as String,
        orgShortName: org['short_name'] as String,
        city: org['city'] as String,
        unitPlural: items.first['unit_plural'] as String,
        received: received,
        wanted: wanted,
      );
      if (need.missing > 0 && (best == null || need.ratio > best.ratio)) {
        best = need;
      }
    }
    return best;
  }

  @override
  Future<List<Category>> categories() async {
    final rows = await _client
        .from('categories')
        .select()
        .order('sort', ascending: true);
    return [
      for (final r in rows)
        Category(
          id: r['id'] as String,
          labelFr: r['label_fr'] as String,
          labelEn: r['label_en'] as String,
          illustration: r['illustration'] as String,
        ),
    ];
  }
}

/// Examples from the prototype, shown when no Supabase project is configured
/// (the public preview). Never mixed with real data.
class DemoHomeRepository implements HomeRepository {
  const DemoHomeRepository();

  @override
  Future<HeroNeed?> heroNeed() async => const HeroNeed(
    needId: 'cahiers',
    orgSlug: 'les-colombes',
    orgShortName: 'Les Colombes',
    city: 'Abomey-Calavi',
    unitPlural: 'cahiers',
    received: 26,
    wanted: 40,
  );

  @override
  Future<List<Category>> categories() async => const [
    Category(
      id: 'scolaire',
      labelFr: 'Fournitures',
      labelEn: 'School supplies',
      illustration: 'cahier',
    ),
    Category(
      id: 'vetements',
      labelFr: 'Vêtements',
      labelEn: 'Clothes',
      illustration: 'sandales',
    ),
    Category(
      id: 'hygiene',
      labelFr: 'Hygiène',
      labelEn: 'Hygiene',
      illustration: 'hygiene',
    ),
    Category(
      id: 'numerique',
      labelFr: 'Numérique',
      labelEn: 'Digital',
      illustration: 'numerique',
    ),
    Category(
      id: 'savoir',
      labelFr: 'Savoir-faire',
      labelEn: 'Know-how',
      illustration: 'savoir',
    ),
  ];
}

final homeRepositoryProvider = Provider<HomeRepository>(
  (ref) => LiaEnv.hasSupabase
      ? SupabaseHomeRepository(ref.watch(supabaseProvider))
      : const DemoHomeRepository(),
);

final heroNeedProvider = FutureProvider<HeroNeed?>(
  (ref) => ref.watch(homeRepositoryProvider).heroNeed(),
);
final categoriesProvider = FutureProvider<List<Category>>(
  (ref) => ref.watch(homeRepositoryProvider).categories(),
);
