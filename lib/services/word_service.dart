import 'package:supabase_flutter/supabase_flutter.dart';

class WordService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<Map<String, dynamic>>> getWordsForDiscovery(
    String discoveryId,
  ) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Kein angemeldeter Benutzer.');
    }

    final data = await _supabase
        .from('words')
        .select('''
          id,
          discovery_id,
          language,
          word,
          translation,
          part_of_speech,
          example_sentence,
          example_translation,
          learning_progress (
            familiarity,
            correct_answers,
            incorrect_answers,
            last_reviewed_at,
            next_review_at
          )
        ''')
        .eq('user_id', user.id)
        .eq('discovery_id', discoveryId)
        .order('created_at');

    final results = <Map<String, dynamic>>[];

    for (final row in data) {
      final word = Map<String, dynamic>.from(row);

      final progress = word['learning_progress'];

      if (progress is List && progress.isNotEmpty) {
        word['learning_progress'] = progress.first;
      } else {
        word['learning_progress'] = null;
      }

      results.add(word);
    }

    return results;
  }
}