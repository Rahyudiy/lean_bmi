import 'package:flutter/material.dart';

import 'package:lean_bmi_calc/core/constants/app_colors.dart';
import 'package:lean_bmi_calc/core/utils/bmi_calculator.dart';
import 'package:lean_bmi_calc/models/bmi_record.dart';
import 'package:lean_bmi_calc/widgets/bmi_category_badge.dart';
import 'package:lean_bmi_calc/widgets/glass_container.dart';

/// Glassmorphic card summarizing a single BMI measurement with quick actions.
class BmiHistoryCard extends StatelessWidget {
  const BmiHistoryCard({
    super.key,
    required this.record,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final BmiRecord record;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final weightText = BmiCalculator.formatMeasurement(record.weightKg);
    final heightText = BmiCalculator.formatMeasurement(record.heightCm);
    final categoryColor = BmiCalculator.categoryColor(record.category);
    final categoryFill = BmiCalculator.categoryFillColor(record.category);

    return GlassContainer(
      borderRadius: BorderRadius.circular(22),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: categoryFill,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.surfacePure,
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        BmiCalculator.categoryIcon(record.category),
                        size: 20,
                        color: categoryColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            record.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.charcoal,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${BmiCalculator.formatDate(record.date)} • '
                            '$weightText kg • $heightText cm',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          record.bmi.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.charcoal,
                            letterSpacing: -0.5,
                            height: 1.05,
                          ),
                        ),
                        const SizedBox(height: 4),
                        BmiCategoryBadge(
                          category: record.category,
                          fontSize: 11,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColors.dividerSoft,
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    _QuickActionButton(
                      icon: Icons.edit_outlined,
                      label: 'Ubah',
                      color: AppColors.charcoalSoft,
                      onPressed: onEdit,
                    ),
                    const SizedBox(width: 8),
                    _QuickActionButton(
                      icon: Icons.delete_outline_rounded,
                      label: 'Hapus',
                      color: AppColors.obeseText,
                      onPressed: onDelete,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: color,
        backgroundColor: AppColors.surfacePure.withValues(alpha: 0.7),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: const StadiumBorder(),
      ),
      icon: Icon(icon, size: 15),
      label: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
