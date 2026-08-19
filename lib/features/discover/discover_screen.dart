import 'package:flutter/material.dart';

import '../practice/practice_screen.dart';
import '../../services/discovery_service.dart';
import '../../services/place_service.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final DiscoveryService _discoveryService = DiscoveryService();
  final PlaceService _placeService = PlaceService();

  bool _loading = true;
  bool _analyzing = false;
  bool _saving = false;

  List<Map<String, dynamic>> _places = [];
  List<Map<String, dynamic>> _recentDiscoveries = [];
  String? _selectedPlaceId;
  String _selectedPlaceName = 'Ort wählen...';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final places = await _placeService.getRootPlaces();
      final discoveries = await _discoveryService.getRecentDiscoveries();

      if (!mounted) return;

      setState(() {
        _places = places;
        _recentDiscoveries = discoveries;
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

  Future<void> _selectPlace() async {
    if (_places.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lege zuerst einen Ort an.'),
        ),
      );
      return;
    }

    final selected = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      backgroundColor: const Color(0xFFF9F8F3),
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(24, 8, 24, 12),
                child: Text(
                  'Wo bist du?',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              for (final place in _places)
                ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: Text(place['name']?.toString() ?? 'Ort'),
                  onTap: () => Navigator.pop(context, place),
                ),
            ],
          ),
        );
      },
    );

    if (!mounted || selected == null) return;

    setState(() {
      _selectedPlaceId = selected['id']?.toString();
      _selectedPlaceName = selected['name']?.toString() ?? 'Ort';
    });
  }

  Future<void> _startDiscovery() async {
    setState(() {
      _analyzing = true;
    });

    await Future.delayed(const Duration(milliseconds: 900));

    if (!mounted) return;

    setState(() {
      _analyzing = false;
    });

    _showExampleDiscovery();
  }

  Future<void> _saveDiscoveries() async {
    setState(() {
      _saving = true;
    });

    try {
      final examples = [
        ('Tisch', 'Objekt', ['Schublade', 'Tischplatte', 'Tischbein']),
        ('Spüle', 'Objekt', ['Wasserhahn', 'Abfluss', 'Becken']),
        ('Fenster', 'Objekt', ['Glas', 'Rahmen']),
      ];

      for (final example in examples) {
        await _discoveryService.createDiscovery(
          name: example.$1,
          category: example.$2,
          children: example.$3,
          placeId: _selectedPlaceId,
        );
      }

      if (!mounted) return;

      Navigator.pop(context);
      await _loadData();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Deine Entdeckungen wurden gespeichert. ✓'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _saving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Fehler beim Speichern: $error'),
        ),
      );
    }
  }

  void _showExampleDiscovery() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF9F8F3),
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Deine Welt',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Wir haben diese Dinge entdeckt.',
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 20),
                _ObjectTile(
                  icon: Icons.table_restaurant_outlined,
                  title: 'Tisch',
                  subtitle: 'table',
                  children: const [
                    'Schublade',
                    'Tischplatte',
                    'Tischbein',
                  ],
                ),
                _ObjectTile(
                  icon: Icons.water_drop_outlined,
                  title: 'Spüle',
                  subtitle: 'sink',
                  children: const [
                    'Wasserhahn',
                    'Abfluss',
                    'Becken',
                  ],
                ),
                _ObjectTile(
                  icon: Icons.window_outlined,
                  title: 'Fenster',
                  subtitle: 'window',
                  children: const [
                    'Glas',
                    'Rahmen',
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _saving ? null : _saveDiscoveries,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFFF684F),
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(50),
                    ),
                    child: _saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Entdeckungen speichern',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSuggestedWords() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFF9F8F3),
      showDragHandle: true,
      builder: (context) {
        final place = _selectedPlaceName == 'Ort wählen...'
            ? 'diesem Ort'
            : _selectedPlaceName;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 30),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Lass mich zeigen',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Vorgeschlagene Wörter für $place.',
                  style: const TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 18),
                const Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _SuggestionChip(label: 'table'),
                    _SuggestionChip(label: 'chair'),
                    _SuggestionChip(label: 'window'),
                    _SuggestionChip(label: 'door'),
                    _SuggestionChip(label: 'floor'),
                    _SuggestionChip(label: 'wall'),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF9F8F3),
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF9F8F3),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(23, 18, 23, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 10),
                    _buildPlaceSelector(),
                    const SizedBox(height: 100),
                    _buildDiscoveryArea(),
                    const SizedBox(height: 80),
                    _buildRecentDiscoveries(),
                  ],
                ),
              ),
            ),
            _buildBottomNavigation(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ENTDECKE DEINE WELT AUF',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 1.1,
                  color: Color(0xFF646464),
                ),
              ),
              SizedBox(height: 3),
              Text(
                'English GB',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        Container(
          height: 31,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF5C843),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.black, width: 1.2),
          ),
          alignment: Alignment.center,
          child: const Text(
            '120 XP',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Container(
          width: 31,
          height: 31,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.black, width: 1.2),
          ),
          child: const Icon(Icons.settings_outlined, size: 17),
        ),
      ],
    );
  }

  Widget _buildPlaceSelector() {
    return GestureDetector(
      onTap: _selectPlace,
      child: Container(
        height: 49,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.black, width: 1.5),
          boxShadow: const [
            BoxShadow(
              color: Colors.black,
              offset: Offset(0, 2),
              blurRadius: 0,
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            const Icon(Icons.location_on_outlined, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'WO BIST DU?',
                    style: TextStyle(
                      fontSize: 7,
                      fontWeight: FontWeight.w600,
                      letterSpacing: .8,
                      color: Color(0xFF777777),
                    ),
                  ),
                  Text(
                    _selectedPlaceName,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: Color(0xFF666666),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiscoveryArea() {
    return Column(
      children: [
        const Center(
          child: Text(
            'Wähle einen Ort oder entdecke einfach!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              color: Color(0xFF777777),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: GestureDetector(
            onTap: _analyzing ? null : _startDiscovery,
            child: SizedBox(
              width: 196,
              height: 168,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 158,
                    height: 158,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFFFDDD4),
                        width: 4,
                      ),
                    ),
                  ),
                  Container(
                    width: 142,
                    height: 142,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFFFB7A7),
                        width: 3,
                      ),
                    ),
                  ),
                  Container(
                    width: 118,
                    height: 118,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFF76B52),
                      border: Border.all(color: Colors.black, width: 3),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black,
                          offset: Offset(0, 5),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: _analyzing
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 3,
                          )
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.camera_alt_outlined,
                                color: Colors.white,
                                size: 34,
                              ),
                              SizedBox(height: 7),
                              Text(
                                'ZEIG MIR!',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        GestureDetector(
          onTap: _showSuggestedWords,
          child: Container(
            width: 168,
            height: 53,
            decoration: BoxDecoration(
              color: const Color(0xFFC5F3EC),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: const Color(0xFF00B7A8),
                width: 1.5,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0xFF00B7A8),
                  offset: Offset(0, 3),
                  blurRadius: 0,
                ),
              ],
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('💬', style: TextStyle(fontSize: 15)),
                SizedBox(width: 8),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lass mich zeigen',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF159D93),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Vorgeschlagene Wörter',
                      style: TextStyle(
                        fontSize: 8,
                        color: Color(0xFF4A8E88),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecentDiscoveries() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'ZULETZT ENTDECKT',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: .3,
                ),
              ),
            ),
            Text(
              '${_recentDiscoveries.length} words',
              style: const TextStyle(
                fontSize: 8,
                color: Color(0xFF777777),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_recentDiscoveries.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.black12),
            ),
            child: const Text(
              'Noch nichts entdeckt.',
              style: TextStyle(color: Colors.black54),
            ),
          )
        else
          SizedBox(
            height: 78,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _recentDiscoveries.length,
              separatorBuilder: (_, __) => const SizedBox(width: 7),
              itemBuilder: (_, index) {
                final discovery = _recentDiscoveries[index];
                return _RecentDiscoveryCard(
                  name: discovery['name']?.toString() ?? 'Wort',
                  category: discovery['category']?.toString() ?? '',
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      height: 65,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.black, width: 1),
        ),
      ),
      child: Row(
        children: [
          const Expanded(
            child: _NavItem(
              icon: Icons.map_outlined,
              label: 'Meine Welt',
            ),
          ),
          Expanded(
            child: _NavItem(
              icon: Icons.camera_alt_outlined,
              label: 'Entdecken',
              selected: true,
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const _PracticeRoute(),
                ),
              ),
              child: const _NavItem(
                icon: Icons.track_changes_outlined,
                label: 'Üben',
              ),
            ),
          ),
          const Expanded(
            child: _NavItem(
              icon: Icons.menu_book_outlined,
              label: 'Grammatik',
            ),
          ),
        ],
      ),
    );
  }
}

