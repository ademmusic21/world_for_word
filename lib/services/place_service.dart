import 'package:supabase_flutter/supabase_flutter.dart';

class PlaceService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<Map<String, dynamic>>> getPlaces() async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Kein angemeldeter Benutzer.');
    }

    final data = await _supabase
        .from('places')
        .select('id, name, parent_id, created_at, updated_at')
        .eq('user_id', user.id)
        .order('created_at');

    return List<Map<String, dynamic>>.from(data);
  }

  Future<void> createPlace({
    required String name,
    String? parentId,
  }) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Kein angemeldeter Benutzer.');
    }

    await _supabase.from('places').insert({
      'user_id': user.id,
      'name': name,
      'parent_id': parentId,
    });
  }

  Future<List<Map<String, dynamic>>> getChildPlaces(
    String parentId,
  ) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Kein angemeldeter Benutzer.');
    }

    final data = await _supabase
        .from('places')
        .select('id, name, parent_id, created_at, updated_at')
        .eq('user_id', user.id)
        .eq('parent_id', parentId)
        .order('created_at');

    return List<Map<String, dynamic>>.from(data);
  }

  Future<List<Map<String, dynamic>>> getRootPlaces() async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Kein angemeldeter Benutzer.');
    }

    final data = await _supabase
        .from('places')
        .select('id, name, parent_id, created_at, updated_at')
        .eq('user_id', user.id)
        .isFilter('parent_id', null)
        .order('created_at');

    return List<Map<String, dynamic>>.from(data);
  }

  Future<List<Map<String, dynamic>>> getDiscoveriesWithoutPlace() async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Kein angemeldeter Benutzer.');
    }

    final data = await _supabase
        .from('discoveries')
        .select('id, name, category, image_url, created_at')
        .eq('user_id', user.id)
        .isFilter('place_id', null)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(data);
  }

  Future<List<Map<String, dynamic>>> getDiscoveriesForPlace(
    String placeId,
  ) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Kein angemeldeter Benutzer.');
    }

    final data = await _supabase
        .from('discoveries')
        .select('id, name, category, image_url, created_at')
        .eq('user_id', user.id)
        .eq('place_id', placeId)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(data);
  }

  Future<void> assignDiscoveryToPlace({
    required String discoveryId,
    required String placeId,
  }) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Kein angemeldeter Benutzer.');
    }

    await _supabase
        .from('discoveries')
        .update({
          'place_id': placeId,
        })
        .eq('id', discoveryId)
        .eq('user_id', user.id);
  }
}