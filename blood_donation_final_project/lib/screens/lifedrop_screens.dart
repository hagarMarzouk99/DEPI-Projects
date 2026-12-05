import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../data/app_store.dart';
import '../theme/lifedrop_theme.dart';
import '../widgets/app_actions.dart';
import '../widgets/lifedrop_widgets.dart';
import 'requests_screen.dart';

export 'account_screens.dart';
export 'requests_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onFindDonors, required this.onRequests,
    required this.onNotifications, required this.onProfile});
  final VoidCallback onFindDonors, onRequests, onNotifications, onProfile;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        HomeTopBar(onNotifications: onNotifications, onProfile: onProfile),
        const SizedBox(height: 18),
        const Text('Every Drop Can Save a Life.', style: TextStyle(color: red, fontSize: 11, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text('Hello, ${store.name.split(' ').first}', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text('${sampleDonors.length} sample donors · ${sampleDonors.where((donor) => donor.available).length} marked available. Requests and messages are saved on this device only.', style: const TextStyle(color: muted, fontSize: 12)),
        const SizedBox(height: 18),
        HomeActionCard(icon: Icons.emergency_rounded, title: 'Emergency Blood Request', subtitle: 'Create a local request draft', primary: true,
          onTap: () { onRequests(); openRequestEditor(context); }),
        const SizedBox(height: 9),
        HomeActionCard(icon: Icons.person_search_rounded, title: 'Find Blood Donors', subtitle: 'Browse sample donors & filter types', onTap: onFindDonors),
        const SizedBox(height: 20),
        SectionHeading(title: 'Recent Requests', action: 'View all', onTap: onRequests),
        const SizedBox(height: 8),
        for (final request in store.requests.take(3)) Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: RequestSummaryCard(hospital: request.hospital, bloodType: request.bloodType,
            details: '${request.units} ${request.units == 1 ? 'unit' : 'units'} · Local record',
            distance: request.status == RequestStatus.active ? 'Saved on this device · not sent' : request.status.name,
            status: request.status == RequestStatus.completed ? 'Fulfilled' : request.status == RequestStatus.cancelled ? 'Cancelled' : request.urgent ? 'Urgent' : 'Draft',
            action: 'Details', onTap: () => showRequestDetails(context, request.id))),
        const SizedBox(height: 14),
        SectionHeading(title: 'Donation Opportunities', action: 'Open map', onTap: () => openMap(context)),
        const Text('Sample listings. Check opening hours with the venue.', style: TextStyle(fontSize: 10)),
        const SizedBox(height: 8),
        OpportunityCard(icon: Icons.add_box_outlined, title: 'Midtown Blood Drive', detail: 'Sample venue · Midtown West', note: 'Open approximate area in Maps', onTap: () => openMap(context)),
        const SizedBox(height: 8),
        OpportunityCard(icon: Icons.volunteer_activism_outlined, title: 'City Red Cross Center', detail: 'Sample venue · Chelsea', note: 'Open approximate area in Maps', onTap: () => openMap(context, latitude: 40.746, longitude: -74.001)),
      ]),
    );
  }
}

class FindDonorsScreen extends StatefulWidget {
  const FindDonorsScreen({super.key});
  @override
  State<FindDonorsScreen> createState() => _FindDonorsScreenState();
}

class _FindDonorsScreenState extends State<FindDonorsScreen> {
  bool _mapView = true;
  String _bloodType = 'All', _area = 'All', _distance = 'Within 5 km';
  static const _distances = {'Within 1 km': 1.0, 'Within 5 km': 5.0, 'Within 10 km': 10.0, 'Any distance': double.infinity};