class _PracticeRoute extends StatelessWidget {
  const _PracticeRoute();

  @override
  Widget build(BuildContext context) {
    return const PracticeScreen();
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;

  const _NavItem({
    required this.icon,
    required this.label,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: selected ? const Color(0xFFF76B52) : Colors.white,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(
              fontSize: 7,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentDiscoveryCard extends StatelessWidget {
  final String name;
  final String category;

  const _RecentDiscoveryCard({
    required this.name,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 74,
      height: 78,
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black, width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Colors.black,
            offset: Offset(0, 2),
            blurRadius: 0,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Icon(Icons.lightbulb_outline, size: 18),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            category,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 7,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}

class _SuggestionChip extends StatelessWidget {
  final String label;

  const _SuggestionChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
      backgroundColor: Colors.white,
      side: const BorderSide(color: Colors.black12),
    );
  }
}

class _ObjectTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final List<String> children;

  const _ObjectTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      color: Colors.white,
      child: ExpansionTile(
        leading: Icon(icon),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(subtitle),
        children: [
          for (final child in children)
            ListTile(
              dense: true,
              contentPadding: const EdgeInsets.only(
                left: 72,
                right: 16,
              ),
              title: Text(child),
              trailing: const Icon(Icons.add_circle_outline),
            ),
        ],
      ),
    );
  }
}
