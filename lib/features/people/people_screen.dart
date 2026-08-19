import 'package:flutter/material.dart';

import '../../services/people_service.dart';
import 'person_details_screen.dart';

class PeopleScreen extends StatefulWidget {
  const PeopleScreen({super.key});

  @override
  State<PeopleScreen> createState() => _PeopleScreenState();
}

class _PeopleScreenState extends State<PeopleScreen> {
  final PeopleService _peopleService = PeopleService();

  bool _loading = true;
  List<Map<String, dynamic>> _people = [];

  @override
  void initState() {
    super.initState();
    _loadPeople();
  }

  Future<void> _loadPeople() async {
    try {
      final people = await _peopleService.getPeople();

      if (!mounted) return;

      setState(() {
        _people = people;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Fehler beim Laden der Personen: $error')),
      );
    }
  }

  Future<void> _addPerson() async {
    final nameController = TextEditingController();

    String? selectedRelationship;

    final relationships = [
      'Mutter',
      'Vater',
      'Schwester',
      'Bruder',
      'Freund',
      'Freundin',
      'Kollege',
      'Kollegin',
      'Sonstige',
    ];

    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Person hinzufügen'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    autofocus: true,
                    decoration: const InputDecoration(
                      hintText: 'z. B. Mama',
                      labelText: 'Name',
                    ),
                  ),

                  const SizedBox(height: 16),

                  DropdownButtonFormField<String>(
                    value: selectedRelationship,
                    decoration: const InputDecoration(labelText: 'Beziehung'),
                    items: [
                      for (final relationship in relationships)
                        DropdownMenuItem(
                          value: relationship,
                          child: Text(relationship),
                        ),
                    ],
                    onChanged: (value) {
                      setDialogState(() {
                        selectedRelationship = value;
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Abbrechen'),
                ),
                FilledButton(
                  onPressed: () {
                    final name = nameController.text.trim();

                    if (name.isNotEmpty && selectedRelationship != null) {
                      Navigator.pop(context, {
                        'name': name,
                        'relationship': selectedRelationship!,
                      });
                    }
                  },
                  child: const Text('Hinzufügen'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();

    if (result == null) return;

    try {
      await _peopleService.createPerson(
        name: result['name']!,
        relationship: result['relationship'],
      );

      if (!mounted) return;

      await _loadPeople();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Fehler beim Erstellen der Person: $error')),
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
        title: const Text('Personen'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Meine Personen',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Menschen, die zu deiner Welt gehören.',
                    style: TextStyle(color: Colors.black54),
                  ),

                  const SizedBox(height: 32),

                  Expanded(
                    child: _people.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.people_outline,
                                  size: 56,
                                  color: Colors.black38,
                                ),

                                const SizedBox(height: 16),

                                const Text(
                                  'Noch keine Personen',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),

                                const SizedBox(height: 8),

                                const Text(
                                  'Füge jemanden aus deiner Welt hinzu.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.black54),
                                ),

                                const SizedBox(height: 20),

                                FilledButton.icon(
                                  onPressed: _addPerson,
                                  icon: const Icon(Icons.add),
                                  label: const Text('Person hinzufügen'),
                                ),
                              ],
                            ),
                          )
                        : ListView(
                            children: [
                              for (final person in _people)
                                Card(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  child: ListTile(
                                    leading: const CircleAvatar(
                                      child: Icon(Icons.person_outline),
                                    ),
                                    title: Text(
                                      person['name']?.toString() ??
                                          'Unbekannte Person',
                                    ),
                                    subtitle: Text(
                                      person['relationship']?.toString() ?? '',
                                    ),
                                    trailing: const Icon(Icons.chevron_right),
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => PersonDetailsScreen(
                                            personId: person['id'].toString(),
                                            personName:
                                                person['name']?.toString() ??
                                                'Unbekannte Person',
                                            relationship: person['relationship']
                                                ?.toString(),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                            ],
                          ),
                  ),

                  if (_people.isNotEmpty) ...[
                    const SizedBox(height: 16),

                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _addPerson,
                        icon: const Icon(Icons.add),
                        label: const Text('Person hinzufügen'),
                      ),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}
