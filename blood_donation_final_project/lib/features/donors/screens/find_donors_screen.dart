import 'package:drop1/features/chat/services/chat_provider.dart';

import '../services/firestore_donor_repository.dart';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/services/location_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/geo_utils.dart';
import '../../chat/screens/chat_screen.dart';
import '../../chat/services/chat_repository.dart';

import '../models/donor_model.dart';
import '../services/donor_repository.dart';
import '../widgets/donor_card.dart';
import '../widgets/donors_map.dart';

import 'package:firebase_auth/firebase_auth.dart';

enum _ViewMode { map, list }

class FindDonorsScreen extends StatefulWidget {
  final DonorRepository? repository;
  const FindDonorsScreen({super.key, this.repository});

  @override
  State<FindDonorsScreen> createState() => _FindDonorsScreenState();
}

class _FindDonorsScreenState extends State<FindDonorsScreen> {
  static const _bloodTypes = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
  static const _radiusOptions = [5, 10, 25, 50];

  late final DonorRepository _repo =
      widget.repository ?? FirestoreDonorRepository.instance;
  final ChatRepository _chatRepo = chatRepository;

  final _locationService = LocationService();
  final _mapController = MapController();
  final _searchCtrl = TextEditingController();

  bool _located = false;
  LatLng _user = LocationService.fallback;
  String? _selectedId;

  String? _bloodType;
  String? _city;
  int? _radiusKm;
  bool _onlyAvailable = true;
  _ViewMode _mode = _ViewMode.list;
  Map<String, double> _distances = {};
  late Future<List<DonorModel>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
    _initLocation();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _initLocation() async {
    final loc = await _locationService.getCurrentLocation();
    if (!mounted || loc == null) return;
    _located = true;
    _user = loc;
    try {
      _mapController.move(loc, 12);
    } catch (_) {}
    _refresh();
  }

  Future<List<DonorModel>> _load() async {
    final donors = await _repo.searchDonors(
      bloodType: _bloodType,
      city: _city,
      query: _searchCtrl.text,
      onlyAvailable: _onlyAvailable,
    );

    final withDistance =
        donors
            .map(
              (d) => (
                donor: d,
                km: !_located || !d.sharesLocation
                    ? double.infinity
                    : distanceKm(
                        _user.latitude,
                        _user.longitude,
                        d.latitude,
                        d.longitude,
                      ),
              ),
            )
            .where((e) => _radiusKm == null || e.km <= _radiusKm!)
            .toList()
          ..sort((a, b) => a.km.compareTo(b.km));

    _distances = {for (final e in withDistance) e.donor.id: e.km};
    return withDistance.map((e) => e.donor).toList();
  }

  void _refresh() {
    setState(() {
      _future = _load();
    });
  }

