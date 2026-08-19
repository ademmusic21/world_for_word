import 'package:flutter/material.dart';

import '../../services/people_service.dart';
import '../../services/place_service.dart';
import '../../services/discovery_service.dart';
import '../../services/sentence_service.dart';
import 'sentence_practice_screen.dart';

enum PracticeMode {
  places,
  people,
  discoveries,
}

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({
    super.key,
  });

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  final PeopleService _peopleService = PeopleService();
  final PlaceService _placeService = PlaceService();
  final DiscoveryService _discoveryService = DiscoveryService();
  final SentenceService _sentenceService = SentenceService();

  PracticeMode _mode = PracticeMode.people;

  bool _loading = true;

  // Personen
  List<Map<String, dynamic>> _people = [];
  Map<String, dynamic>? _selectedPerson;
  List<Map<String, dynamic>> _personDiscoveries = [];

  // Orte
  List<Map<String, dynamic>> _places = [];
  Map<String, dynamic>? _selectedPlace;
  List<Map<String, dynamic>> _placeDiscoveries = [];

  // Entdeckungen
  List<Map<String, dynamic>> _allDiscoveries = [];
  Map<String, dynamic>? _selectedDiscovery;

  @override
  void initState() {
    super.initState();
    _loadPracticeData();
  }

  Future<void> _loadPracticeData() async {
    try {
      final people = await _peopleService.getPeople();
      final places = await _placeService.getRootPlaces();

      if (!mounted) return;

      Map<String, dynamic>? selectedPerson;
      List<Map<String, dynamic>> personDiscoveries = [];

      if (people.isNotEmpty) {
        selectedPerson = people.first;

        personDiscoveries =
            await _peopleService.getDiscoveriesForPerson(
          selectedPerson['id'].toString(),
        );
      }

      final discoveries =
          await _placeService.getDiscoveriesWithoutPlace();

      if (!mounted) return;

      setState(() {
        _people = people;
        _selectedPerson = selectedPerson;
        _personDiscoveries = personDiscoveries;

        _places = places;

        _allDiscoveries = discoveries;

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
            'Fehler beim Laden der Übungen: $error',
          ),
        ),
      );
    }
  }

  Future<void> _selectPerson(
    Map<String, dynamic> person,
  ) async {
    setState(() {
      _loading = true;
    });

    try {
      final discoveries =
          await _peopleService.getDiscoveriesForPerson(
        person['id'].toString(),
      );

      if (!mounted) return;

      setState(() {
        _selectedPerson = person;
        _personDiscoveries = discoveries;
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
            'Fehler beim Laden: $error',
          ),
        ),
      );
    }
  }

  Future<void> _selectPlace(
    Map<String, dynamic> place,
  ) async {
    setState(() {
      _loading = true;
    });

    try {
      final discoveries =
          await _placeService.getDiscoveriesForPlace(
        place['id'].toString(),
      );

      if (!mounted) return;

      setState(() {
        _selectedPlace = place;
        _placeDiscoveries = discoveries;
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
            'Fehler beim Laden des Ortes: $error',
          ),
        ),
      );
    }
  }

  Future<void> _openDiscoveryPractice(
    Map<String, dynamic> discovery,
  ) async {
    final discoveryId = discovery['id']?.toString();

    if (discoveryId == null) {
      return;
    }

    try {
      final sentences =
          await _sentenceService.getSentencesForDiscovery(
        discoveryId,
      );

      if (!mounted) return;

      if (sentences.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Für diese Entdeckung gibt es noch keine Sätze.',
            ),
          ),
        );

        return;
      }

      final sentence = sentences.first;

      final sentenceText =
          sentence['sentence']?.toString() ?? '';

      final translation =
          sentence['translation']?.toString() ?? '';

      if (sentenceText.isEmpty || translation.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Dieser Satz ist noch nicht vollständig.',
            ),
          ),
        );

        return;
      }

      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => SentencePracticeScreen(
            sentenceId: sentence['id'].toString(),
            sentence: sentenceText,
            translation: translation,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Fehler beim Laden des Satzes: $error',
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
        title: const Text('Üben'),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : _buildBody(),
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Sprich über deine Welt.',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Lerne Sprache anhand von Menschen, Orten und Dingen, die du kennst.',
            style: TextStyle(
              color: Colors.black54,
              fontSize: 16,
            ),
          ),

          const SizedBox(height: 28),

          _buildModeSelector(),

          const SizedBox(height: 32),

          _buildModeContent(),
        ],
      ),
    );
  }

  Widget _buildModeSelector() {
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          ChoiceChip(
            selected: _mode == PracticeMode.people,
            label: const Text('Personen'),
            avatar: const Icon(
              Icons.people_outline,
              size: 18,
            ),
            onSelected: (_) {
              setState(() {
                _mode = PracticeMode.people;
              });
            },
          ),

          const SizedBox(width: 8),

          ChoiceChip(
            selected: _mode == PracticeMode.places,
            label: const Text('Orte'),
            avatar: const Icon(
              Icons.place_outlined,
              size: 18,
            ),
            onSelected: (_) {
              setState(() {
                _mode = PracticeMode.places;
              });
            },
          ),

          const SizedBox(width: 8),

          ChoiceChip(
            selected: _mode == PracticeMode.discoveries,
            label: const Text('Entdeckungen'),
            avatar: const Icon(
              Icons.lightbulb_outline,
              size: 18,
            ),
            onSelected: (_) {
              setState(() {
                _mode = PracticeMode.discoveries;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildModeContent() {
    switch (_mode) {
      case PracticeMode.people:
        return _buildPeopleMode();

      case PracticeMode.places:
        return _buildPlacesMode();

      case PracticeMode.discoveries:
        return _buildDiscoveriesMode();
    }
  }

  Widget _buildPeopleMode() {
    if (_people.isEmpty) {
      return _buildEmptyState(
        icon: Icons.people_outline,
        title: 'Noch keine Personen vorhanden.',
        description:
            'Füge zuerst eine Person zu deiner Welt hinzu.',
      );
    }

    final personName =
        _selectedPerson?['name']?.toString() ??
            'Unbekannte Person';

    final relationship =
        _selectedPerson?['relationship']?.toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Wen möchtest du beschreiben?',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 12),

        SizedBox(
          height: 52,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _people.length,
            separatorBuilder: (_, __) =>
                const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final person = _people[index];

              final selected =
                  person['id'].toString() ==
                      _selectedPerson?['id'].toString();

              return ChoiceChip(
                selected: selected,
                label: Text(
                  person['name']?.toString() ??
                      'Unbekannt',
                ),
                onSelected: (_) {
                  _selectPerson(person);
                },
              );
            },
          ),
        ),

        const SizedBox(height: 32),

        Center(
          child: Column(
            children: [
              const CircleAvatar(
                radius: 40,
                child: Icon(
                  Icons.person_outline,
                  size: 40,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                personName,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              if (relationship != null &&
                  relationship.isNotEmpty)
                Text(
                  relationship,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 16,
                  ),
                ),
            ],
          ),
        ),

        const SizedBox(height: 32),

        const Text(
          'Was gehört zu dieser Person?',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 12),

        if (_personDiscoveries.isEmpty)
          _buildEmptyCard(
            'Diese Person hat noch keine Entdeckungen.',
          )
        else
          for (final discovery in _personDiscoveries)
            _buildDiscoveryTile(discovery),
      ],
    );
  }

  Widget _buildPlacesMode() {
    if (_places.isEmpty) {
      return _buildEmptyState(
        icon: Icons.place_outlined,
        title: 'Noch keine Orte vorhanden.',
        description:
            'Füge zuerst einen Ort zu deiner Welt hinzu.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Wo möchtest du üben?',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 12),

        SizedBox(
          height: 52,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _places.length,
            separatorBuilder: (_, __) =>
                const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final place = _places[index];

              final selected =
                  place['id'].toString() ==
                      _selectedPlace?['id'].toString();

              return ChoiceChip(
                selected: selected,
                label: Text(
                  place['name']?.toString() ??
                      'Unbekannter Ort',
                ),
                onSelected: (_) {
                  _selectPlace(place);
                },
              );
            },
          ),
        ),

        const SizedBox(height: 28),

        if (_selectedPlace == null)
          _buildEmptyCard(
            'Wähle einen Ort aus.',
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Column(
                  children: [
                    const Icon(
                      Icons.place_outlined,
                      size: 64,
                    ),

                    const SizedBox(height: 12),

                    Text(
                      _selectedPlace?['name']?.toString() ??
                          'Unbekannter Ort',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              const Text(
                'Was gehört zu diesem Ort?',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 12),

              if (_placeDiscoveries.isEmpty)
                _buildEmptyCard(
                  'Dieser Ort hat noch keine Entdeckungen.',
                )
              else
                for (final discovery in _placeDiscoveries)
                  _buildDiscoveryTile(discovery),
            ],
          ),
      ],
    );
  }

  Widget _buildDiscoveriesMode() {
    if (_allDiscoveries.isEmpty) {
      return _buildEmptyState(
        icon: Icons.lightbulb_outline,
        title: 'Noch keine Entdeckungen vorhanden.',
        description:
            'Entdecke zuerst etwas in deiner Welt.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Was möchtest du üben?',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 12),

        for (final discovery in _allDiscoveries)
          _buildDiscoveryTile(discovery),
      ],
    );
  }

  Widget _buildDiscoveryTile(
    Map<String, dynamic> discovery,
  ) {
    final name =
        discovery['name']?.toString() ?? 'Unbekannt';

    final category =
        discovery['category']?.toString() ?? '';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: const Icon(
          Icons.lightbulb_outline,
        ),

        title: Text(name),

        subtitle: category.isEmpty
            ? null
            : Text(category),

        trailing: const Icon(
          Icons.chevron_right,
        ),

        onTap: () {
          _openDiscoveryPractice(discovery);
        },
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 48,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 64,
              color: Colors.black38,
            ),

            const SizedBox(height: 16),

            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyCard(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.black12,
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.black54,
        ),
      ),
    );
  }
}