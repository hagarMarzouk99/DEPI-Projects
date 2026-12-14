import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class BloodTypeBadge extends StatelessWidget {
  final String bloodType;
  final double size;

  const BloodTypeBadge({super.key, required this.bloodType, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
      child: Text(
        bloodType,
        style: TextStyle(
          color: AppColors.onPrimary,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.34,
        ),
      ),
    );
  }
}
