import 'package:supabase_flutter/supabase_flutter.dart';

class SentenceProgressService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<Map<String, dynamic>?> getProgress(
    String sentenceId,
  ) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Kein angemeldeter Benutzer.');
    }

    final data = await _supabase
        .from('sentence_progress')
        .select('''
          id,
          user_id,
          sentence_id,
          confidence,
          correct_answers,
          incorrect_answers,
          last_reviewed_at,
          next_review_at,
          created_at,
          updated_at
        ''')
        .eq('user_id', user.id)
        .eq('sentence_id', sentenceId)
        .maybeSingle();

    return data;
  }

  Future<void> saveResult({
    required String sentenceId,
    required int confidence,
    required bool correct,
  }) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Kein angemeldeter Benutzer.');
    }

    final existing = await getProgress(sentenceId);

    final now = DateTime.now();

    final previousCorrect =
        (existing?['correct_answers'] as int?) ?? 0;

    final previousIncorrect =
        (existing?['incorrect_answers'] as int?) ?? 0;

    final correctAnswers =
        previousCorrect + (correct ? 1 : 0);

    final incorrectAnswers =
        previousIncorrect + (correct ? 0 : 1);

    final nextReview = _calculateNextReview(
      confidence: confidence,
      correct: correct,
      now: now,
    );

    if (existing == null) {
      await _supabase.from('sentence_progress').insert({
        'user_id': user.id,
        'sentence_id': sentenceId,
        'confidence': confidence,
        'correct_answers': correctAnswers,
        'incorrect_answers': incorrectAnswers,
        'last_reviewed_at': now.toIso8601String(),
        'next_review_at': nextReview.toIso8601String(),
      });
    } else {
      await _supabase
          .from('sentence_progress')
          .update({
            'confidence': confidence,
            'correct_answers': correctAnswers,
            'incorrect_answers': incorrectAnswers,
            'last_reviewed_at': now.toIso8601String(),
            'next_review_at': nextReview.toIso8601String(),
            'updated_at': now.toIso8601String(),
          })
          .eq('id', existing['id'])
          .eq('user_id', user.id);
    }
  }

  DateTime _calculateNextReview({
    required int confidence,
    required bool correct,
    required DateTime now,
  }) {
    if (!correct) {
      return now.add(const Duration(hours: 6));
    }

    switch (confidence) {
      case 1:
        return now.add(const Duration(days: 1));

      case 2:
        return now.add(const Duration(days: 3));

      case 3:
        return now.add(const Duration(days: 7));

      default:
        return now.add(const Duration(days: 1));
    }
  }
}