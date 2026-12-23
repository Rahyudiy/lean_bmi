import 'package:flutter/material.dart';

import 'package:lean_bmi_calc/core/constants/app_colors.dart';
import 'package:lean_bmi_calc/screens/history_list_screen.dart';
import 'package:lean_bmi_calc/widgets/ambient_background.dart';
import 'package:lean_bmi_calc/widgets/glass_container.dart';
import 'package:lean_bmi_calc/widgets/lean_brand_heading.dart';

/// Airy Blue & Glassmorphism splash screen for the Lean BMI application.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  void _openHistory(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => const HistoryListScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: AmbientBackground(
        headerHeightFraction: 0.45,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                const Center(
                  child: LeanBrandHeading(centered: true),
                ),
                const Spacer(flex: 2),
                const Center(child: _StackedHealthVisual()),
                const Spacer(flex: 2),
                const Text(
                  'Pantau indeks massa tubuh lebih mudah.',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: AppColors.charcoal,
                    letterSpacing: -0.7,
                    height: 1.22,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Catat berat dan tinggi badanmu, pahami kategori BMI, '
                  'dan lihat progres kesehatan harian secara ringkas.',
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.55,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 54,
                  child: FilledButton(
                    onPressed: () => _openHistory(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.charcoal,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: const StadiumBorder(),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Mulai Sekarang',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward_rounded, size: 18),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StackedHealthVisual extends StatelessWidget {
  const _StackedHealthVisual();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 296,
      height: 230,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 14,
            child: Transform.rotate(
              angle: -0.05,
              child: Container(
                width: 252,
                height: 138,
                decoration: BoxDecoration(
                  color: AppColors.surfacePure.withValues(alpha: 0.68),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: AppColors.glassBorder, width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.cardShadow,
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 26,
            child: GlassContainer(
              width: 264,
              padding: const EdgeInsets.all(20),
              borderRadius: BorderRadius.circular(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.periwinkleStart,
                              AppColors.periwinkleEnd,
                            ],
                          ),
                        ),
                        child: const Icon(
                          Icons.monitor_weight_outlined,
                          color: Colors.white,
                          size: 21,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SKOR IDEAL',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.0,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              '21.4 BMI',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: AppColors.charcoal,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.normalFill,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'Normal',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.normalText,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Flexible(
                        child: Text(
                          '58 kg • 165 cm',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const Positioned(
            bottom: 10,
            left: 10,
            child: _FloatingPillIcon(
              icon: Icons.favorite_outline_rounded,
              label: 'Sehat',
              iconColor: AppColors.periwinkleStart,
            ),
          ),
          const Positioned(
            bottom: 0,
            right: 12,
            child: _FloatingPillIcon(
              icon: Icons.insights_rounded,
              label: 'Riwayat',
              iconColor: AppColors.charcoal,
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingPillIcon extends StatelessWidget {
  const _FloatingPillIcon({
    required this.icon,
    required this.label,
    required this.iconColor,
  });

  final IconData icon;
  final String label;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfacePure,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.glassBorder, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: iconColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.charcoal,
            ),
          ),
        ],
      ),
    );
  }
}
