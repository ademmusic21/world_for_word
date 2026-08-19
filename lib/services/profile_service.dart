import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<void> createProfile({
    required String name,
    required String nativeLanguage,
    required String learningLanguage,
  }) async {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw Exception('Kein angemeldeter Benutzer.');
    }

    await _client.from('profiles').insert({
      'id': user.id,
      'name': name,
      'native_language': nativeLanguage,
      'learning_language': learningLanguage,
    });
  }

  Future<Map<String, dynamic>?> getCurrentProfile() async {
    final user = _client.auth.currentUser;

    if (user == null) {
      return null;
    }

    return await _client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();
  }
}