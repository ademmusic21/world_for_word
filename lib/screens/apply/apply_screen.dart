import 'package:flutter/material.dart';

import '../../services/sentence_service.dart';

class ApplyScreen extends StatefulWidget {
  final String discoveryId;
  final String discoveryName;

  const ApplyScreen({
    super.key,
    required this.discoveryId,
    required this.discoveryName,
  });

  @override
  State<ApplyScreen> createState() => _ApplyScreenState();
}

class _ApplyScreenState extends State<ApplyScreen> {
  final SentenceService _sentenceService = SentenceService();

  bool _loading = true;
  List<Map<String, dynamic>> _sentences = [];

  @override
  void initState() {
    super.initState();
    _loadSentences();
  }

  Future<void> _loadSentences() async {
    try {
      final sentences =
          await _sentenceService.getSentencesForDiscovery(
        widget.discoveryId,
      );

      if (!mounted) return;

      setState(() {
        _sentences = sentences;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Fehler beim Laden der Beispielsätze: $error',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F2),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Anwenden'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_sentences.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.auto_awesome_outlined,
              size: 56,
              color: Colors.black38,
            ),

            const SizedBox(height: 16),

            const Text(
              'Noch keine Beispielsätze',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Für „${widget.discoveryName}“ wurden noch keine '
              'Beispielsätze erstellt.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.black54,
              ),
            ),
          ],
        ),
      );
    }

    return ListView(
      children: [
        Text(
          widget.discoveryName,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'So kannst du dieses Wort in echten Sätzen verwenden.',
          style: TextStyle(
            color: Colors.black54,
          ),
        ),

        const SizedBox(height: 24),

        for (final sentence in _sentences)
          _SentenceCard(
            sentence: sentence['sentence']?.toString() ?? '',
            translation: sentence['translation']?.toString() ?? '',
          ),
      ],
    );
  }
}

class _SentenceCard extends StatelessWidget {
  final String sentence;
  final String translation;

  const _SentenceCard({
    required this.sentence,
    required this.translation,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              sentence,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),

            if (translation.isNotEmpty) ...[
              const SizedBox(height: 10),

              Text(
                translation,
                style: const TextStyle(
                  fontSize: 15,
                  color: Colors.black54,
                  height: 1.4,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}