import 'package:flutter/material.dart';
import '../../services/place_service.dart';
import 'place_details_screen.dart';

class PlacesScreen extends StatefulWidget {
  const PlacesScreen({super.key});

  @override
  State<PlacesScreen> createState() => _PlacesScreenState();
}

class _PlacesScreenState extends State<PlacesScreen> {
  final PlaceService _placeService = PlaceService();

  bool _loading = true;
  List<Map<String, dynamic>> _places = [];

  @override
  void initState() {
    super.initState();
    _loadPlaces();
  }

  Future<void> _addPlace() async {
    final controller = TextEditingController();

    final name = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Neuen Ort hinzufügen'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'z. B. Café',
              labelText: 'Ort',
            ),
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
                final value = controller.text.trim();

                if (value.isNotEmpty) {
                  Navigator.pop(context, value);
                }
              },
              child: const Text('Hinzufügen'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (name == null || name.isEmpty) return;

    try {
      await _placeService.createPlace(name: name);

      if (!mounted) return;

      await _loadPlaces();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Fehler beim Erstellen des Ortes: $error'),
        ),
      );
    }
  }

  Future<void> _loadPlaces() async {
    try {
      final places = await _placeService.getRootPlaces();

      if (!mounted) return;

      setState(() {
        _places = places;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Fehler beim Laden der Orte: $error'),
        ),
      );
    }
  }

  Future<void> _openPlace(Map<String, dynamic> place) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PlaceDetailsScreen(
          placeId: place['id'].toString(),
          placeName: place['name']?.toString() ?? 'Ort',
        ),
      ),
    );

    if (!mounted) return;

    await _loadPlaces();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F2),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Orte'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _loading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : _places.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Noch keine Orte vorhanden.',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 20),
                        FilledButton.icon(
                          onPressed: _addPlace,
                          icon: const Icon(Icons.add),
                          label: const Text('Neuen Ort hinzufügen'),
                        ),
                      ],
                    ),
                  )
                : ListView(
                    children: [
                      const Text(
                        'Meine Welt',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Orte, mit denen du deine Wörter verbindest.',
                        style: TextStyle(
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 32),
                      for (final place in _places)
                        Card(
                          child: ListTile(
                            leading: const Icon(
                              Icons.place_outlined,
                            ),
                            title: Text(
                              place['name']?.toString() ?? 'Unbekannter Ort',
                            ),
                            trailing: const Icon(
                              Icons.chevron_right,
                            ),
                            onTap: () => _openPlace(place),
                          ),
                        ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _addPlace,
                        icon: const Icon(Icons.add),
                        label: const Text('Neuen Ort hinzufügen'),
                      ),
                    ],
                  ),
      ),
    );
  }
}