import 'package:supabase_flutter/supabase_flutter.dart';

class DiscoveryService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // ------------------------------------------------------------
  // ENTDECKUNG ERSTELLEN
  // ------------------------------------------------------------

  Future<void> createDiscovery({
    required String name,
    required String category,
    String? imageUrl,
    List<String> children = const [],
    String? placeId,
  }) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Kein angemeldeter Benutzer.');
    }

    final discovery = await _supabase
        .from('discoveries')
        .insert({
          'user_id': user.id,
          'name': name,
          'category': category,
          'image_url': imageUrl,
          'place_id': placeId,
        })
        .select('id')
        .single();

    final discoveryId = discovery['id'].toString();

    // ------------------------------------------------------------
    // HAUPTWORT
    // ------------------------------------------------------------

    await _supabase.from('words').insert({
      'user_id': user.id,
      'discovery_id': discoveryId,
      'language': 'en',
      'word': _englishWord(name),
      'translation': name,
    });

    // ------------------------------------------------------------
    // UNTERBEGRIFFE
    // ------------------------------------------------------------

    for (final child in children) {
      final trimmedChild = child.trim();

      if (trimmedChild.isEmpty) {
        continue;
      }

      await _supabase.from('words').insert({
        'user_id': user.id,
        'discovery_id': discoveryId,
        'language': 'en',
        'word': _englishWord(trimmedChild),
        'translation': trimmedChild,
      });
    }
  }

  // ------------------------------------------------------------
  // LETZTE ENTDECKUNGEN
  // ------------------------------------------------------------

  Future<List<Map<String, dynamic>>> getRecentDiscoveries({
    int limit = 10,
  }) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Kein angemeldeter Benutzer.');
    }

    final data = await _supabase
        .from('discoveries')
        .select(
          'id, name, category, image_url, place_id, created_at',
        )
        .eq('user_id', user.id)
        .order('created_at', ascending: false)
        .limit(limit);

    return List<Map<String, dynamic>>.from(data);
  }

  // ------------------------------------------------------------
  // ENGLISCHES WORT
  // ------------------------------------------------------------

  String _englishWord(String name) {
    switch (name.toLowerCase()) {
      case 'tisch':
        return 'table';

      case 'schublade':
        return 'drawer';

      case 'tischplatte':
        return 'tabletop';

      case 'tischbein':
        return 'table leg';

      case 'spüle':
        return 'sink';

      case 'wasserhahn':
        return 'faucet';

      case 'abfluss':
        return 'drain';

      case 'becken':
        return 'basin';

      case 'fenster':
        return 'window';

      case 'glas':
        return 'glass';

      case 'rahmen':
        return 'frame';

      default:
        return name;
    }
  }
}