  Future<void> _recenter() async {
    final loc = await _locationService.getCurrentLocation();
    if (!mounted) return;
    if (loc == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not get your location. Check GPS and permission.',
          ),
        ),
      );
      return;
    }
    _located = true;
    _user = loc;
    _mapController.move(loc, 13);
    _refresh();
  }

  Future<void> _openChat(DonorModel d) async {
    setState(() => _selectedId = d.id);

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (d.userId == uid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This is your own donor profile')),
      );
      return;
    }

    try {
      final all = await _repo.getDonors();
      final me = all.where((x) => x.userId == uid).firstOrNull;

      final id = await _chatRepo.openConversationWith(
        donorId: d.userId,
        name: d.name,
        bloodType: d.bloodType,
        phone: d.phone,
        isOnline: d.isAvailable,
        myName: me?.name ?? FirebaseAuth.instance.currentUser?.displayName,
        myBloodType: me?.bloodType,
        myPhone: me?.phone,
      );
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ChatScreen(conversationId: id)),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open conversation.')),
        );
      }
    }
  }

  String _distanceLabel(DonorModel d) {
    final km = _distances[d.id];
    if (km == null || !km.isFinite) return '';
    return km < 1 ? '${(km * 1000).round()} m' : '${km.toStringAsFixed(1)} km';
  }

  Future<void> _pickBloodType() async {
    final result = await showModalBottomSheet<String?>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      builder: (_) => _OptionsSheet<String>(
        title: 'Blood Type',
        options: _bloodTypes,
        selected: _bloodType,
        labelOf: (v) => v,
      ),
    );
    if (result == '__clear__') {
      _bloodType = null;
      _refresh();
    } else if (result != null) {
      _bloodType = result;
      _refresh();
    }
  }

  Future<void> _pickCity() async {
    final all = await _repo.getDonors();
    final cities =
        all.map((d) => d.city).where((c) => c.isNotEmpty).toSet().toList()
          ..sort();
    if (!mounted) return;

    final result = await showModalBottomSheet<String?>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      builder: (_) => _OptionsSheet<String>(
        title: 'Area',
        options: cities,
        selected: _city,
        labelOf: (v) => v,
      ),
    );
    if (result == '__clear__') {
      _city = null;
      _refresh();
    } else if (result != null) {
      _city = result;
      _refresh();
    }
  }

  Future<void> _pickRadius() async {
    if (!_located) {
      await _initLocation();
      if (!mounted) return;
      if (!_located) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Enable location for distance filters.'),
          ),
        );
        return;
      }
    }
    final result = await showModalBottomSheet<int?>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      builder: (_) => _OptionsSheet<int>(
        title: 'Distance',
        options: _radiusOptions,
        selected: _radiusKm,
        labelOf: (v) => 'Within $v km',
      ),
    );
    if (result == -1) {
      _radiusKm = null;
      _refresh();
    } else if (result != null) {
      _radiusKm = result;
      _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Find Donors', style: textTheme.headlineLarge),
                        FutureBuilder<List<DonorModel>>(
                          future: _future,
                          builder: (context, snap) => Text(
                            '${snap.data?.length ?? 0} active',
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _ModeToggle(
                    mode: _mode,
                    onChanged: (m) => setState(() => _mode = m),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: TextField(
                controller: _searchCtrl,
                textInputAction: TextInputAction.search,
                onChanged: (_) => _refresh(),
                decoration: InputDecoration(
                  hintText: 'Search by name or area',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchCtrl.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _searchCtrl.clear();
                            _refresh();
                          },
                        ),
                ),
              ),
            ),
            SizedBox(
              height: 64,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                children: [
                  _FilterPill(
                    icon: Icons.water_drop_outlined,
                    label: _bloodType == null
                        ? 'Blood Type'
                        : 'Blood Type: $_bloodType',
                    active: _bloodType != null,
                    onTap: _pickBloodType,
                  ),
                  const SizedBox(width: 8),
                  _FilterPill(
                    label: _city == null ? 'Area' : 'Area: $_city',
                    active: _city != null,
                    onTap: _pickCity,
                  ),
                  const SizedBox(width: 8),
                  _FilterPill(
                    label: _radiusKm == null
                        ? 'Distance'
                        : 'Within $_radiusKm km',
                    active: _radiusKm != null,
                    onTap: _pickRadius,
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Available only'),
                    selected: _onlyAvailable,
                    onSelected: (v) {
                      _onlyAvailable = v;
                      _refresh();
                    },
                  ),
                ],
              ),
            ),
            if (_mode == _ViewMode.map)
              Container(
                height: (MediaQuery.sizeOf(context).height * .30).clamp(
                  110.0,
                  260.0,
                ),
                margin: const EdgeInsets.symmetric(horizontal: 20),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.outlineVariant),
                ),
                child: Stack(
                  children: [
                    FutureBuilder<List<DonorModel>>(
                      future: _future,
                      builder: (context, snap) => DonorsMap(
                        controller: _mapController,
                        located: _located,
                        userLocation: _user,
                        donors: snap.data ?? [],
                        radiusKm: _radiusKm?.toDouble(),
                        selectedId: _selectedId,
                        onDonorTap: (d) {
                          setState(() => _selectedId = d.id);
                          _mapController.move(
                            LatLng(d.latitude, d.longitude),
                            14,
                          );
                        },
                      ),
                    ),
                    Positioned(
                      right: 12,
                      bottom: 12,
                      child: Material(
                        color: AppColors.surface,
                        elevation: 2,
                        shape: const CircleBorder(),
                        child: IconButton(
                          icon: const Icon(
                            Icons.my_location,
                            color: AppColors.primary,
                          ),
                          onPressed: _recenter,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Nearby Donors', style: textTheme.titleLarge),
                  FutureBuilder<List<DonorModel>>(
                    future: _future,
                    builder: (context, snap) => Text(
                      '${snap.data?.length ?? 0} results',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder<List<DonorModel>>(
                future: _future,
                builder: (context, snap) {
                  if (snap.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snap.hasError) {
                    return Center(
                      child: Text('Something went wrong\n${snap.error}'),
                    );
                  }
                  final donors = snap.data ?? [];
                  if (donors.isEmpty) {
                    return const Center(child: Text('No nearby donors found'));
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    itemCount: donors.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, i) {
                      final d = donors[i];
                      return DonorCard(
                        donor: d,
                        distanceLabel: _distanceLabel(d),
                        onTap: () => _openChat(d),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeToggle extends StatelessWidget {
  final _ViewMode mode;
  final ValueChanged<_ViewMode> onChanged;
  const _ModeToggle({required this.mode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    Widget item(_ViewMode m, IconData icon, String label) {
      final selected = mode == m;
      return GestureDetector(
        onTap: () => onChanged(m),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected
                    ? AppColors.onPrimary
                    : AppColors.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: selected
                      ? AppColors.onPrimary
                      : AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          item(_ViewMode.map, Icons.map_outlined, 'Map'),
          item(_ViewMode.list, Icons.list, 'List'),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final IconData? icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _FilterPill({
    this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.primary : AppColors.darkText;
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: active ? AppColors.primaryContainer : AppColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: active ? AppColors.primary : AppColors.outlineVariant,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.keyboard_arrow_down, size: 18, color: color),
          ],
        ),
      ),
    );
  }
}

class _OptionsSheet<T> extends StatelessWidget {
  final String title;
  final List<T> options;
  final T? selected;
  final String Function(T) labelOf;

  const _OptionsSheet({
    required this.title,
    required this.options,
    required this.selected,
    required this.labelOf,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final Object clearValue = T == int ? -1 : '__clear__';

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.6,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 8, 8),
              child: Row(
                children: [
                  Expanded(child: Text(title, style: textTheme.titleLarge)),
                  if (selected != null)
                    TextButton(
                      onPressed: () => Navigator.pop(context, clearValue),
                      child: const Text('Clear'),
                    ),
                ],
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final o in options)
                    ListTile(
                      title: Text(labelOf(o)),
                      trailing: o == selected
                          ? const Icon(Icons.check, color: AppColors.primary)
                          : null,
                      onTap: () => Navigator.pop(context, o),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
