import 'package:flutter/material.dart';

import 'package:lean_bmi_calc/core/utils/bmi_calculator.dart';

/// Soft pill-shaped semantic badge representing a BMI category.
class BmiCategoryBadge extends StatelessWidget {
  const BmiCategoryBadge({
    super.key,
    required this.category,
    this.fontSize = 12,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
    this.centered = false,
  });

  final String category;
  final double fontSize;
  final EdgeInsetsGeometry padding;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final textColor = BmiCalculator.categoryColor(category);
    final fillColor = BmiCalculator.categoryFillColor(category);

    return Container(
      padding: padding,
      alignment: centered ? Alignment.center : null,
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        category,
        textAlign: centered ? TextAlign.center : null,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}
