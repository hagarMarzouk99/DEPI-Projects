import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/theme/app_colors.dart';
import '../models/donor_model.dart';

class DonorsMap extends StatelessWidget {
  final LatLng userLocation;
  final bool located;
  final List<DonorModel> donors;
  final double? radiusKm;
  final String? selectedId;
  final ValueChanged<DonorModel> onDonorTap;
  final MapController controller;

  const DonorsMap({
    super.key,
    required this.userLocation,
    required this.located,
    required this.donors,
    required this.onDonorTap,
    required this.controller,
    this.radiusKm,
    this.selectedId,
  });

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      mapController: controller,
      options: MapOptions(
        initialCenter: userLocation,
        initialZoom: 12,
        minZoom: 4,
        maxZoom: 18,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.drop1',
        ),

        if (radiusKm != null)
          CircleLayer(
            circles: [
              CircleMarker(
                point: userLocation,
                radius: radiusKm! * 1000,
                useRadiusInMeter: true,
                color: AppColors.primary.withValues(alpha: 0.08),
                borderColor: AppColors.primary.withValues(alpha: 0.5),
                borderStrokeWidth: 1.5,
              ),
            ],
          ),

        MarkerLayer(
          markers: [
            for (final d in donors)
              if (d.sharesLocation)
                Marker(
                  point: LatLng(d.latitude, d.longitude),
                  width: 80,
                  height: 34,
                  child: GestureDetector(
                    onTap: () => onDonorTap(d),
                    child: _DonorPin(donor: d, selected: d.id == selectedId),
                  ),
                ),
          ],
        ),

        MarkerLayer(
          markers: [
            if (located)
              Marker(
                point: userLocation,
                width: 70,
                height: 56,
                child: const _YouMarker(),
              ),
          ],
        ),
        const Align(
          alignment: Alignment.bottomLeft,
          child: ColoredBox(
            color: Colors.white,
            child: Text(
              "© OpenStreetMap contributors",
              style: TextStyle(fontSize: 10),
            ),
          ),
        ),
      ],
    );
  }
}

class _DonorPin extends StatelessWidget {
  final DonorModel donor;
  final bool selected;
  const _DonorPin({required this.donor, required this.selected});

  @override
  Widget build(BuildContext context) {
    final available = donor.isAvailable;
    final dotColor = available ? AppColors.success : AppColors.secondaryGray;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: selected ? AppColors.primary : AppColors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.primary, width: 1.5),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: selected ? AppColors.onPrimary : dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            donor.bloodType,
            style: TextStyle(
              color: selected ? AppColors.onPrimary : AppColors.primary,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _YouMarker extends StatelessWidget {
  const _YouMarker();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: AppColors.darkText,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.surface, width: 2),
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: const Text(
            'You',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
