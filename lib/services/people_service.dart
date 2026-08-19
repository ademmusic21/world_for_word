import 'package:supabase_flutter/supabase_flutter.dart';

class PeopleService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<Map<String, dynamic>>> getPeople() async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Kein angemeldeter Benutzer.');
    }

    final data = await _supabase
        .from('people')
        .select('id, name, relationship, created_at, updated_at')
        .eq('user_id', user.id)
        .order('created_at');

    return List<Map<String, dynamic>>.from(data);
  }

  Future<void> createPerson({
    required String name,
    String? relationship,
  }) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Kein angemeldeter Benutzer.');
    }

    await _supabase.from('people').insert({
      'user_id': user.id,
      'name': name,
      'relationship': relationship,
    });
  }

  Future<List<Map<String, dynamic>>> getDiscoveriesForPerson(
    String personId,
  ) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Kein angemeldeter Benutzer.');
    }

    final data = await _supabase
        .from('person_discoveries')
        .select('''
          discovery_id,
          discoveries (
            id,
            name,
            category,
            image_url,
            created_at
          )
        ''')
        .eq('person_id', personId);

    final results = <Map<String, dynamic>>[];

    for (final row in data) {
      final discovery = row['discoveries'];

      if (discovery != null) {
        results.add(Map<String, dynamic>.from(discovery));
      }
    }

    return results;
  }

  Future<void> assignDiscoveryToPerson({
    required String discoveryId,
    required String personId,
  }) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Kein angemeldeter Benutzer.');
    }

    await _supabase.from('person_discoveries').insert({
      'person_id': personId,
      'discovery_id': discoveryId,
    });
  }

  Future<List<Map<String, dynamic>>> getDiscoveriesWithoutPerson() async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Kein angemeldeter Benutzer.');
    }

    final allDiscoveries = await _supabase
        .from('discoveries')
        .select('id, name, category, image_url, created_at')
        .eq('user_id', user.id)
        .order('created_at', ascending: false);

    final links = await _supabase
        .from('person_discoveries')
        .select('discovery_id');

    final assignedIds = links
        .map((row) => row['discovery_id'].toString())
        .toSet();

    return List<Map<String, dynamic>>.from(
      allDiscoveries.where(
        (discovery) => !assignedIds.contains(discovery['id'].toString()),
      ),
    );
  }
}
