import 'package:flutter/material.dart';

import '../../services/place_service.dart';
import '../discover/inspect_screen.dart';

class PlaceDetailsScreen extends StatefulWidget {
  final String placeId;
  final String placeName;

  PlaceDetailsScreen({
    super.key,
    required this.placeId,
    required this.placeName,
  });

  @override
  State<PlaceDetailsScreen> createState() => _PlaceDetailsScreenState();
}

class _PlaceDetailsScreenState extends State<PlaceDetailsScreen> {
  final PlaceService _placeService = PlaceService();

  bool _loading = true;

  List<Map<String, dynamic>> _childPlaces = [];
  List<Map<String, dynamic>> _discoveries = [];

  @override
  void initState() {
    super.initState();
    _loadContent();
  }

  Future<void> _loadContent() async {
    try {
      final childPlaces = await _placeService.getChildPlaces(
        widget.placeId,
      );

      final discoveries = await _placeService.getDiscoveriesForPlace(
        widget.placeId,
      );

      if (!mounted) return;

      setState(() {
        _childPlaces = childPlaces;
        _discoveries = discoveries;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Fehler beim Laden: $error'),
        ),
      );
    }
  }

  Future<void> _addChildPlace() async {
    final controller = TextEditingController();

    final name = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Unterort hinzufügen'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'z. B. Küche',
              labelText: 'Name',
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
      await _placeService.createPlace(
        name: name,
        parentId: widget.placeId,
      );

      if (!mounted) return;

      await _loadContent();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Fehler beim Erstellen: $error'),
        ),
      );
    }
  }

  Future<void> _addDiscovery() async {
    try {
      final discoveries =
          await _placeService.getDiscoveriesWithoutPlace();

      if (!mounted) return;

      if (discoveries.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Es gibt noch keine unzugeordneten Entdeckungen.',
            ),
          ),
        );
        return;
      }

      final selected =
          await showModalBottomSheet<Map<String, dynamic>>(
        context: context,
        showDragHandle: true,
        builder: (sheetContext) {
          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(24, 8, 24, 16),
                  child: Text(
                    'Entdeckung hinzufügen',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                for (final discovery in discoveries)
                  ListTile(
                    leading: const Icon(
                      Icons.lightbulb_outline,
                    ),
                    title: Text(
                      discovery['name']?.toString() ?? 'Unbekannt',
                    ),
                    subtitle: Text(
                      discovery['category']?.toString() ?? '',
                    ),
                    trailing: const Icon(
                      Icons.chevron_right,
                    ),
                    onTap: () {
                      Navigator.of(sheetContext).pop(discovery);
                    },
                  ),
              ],
            ),
          );
        },
      );

      if (selected == null || !mounted) return;

      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => InspectScreen(
            discoveryId: selected['id'].toString(),
            objectName:
                selected['name']?.toString() ?? 'Unbekannt',
            translation: '',
            category:
                selected['category']?.toString() ?? 'Unbekannt',
            placeId: widget.placeId,
            placeName: widget.placeName,
          ),
        ),
      );

      if (!mounted) return;

      await _loadContent();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Entdeckung konnte nicht hinzugefügt werden: $error',
          ),
        ),
      );
    }
  }

  Future<void> _openChildPlace(
    Map<String, dynamic> place,
  ) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PlaceDetailsScreen(
          placeId: place['id'].toString(),
          placeName:
              place['name']?.toString() ?? 'Ort',
        ),
      ),
    );

    if (!mounted) return;

    await _loadContent();
  }

  void _openDiscovery(Map<String, dynamic> discovery) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => InspectScreen(
          discoveryId: discovery['id'].toString(),
          objectName:
              discovery['name']?.toString() ?? 'Unbekannt',
          translation: '',
          category:
              discovery['category']?.toString() ?? 'Unbekannt',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F2),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(widget.placeName),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Expanded(
              child: _buildBody(),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _addChildPlace,
                    icon: const Icon(Icons.create_new_folder_outlined),
                    label: const Text('Unterort'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _addDiscovery,
                    icon: const Icon(Icons.add),
                    label: const Text('Entdeckung'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return ListView(
      children: [
        if (_childPlaces.isNotEmpty) ...[
          Text(
            'Bereiche',
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Weitere Orte innerhalb dieses Kontexts.',
            style: TextStyle(
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 16),
          for (final place in _childPlaces)
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.folder_outlined,
                ),
                title: Text(
                  place['name']?.toString() ??
                      'Unbekannter Ort',
                ),
                trailing: const Icon(
                  Icons.chevron_right,
                ),
                onTap: () => _openChildPlace(place),
              ),
            ),
          const SizedBox(height: 32),
        ],

        Text(
          'Entdeckungen',
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Dinge, die du mit diesem Ort verbindest.',
          style: TextStyle(
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 24),

        if (_discoveries.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 40),
            child: Center(
              child: Text(
                'Noch keine Entdeckungen.',
                style: TextStyle(
                  color: Colors.black54,
                ),
              ),
            ),
          ),

        for (final discovery in _discoveries)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const Icon(
                Icons.lightbulb_outline,
              ),
              title: Text(
                discovery['name']?.toString() ??
                    'Unbekannt',
              ),
              subtitle: Text(
                discovery['category']?.toString() ?? '',
              ),
              trailing: const Icon(
                Icons.chevron_right,
              ),
              onTap: () => _openDiscovery(discovery),
            ),
          ),
      ],
    );
  }
}