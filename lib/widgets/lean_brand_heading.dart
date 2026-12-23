import 'package:flutter/material.dart';

import 'package:lean_bmi_calc/core/constants/app_colors.dart';

/// Consistent brand lockup displaying the minimalist Lean vector icon and title.
class LeanBrandHeading extends StatelessWidget {
  const LeanBrandHeading({
    super.key,
    this.subtitle,
    this.centered = false,
  });

  final String? subtitle;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
          centered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        if (subtitle != null) ...[
          Text(
            subtitle!,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
        ],
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: AppColors.surfacePure.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.glassBorder,
                  width: 1.2,
                ),
              ),
              child: const Icon(
                Icons.spa_rounded,
                size: 18,
                color: AppColors.charcoal,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'Lean',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.charcoal,
                letterSpacing: -0.6,
                height: 1.1,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
