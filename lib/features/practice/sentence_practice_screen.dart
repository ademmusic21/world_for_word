import 'package:flutter/material.dart';

class SentencePracticeScreen extends StatefulWidget {
  final String sentenceId;
  final String sentence;
  final String translation;

  const SentencePracticeScreen({
    super.key,
    required this.sentenceId,
    required this.sentence,
    required this.translation,
  });

  @override
  State<SentencePracticeScreen> createState() =>
      _SentencePracticeScreenState();
}

class _SentencePracticeScreenState
    extends State<SentencePracticeScreen> {
  final TextEditingController _answerController =
      TextEditingController();

  bool _checked = false;
  int? _confidence;

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  void _checkAnswer() {
    if (_answerController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Schreibe zuerst deine Übersetzung.'),
        ),
      );
      return;
    }

    setState(() {
      _checked = true;
    });
  }

  void _selectConfidence(int value) {
    setState(() {
      _confidence = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F2),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Üben'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Übersetze den Satz.',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Versuche dich zuerst selbst zu erinnern.',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 40),

            // Deutscher Satz
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Colors.black12,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Satz',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    widget.translation,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Antwort
            const Text(
              'Deine Übersetzung',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: _answerController,
              enabled: !_checked,
              maxLines: 4,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                hintText: 'Schreibe deine Übersetzung ...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(
                    color: Colors.black12,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(
                    color: Colors.black12,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Prüfen
            if (!_checked)
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _checkAnswer,
                  child: const Text('Antwort prüfen'),
                ),
              ),

            // Auflösung
            if (_checked) ...[
              const SizedBox(height: 16),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Colors.black12,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Richtige Übersetzung',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      widget.sentence,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              const Text(
                'Wie sicher warst du dir?',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Es geht nicht darum, ob du geraten hast. '
                'Wir möchten wissen, wie sicher du dich gefühlt hast.',
                style: TextStyle(
                  color: Colors.black54,
                ),
              ),

              const SizedBox(height: 20),

              _ConfidenceButton(
                value: 1,
                title: 'Unsicher',
                subtitle: 'Ich wusste es kaum oder habe geraten.',
                icon: Icons.sentiment_dissatisfied_outlined,
                selected: _confidence == 1,
                onTap: () => _selectConfidence(1),
              ),

              const SizedBox(height: 10),

              _ConfidenceButton(
                value: 2,
                title: 'Ziemlich sicher',
                subtitle: 'Ich war mir nicht ganz sicher.',
                icon: Icons.sentiment_neutral_outlined,
                selected: _confidence == 2,
                onTap: () => _selectConfidence(2),
              ),

              const SizedBox(height: 10),

              _ConfidenceButton(
                value: 3,
                title: 'Sehr sicher',
                subtitle: 'Ich wusste es sofort.',
                icon: Icons.sentiment_satisfied_outlined,
                selected: _confidence == 3,
                onTap: () => _selectConfidence(3),
              ),

              if (_confidence != null) ...[
                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: const Text('Weiter'),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _ConfidenceButton extends StatelessWidget {
  final int value;
  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ConfidenceButton({
    required this.value,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: selected
                ? Colors.black.withValues(alpha: 0.06)
                : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected
                  ? Colors.black
                  : Colors.black12,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 30,
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),

              if (selected)
                const Icon(
                  Icons.check_circle,
                ),
            ],
          ),
        ),
      ),
    );
  }
}