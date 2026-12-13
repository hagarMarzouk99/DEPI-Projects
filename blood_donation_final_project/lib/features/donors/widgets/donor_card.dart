import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../models/donor_model.dart';
import 'blood_type_badge.dart';

class DonorCard extends StatelessWidget {
  final DonorModel donor;
  final String? distanceLabel;
  final VoidCallback? onTap;

  const DonorCard({
    super.key,
    required this.donor,
    this.distanceLabel,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(donor.name, style: textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      [if (distanceLabel != null) distanceLabel!, donor.city]
                          .join(' · '),
                      style: textTheme.bodyMedium
                          ?.copyWith(color: AppColors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 8),
                    _AvailabilityChip(available: donor.isAvailable),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              BloodTypeBadge(bloodType: donor.bloodType, size: 52),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right, color: AppColors.secondaryGray),
            ],
          ),
        ),
      ),
    );
  }
}

class _AvailabilityChip extends StatelessWidget {
  final bool available;
  const _AvailabilityChip({required this.available});

  @override
  Widget build(BuildContext context) {
    final bg =
        available ? AppColors.successContainer : AppColors.surfaceContainer;
    final fg =
        available ? AppColors.onSuccessContainer : AppColors.secondaryGray;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(available ? Icons.circle : Icons.schedule, size: 10, color: fg),
          const SizedBox(width: 6),
          Text(
            available ? 'Available Now' : 'Unavailable',
            style: TextStyle(
                color: fg, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
