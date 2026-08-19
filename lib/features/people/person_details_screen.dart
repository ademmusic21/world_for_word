import 'package:flutter/material.dart';

import '../../services/people_service.dart';
import '../discover/inspect_screen.dart';

class PersonDetailsScreen extends StatefulWidget {
  final String personId;
  final String personName;
  final String? relationship;

  const PersonDetailsScreen({
    super.key,
    required this.personId,
    required this.personName,
    this.relationship,
  });

  @override
  State<PersonDetailsScreen> createState() => _PersonDetailsScreenState();
}

class _PersonDetailsScreenState extends State<PersonDetailsScreen> {
  final PeopleService _peopleService = PeopleService();

  bool _loading = true;
  List<Map<String, dynamic>> _discoveries = [];

  @override
  void initState() {
    super.initState();
    _loadDiscoveries();
  }

  Future<void> _loadDiscoveries() async {
    try {
      final discoveries = await _peopleService.getDiscoveriesForPerson(
        widget.personId,
      );

      if (!mounted) return;

      setState(() {
        _discoveries = discoveries;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _loading = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Fehler beim Laden: $error')));
    }
  }

  Future<void> _addDiscovery() async {
    try {
      final discoveries = await _peopleService.getDiscoveriesWithoutPerson();

      if (!mounted) return;

      if (discoveries.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Es gibt noch keine unzugeordneten Entdeckungen.'),
          ),
        );
        return;
      }

      final selected = await showModalBottomSheet<Map<String, dynamic>>(
        context: context,
        showDragHandle: true,
        builder: (context) {
          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(24, 8, 24, 16),
                  child: Text(
                    'Entdeckung hinzufügen',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ),
                for (final discovery in discoveries)
                  ListTile(
                    leading: const Icon(Icons.lightbulb_outline),
                    title: Text(discovery['name']?.toString() ?? 'Unbekannt'),
                    subtitle: Text(discovery['category']?.toString() ?? ''),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).pop(discovery);
                    },
                  ),
              ],
            ),
          );
        },
      );

      if (selected == null) return;

      await _peopleService.assignDiscoveryToPerson(
        discoveryId: selected['id'].toString(),
        personId: widget.personId,
      );

      await _loadDiscoveries();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Entdeckung konnte nicht hinzugefügt werden: $error'),
        ),
      );
    }
  }

  void _openDiscovery(Map<String, dynamic> discovery) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => InspectScreen(
          discoveryId: discovery['id'].toString(),
          objectName: discovery['name']?.toString() ?? 'Unbekannt',
          translation: '',
          category: discovery['category']?.toString() ?? 'Unbekannt',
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
        title: Text(widget.personName),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Expanded(child: _buildBody()),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _addDiscovery,
                icon: const Icon(Icons.add),
                label: const Text('Entdeckung hinzufügen'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_discoveries.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.person_outline, size: 56, color: Colors.black38),
            SizedBox(height: 16),
            Text(
              'Noch keine Entdeckungen',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 8),
            Text(
              'Ordne dieser Person Dinge aus deiner Welt zu.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
          ],
        ),
      );
    }

    return ListView(
      children: [
        Center(
          child: Column(
            children: [
              const CircleAvatar(
                radius: 36,
                child: Icon(Icons.person_outline, size: 36),
              ),

              const SizedBox(height: 12),

              Text(
                widget.personName,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),

              if (widget.relationship != null &&
                  widget.relationship!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  widget.relationship!,
                  style: const TextStyle(fontSize: 16, color: Colors.black54),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 32),
        Text(
          'Entdeckungen',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          'Dinge, die du mit dieser Person verbindest.',
          style: TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 24),
        for (final discovery in _discoveries)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const Icon(Icons.lightbulb_outline),
              title: Text(discovery['name']?.toString() ?? 'Unbekannt'),
              subtitle: Text(discovery['category']?.toString() ?? ''),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _openDiscovery(discovery),
            ),
          ),
      ],
    );
  }
}
