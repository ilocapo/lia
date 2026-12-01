import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lia_core/lia_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../discover/data/association.dart';
import 'give_demo_data.dart';
import 'give_models.dart';

abstract class GiveRepository {
  Future<List<Departure>> departures(DeliveryMode mode);
  Future<List<DropOffPoint>> dropOffPoints(DeliveryMode mode);

  /// Slots to drop at the relay point or to visit the association.
  Future<List<DropSlot>> slots(DeliveryMode mode);

  /// Sends the offer. Throws if it could not be saved.
  Future<OfferReceipt> submit(Association association, OfferDraft draft);
}

/// The text kept with the offer: what is not in a table of its own.
String offerMessage(OfferDraft d, {required String conditionLabel}) =>
    [if (d.custom.isNotEmpty) d.custom.join(', '), conditionLabel].join(' · ');

class SupabaseGiveRepository implements GiveRepository {
  SupabaseGiveRepository(this._client);

  final SupabaseClient _client;

  static List<String> _departureModes(DeliveryMode m) => switch (m) {
    DeliveryMode.groupedParcel => ['grouped_parcel', 'sea_container'],
    DeliveryMode.suitcase => ['suitcase'],
    DeliveryMode.coach => ['coach'],
    _ => const [],
  };

  static String _dbMode(DeliveryMode m) => switch (m) {
    DeliveryMode.relay => 'relay',
    DeliveryMode.inPerson => 'in_person',
    DeliveryMode.coach => 'coach',
    DeliveryMode.groupedParcel => 'grouped_parcel',
    DeliveryMode.suitcase => 'suitcase',
    DeliveryMode.trip => 'trip',
  };

  @override
  Future<List<Departure>> departures(DeliveryMode mode) async {
    final rows = await _client
        .from('departures')
        .select()
        .eq('status', 'open')
        .inFilter('mode', _departureModes(mode))
        .order('departure_date');
    return [
      for (final r in rows)
        Departure(
          id: r['id'] as String,
          mode: mode,
          title: r['title'] as String,
          depositBy: DateTime.parse(r['deposit_deadline'] as String),
          departsOn: DateTime.parse(r['departure_date'] as String),
          arrival: (r['arrival_label'] as String?) ?? '',
          currency: r['currency'] == 'XOF' ? Currency.xof : Currency.eur,
          pricePerKg: (r['price_per_kg'] as num?)?.toInt(),
          flatPrice: (r['flat_price'] as num?)?.toInt(),
          availability: r['availability_label'] as String?,
          fill: _fill(r['booked_kg'], r['capacity_kg']),
          traveller: r['traveller_name'] as String?,
          route: r['route_label'] as String?,
          meeting: r['meeting_label'] as String?,
          sea: r['mode'] == 'sea_container',
        ),
    ];
  }

  static double _fill(Object? booked, Object? capacity) {
    final b = (booked as num?)?.toDouble() ?? 0;
    final c = (capacity as num?)?.toDouble() ?? 0;
    return c <= 0 ? 0 : (b / c).clamp(0, 1).toDouble();
  }

  @override
  Future<List<DropOffPoint>> dropOffPoints(DeliveryMode mode) async {
    final modes = _departureModes(mode);
    if (modes.isEmpty) return const [];
    final rows = await _client
        .from('drop_off_points')
        .select()
        .eq('active', true)
        .inFilter('mode', modes)
        .order('city');
    return [
      for (final r in rows)
        DropOffPoint(
          id: r['id'] as String,
          mode: mode,
          city: r['city'] as String,
          name: r['name'] as String,
          hours: r['hours_label'] as String?,
        ),
    ];
  }

  @override
  Future<List<DropSlot>> slots(DeliveryMode mode) async {
    if (mode != DeliveryMode.relay) return demoVisitSlots(DateTime.now());
    final rows = await _client
        .from('relay_slots')
        .select('id, starts_at, ends_at')
        .gte('starts_at', DateTime.now().toUtc().toIso8601String())
        .order('starts_at')
        .limit(60);
    return [
      for (final r in rows)
        DropSlot(
          id: r['id'] as String,
          start: DateTime.parse(r['starts_at'] as String).toLocal(),
          end: DateTime.parse(r['ends_at'] as String).toLocal(),
        ),
    ];
  }

