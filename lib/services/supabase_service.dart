import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<String?> testConnection() async {
    try {
      final data = await _client
          .from('test_connection')
          .select('message')
          .limit(1)
          .maybeSingle();

      return data?['message'] as String?;
    } catch (error) {
      print('Supabase Fehler: $error');
      return null;
    }
  }
}