  @override
  Widget build(BuildContext context) {
    final donors = filterDonors(bloodType: _bloodType, area: _area, maxDistanceKm: _distances[_distance]!);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        PageTitleBar(title: 'Find Donors', subtitle: '${donors.length} matching sample donors', trailing: SegmentedButton<bool>(
          segments: const [ButtonSegment(value: true, label: Text('Map')), ButtonSegment(value: false, label: Text('List'))],
          selected: {_mapView}, onSelectionChanged: (value) => setState(() => _mapView = value.first),
          style: const ButtonStyle(visualDensity: VisualDensity.compact, textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 10))))),
        const SizedBox(height: 8),
        Wrap(spacing: 5, runSpacing: 3, children: [
          _FilterChip(label: 'Blood Type: $_bloodType', onTap: () => _choose('Blood Type', ['All', ...bloodTypes], (value) => _bloodType = value)),
          _FilterChip(label: 'Area: $_area', onTap: () => _choose('Area', ['All', ...donorAreas], (value) => _area = value)),
          _FilterChip(label: _distance, onTap: () => _choose('Distance', _distances.keys.toList(), (value) => _distance = value)),
          TextButton(onPressed: () => setState(() { _bloodType = 'All'; _area = 'All'; _distance = 'Within 5 km'; }), child: const Text('Reset filters')),
        ]),
        const Text('Blood type filter matches the selected type exactly. Sample data, not live medical matching.', style: TextStyle(fontSize: 10)),
        if (_mapView) ...[
          const SizedBox(height: 8),
          DonorMapPreview(donors: donors),
          TextButton.icon(onPressed: () => openMap(context), icon: const Icon(Icons.open_in_new, size: 16), label: const Text('Open sample area externally')),
        ],
        const SizedBox(height: 10),
        SectionHeading(title: 'Nearby Donors', action: '${donors.length} results'),
        const SizedBox(height: 6),
        if (donors.isEmpty) const EmptyMessageCard(icon: Icons.search_off, text: 'No donors match these filters. Try another blood type, area or distance.'),
        for (final donor in donors) Padding(padding: const EdgeInsets.only(bottom: 6), child: DonorCard(donor: donor)),
      ]),
    );
  }

  Future<void> _choose(String title, List<String> options, ValueChanged<String> onSelect) async {
    final selected = await showModalBottomSheet<String>(context: context, showDragHandle: true,
      builder: (context) => SafeArea(child: ListView(shrinkWrap: true, padding: const EdgeInsets.all(16), children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        ...options.map((option) => ListTile(title: Text(option), onTap: () => Navigator.pop(context, option))),
      ])));
    if (!mounted || selected == null) return;
    setState(() => onSelect(selected));
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => ActionChip(onPressed: onTap,
    label: Text(label, style: const TextStyle(fontSize: 10)), backgroundColor: Colors.white,
    side: const BorderSide(color: Color(0xFFE7E2E2)), shape: const StadiumBorder());
}

class DonorMapPreview extends StatefulWidget {
  const DonorMapPreview({super.key, this.donors = sampleDonors, this.tileProvider});
  final List<Donor> donors;
  final TileProvider? tileProvider;
  @override
  State<DonorMapPreview> createState() => _DonorMapPreviewState();
}

class _DonorMapPreviewState extends State<DonorMapPreview> {
  bool _tileError = false;
  int _retry = 0;

  void _onTileError() {
    if (_tileError) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_tileError) setState(() => _tileError = true);
    });
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('Sample donor locations · tap a marker. Map needs internet; no GPS is used.', style: TextStyle(fontSize: 10)),
    const SizedBox(height: 4),
    ClipRRect(borderRadius: BorderRadius.circular(14), child: SizedBox(height: 240, width: double.infinity,
      child: FlutterMap(
        key: ValueKey(_retry),
        options: const MapOptions(initialCenter: LatLng(40.7555, -73.9955), initialZoom: 13,
          minZoom: 3, maxZoom: 18,
          interactionOptions: InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate)),
        children: [
          TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.blood_donation_final_project',
            tileProvider: widget.tileProvider,
            tileDisplay: const TileDisplay.instantaneous(),
            errorTileCallback: (_, _, _) => _onTileError()),
          MarkerLayer(markers: [for (final donor in widget.donors) Marker(
            point: LatLng(donor.latitude, donor.longitude),
            width: MediaQuery.textScalerOf(context).scale(56),
            height: MediaQuery.textScalerOf(context).scale(40),
            child: Tooltip(message: donor.name, child: FilledButton(
            key: ValueKey('map-${donor.id}'),
            style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 4)),
            onPressed: () => showDonorDetails(context, donor), child: Text(donor.bloodType)))),
          ]),
        ]))),
    TextButton(onPressed: () => openMapAttribution(context),
      child: const Text('© OpenStreetMap contributors', style: TextStyle(fontSize: 10))),
    if (_tileError) ...[
      const Text('Map tiles could not load. Check your connection and retry. Sample donor details are still available.', style: TextStyle(fontSize: 11)),
      TextButton.icon(onPressed: () => setState(() { _tileError = false; _retry++; }),
        icon: const Icon(Icons.refresh), label: const Text('Retry map')),
    ],
  ]);
}

class DonorCard extends StatelessWidget {
  const DonorCard({super.key, required this.donor});
  final Donor donor;
  @override
  Widget build(BuildContext context) => Material(color: Colors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: Color(0xFFEAE6E6))),
    clipBehavior: Clip.antiAlias,
    child: ListTile(key: ValueKey('donor-${donor.id}'), onTap: () => showDonorDetails(context, donor),
      leading: const CircleAvatar(child: Icon(Icons.person_outline)),
      title: Text(donor.name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
      subtitle: Text('${donor.distanceKm} km · ${donor.area}\n${donor.available ? 'Available Now' : 'Currently unavailable'}', style: const TextStyle(fontSize: 10)),
      trailing: BloodTypeCircle(type: donor.bloodType, size: 32)),
  );
}
