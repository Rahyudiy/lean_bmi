import 'package:flutter/material.dart';

import 'package:lean_bmi_calc/core/constants/app_colors.dart';

/// Soft sky-blue ambient top header wash fading into [AppColors.bgPrimary].
class AmbientBackground extends StatelessWidget {
  const AmbientBackground({
    super.key,
    required this.child,
    this.headerHeightFraction = 0.35,
  });

  final Widget child;
  final double headerHeightFraction;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;

    return Stack(
      children: [
        const Positioned.fill(
          child: ColoredBox(color: AppColors.bgPrimary),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: screenHeight * headerHeightFraction,
          child: const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.skyGlowTop,
                  AppColors.skyGlowMid,
                  AppColors.bgPrimary,
                ],
                stops: [0.0, 0.48, 1.0],
              ),
            ),
          ),
        ),
        Positioned(
          top: -60,
          right: -40,
          width: 240,
          height: 240,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.periwinkleEnd.withValues(alpha: 0.28),
                    AppColors.periwinkleEnd.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