  @override
  Future<OfferReceipt> submit(Association association, OfferDraft draft) async {
    final mode = draft.mode!;
    final org = await _client
        .from('organizations')
        .select('id')
        .eq('slug', association.slug)
        .single();
    final chosen = [
      for (final n in association.needs)
        if ((draft.quantities[n.id] ?? 0) > 0) n,
    ];
    final kg = draft.kg(association);
    final offer = await _client
        .from('offers')
        .insert({
          'org_id': org['id'],
          'need_id': chosen.isEmpty ? null : chosen.first.id,
          'mode': _dbMode(mode),
          'message': offerMessage(
            draft,
            conditionLabel: draft.goodCondition ? 'très bon état' : 'neufs',
          ),
          'relay_slot_id': draft.slot?.id,
          'departure_id': draft.departure?.id,
          'drop_off_point_id': draft.dropOff?.id,
          'trip_from': draft.tripFrom?.toIso8601String().substring(0, 10),
          'trip_to': draft.tripTo?.toIso8601String().substring(0, 10),
          'estimated_weight_kg': kg,
        })
        .select('id, tracking_code')
        .single();
    final items = [
      for (final n in chosen)
        if (n.itemId != null)
          {
            'offer_id': offer['id'],
            'need_item_id': n.itemId,
            'quantity': draft.quantities[n.id],
          },
    ];
    if (items.isNotEmpty) await _client.from('offer_items').insert(items);
    if (draft.departure != null) {
      await _client.from('departure_registrations').insert({
        'departure_id': draft.departure!.id,
        'offer_id': offer['id'],
        'drop_off_point_id': draft.dropOff?.id,
        'weight_kg': kg,
      });
    }
    return OfferReceipt(
      trackingCode: offer['tracking_code'] as String,
      orgName: association.shortName,
      what: '',
      abroad: draft.departure != null,
      depositBy: draft.departure?.depositBy,
    );
  }
}

/// Examples when no Supabase project is configured (the public preview):
/// nothing is saved anywhere.
class DemoGiveRepository implements GiveRepository {
  const DemoGiveRepository();

  @override
  Future<List<Departure>> departures(DeliveryMode mode) async =>
      demoDepartures(DateTime.now(), mode);

  @override
  Future<List<DropOffPoint>> dropOffPoints(DeliveryMode mode) async =>
      demoDropOffPoints(mode);

  @override
  Future<List<DropSlot>> slots(DeliveryMode mode) async =>
      demoVisitSlots(DateTime.now());

  @override
  Future<OfferReceipt> submit(
    Association association,
    OfferDraft draft,
  ) async => OfferReceipt(
    trackingCode: 'LIA-DEMO',
    orgName: association.shortName,
    what: '',
    abroad: draft.departure != null,
    depositBy: draft.departure?.depositBy,
  );
}

final giveRepositoryProvider = Provider<GiveRepository>(
  (ref) => LiaEnv.hasSupabase
      ? SupabaseGiveRepository(ref.watch(supabaseProvider))
      : const DemoGiveRepository(),
);

final departuresProvider = FutureProvider.family<List<Departure>, DeliveryMode>(
  (ref, mode) => ref.watch(giveRepositoryProvider).departures(mode),
);
final dropOffPointsProvider =
    FutureProvider.family<List<DropOffPoint>, DeliveryMode>(
      (ref, mode) => ref.watch(giveRepositoryProvider).dropOffPoints(mode),
    );
final slotsProvider = FutureProvider.family<List<DropSlot>, DeliveryMode>(
  (ref, mode) => ref.watch(giveRepositoryProvider).slots(mode),
);

/// The offer being typed, kept while the person moves between the steps.
class OfferDraftNotifier extends Notifier<OfferDraft> {
  @override
  OfferDraft build() => const OfferDraft();

  /// Starts a new offer for [slug], keeping the current one if it is the same.
  void start(String slug) {
    if (state.slug != slug) state = OfferDraft(slug: slug);
  }

  void set(OfferDraft Function(OfferDraft d) change) => state = change(state);

  void reset() => state = const OfferDraft();
}

final offerDraftProvider = NotifierProvider<OfferDraftNotifier, OfferDraft>(
  OfferDraftNotifier.new,
);
