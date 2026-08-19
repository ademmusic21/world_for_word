import 'package:flutter/material.dart';

import '../../services/place_service.dart';
import '../../services/word_service.dart';
import '../../screens/apply/apply_screen.dart';

class InspectScreen extends StatefulWidget {
  final String objectName;
  final String translation;
  final String category;
  final String discoveryId;

  final String? placeId;
  final String? placeName;

  const InspectScreen({
    super.key,
    required this.discoveryId,
    required this.objectName,
    required this.translation,
    required this.category,
    this.placeId,
    this.placeName,
  });

  @override
  State<InspectScreen> createState() => _InspectScreenState();
}

class _InspectScreenState extends State<InspectScreen> {
  final PlaceService _placeService = PlaceService();
  final WordService _wordService = WordService();

  bool _loadingWords = true;
  List<Map<String, dynamic>> _words = [];

  @override
  void initState() {
    super.initState();
    _loadWords();
  }

  Future<void> _loadWords() async {
    try {
      final words = await _wordService.getWordsForDiscovery(widget.discoveryId);

      if (!mounted) return;

      setState(() {
        _words = words;
        _loadingWords = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _loadingWords = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Fehler beim Laden der Wörter: $error')),
      );
    }
  }

  Widget _buildMainWordProgress() {
    if (_loadingWords) {
      return const SizedBox(height: 6, child: LinearProgressIndicator());
    }

    if (_words.isEmpty) {
      return const SizedBox.shrink();
    }

    final mainWord = _words.first;
    final progress = mainWord['learning_progress'];

    double familiarity = 0;

    if (progress is Map<String, dynamic>) {
      familiarity = (progress['familiarity'] as num?)?.toDouble() ?? 0;
    }

    familiarity = familiarity.clamp(0, 100);

    String status;

    if (progress == null || familiarity == 0) {
      status = 'Neu';
    } else if (familiarity >= 70) {
      status = 'Bekannt';
    } else {
      status = 'Wird gelernt';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              status,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.black54,
              ),
            ),
            Text(
              '${familiarity.round()}%',
              style: const TextStyle(fontSize: 13, color: Colors.black54),
            ),
          ],
        ),

        const SizedBox(height: 6),

        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: LinearProgressIndicator(
            value: familiarity / 100,
            minHeight: 7,
            backgroundColor: Colors.black12,
          ),
        ),
      ],
    );
  }

  Future<void> _assignToPlace() async {
    if (widget.placeId == null) return;

    try {
      await _placeService.assignDiscoveryToPlace(
        discoveryId: widget.discoveryId,
        placeId: widget.placeId!,
      );

      if (!mounted) return;

      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Fehler beim Hinzufügen: $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F2),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Inspect'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(32),
                ),
                child: const Icon(
                  Icons.table_restaurant_outlined,
                  color: Colors.white,
                  size: 72,
                ),
              ),
            ),

            const SizedBox(height: 28),

            Text(
              widget.objectName,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 4),

            Text(
              widget.translation,
              style: const TextStyle(fontSize: 22, color: Colors.black54),
            ),
            const SizedBox(height: 12),

            _buildMainWordProgress(),

            const SizedBox(height: 28),

            _InspectSection(
              icon: Icons.category_outlined,
              title: 'Kategorie',
              child: _InfoChip(label: widget.category),
            ),

            const SizedBox(height: 24),

            _InspectSection(
              icon: Icons.menu_book_outlined,
              title: 'Wörter',
              child: _buildWords(),
            ),

            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  // Audio kommt später
                },
                icon: const Icon(Icons.volume_up_outlined),
                label: const Text('Wort anhören'),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ApplyScreen(
                        discoveryId: widget.discoveryId,
                        discoveryName: widget.objectName,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.auto_awesome_outlined),
                label: const Text('Anwenden'),
              ),
            ),

            if (widget.placeId != null && widget.placeName != null) ...[
              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _assignToPlace,
                  icon: const Icon(Icons.add),
                  label: const Text('Diesem Ort hinzufügen'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildWords() {
    if (_loadingWords) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_words.isEmpty) {
      return const Text(
        'Noch keine zusätzlichen Wörter vorhanden.',
        style: TextStyle(color: Colors.black54),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final word in _words)
          _BilingualChip(
            native: word['translation']?.toString() ?? '',
            learning: word['word']?.toString() ?? '',
            progress: word['learning_progress'],
          ),
      ],
    );
  }
}

class _InspectSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;

  const _InspectSection({
    required this.icon,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}

class _BilingualChip extends StatelessWidget {
  final String native;
  final String learning;
  final dynamic progress;

  const _BilingualChip({
    required this.native,
    required this.learning,
    this.progress,
  });

  String get _status {
    if (progress == null) {
      return 'Neu';
    }

    final familiarity = (progress['familiarity'] as num?)?.toDouble() ?? 0;

    if (familiarity >= 70) {
      return 'Bekannt';
    }

    if (familiarity > 0) {
      return 'Wird gelernt';
    }

    return 'Neu';
  }

  double get _familiarity {
    if (progress == null) {
      return 0;
    }

    final value = (progress['familiarity'] as num?)?.toDouble() ?? 0;

    return value.clamp(0, 100);
  }

  @override
  Widget build(BuildContext context) {
    final familiarity = _familiarity;

    return Container(
      width: 160,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            learning,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 3),

          Text(
            native,
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),

          const SizedBox(height: 10),

          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: familiarity / 100,
              minHeight: 5,
              backgroundColor: Colors.black12,
            ),
          ),

          const SizedBox(height: 7),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _status,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.black54,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '${familiarity.round()}%',
                style: const TextStyle(fontSize: 11, color: Colors.black54),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;

  const _InfoChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black12),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
      ),
    );
  }
}
