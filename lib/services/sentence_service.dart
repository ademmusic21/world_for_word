import 'package:supabase_flutter/supabase_flutter.dart';

class SentenceService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<Map<String, dynamic>>> getSentencesForDiscovery(
    String discoveryId,
  ) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Kein angemeldeter Benutzer.');
    }

    final data = await _supabase
        .from('sentences')
        .select('''
          id,
          discovery_id,
          language,
          sentence,
          translation,
          created_at
        ''')
        .eq('user_id', user.id)
        .eq('discovery_id', discoveryId)
        .order('created_at');

    return List<Map<String, dynamic>>.from(data);
  }
}