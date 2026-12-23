import 'package:flutter/material.dart';

import 'package:lean_bmi_calc/core/constants/app_colors.dart';
import 'package:lean_bmi_calc/models/bmi_record.dart';

/// Utilities for BMI calculation, category classification, statistics, and formatting.
abstract final class BmiCalculator {
  static const List<String> categories = [
    'Kurus',
    'Normal',
    'Gemuk',
    'Obesitas',
  ];

  static const List<String> _indonesianMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  /// Computes BMI from weight in kilograms and height in centimeters,
  /// rounded to 1 decimal place.
  static double calculate(double weightKg, double heightCm) {
    if (weightKg <= 0 || heightCm <= 0) return 0;
    final heightM = heightCm / 100;
    final raw = weightKg / (heightM * heightM);
    return double.parse(raw.toStringAsFixed(1));
  }

  /// Classifies a BMI score into Indonesian health categories.
  static String classify(double bmi) {
    if (bmi < 18.5) return 'Kurus';
    if (bmi < 25.0) return 'Normal';
    if (bmi < 30.0) return 'Gemuk';
    return 'Obesitas';
  }

  /// Computes the mean BMI across [records], returning 0 when empty.
  static double averageBmi(List<BmiRecord> records) {
    if (records.isEmpty) return 0;
    final total = records.fold<double>(0, (sum, record) => sum + record.bmi);
    return double.parse((total / records.length).toStringAsFixed(1));
  }

  /// Counts the number of [records] per standard BMI category.
  static Map<String, int> countByCategory(List<BmiRecord> records) {
    final counts = {for (final category in categories) category: 0};
    for (final record in records) {
      counts[record.category] = (counts[record.category] ?? 0) + 1;
    }
    return counts;
  }

  /// Returns the semantic foreground color for a BMI category label.
  static Color categoryColor(String category) {
    switch (category) {
      case 'Kurus':
        return AppColors.underweightText;
      case 'Normal':
        return AppColors.normalText;
      case 'Gemuk':
        return AppColors.overweightText;
      case 'Obesitas':
        return AppColors.obeseText;
      default:
        return AppColors.textSecondary;
    }
  }

  /// Returns the semantic soft pill background color for a BMI category label.
  static Color categoryFillColor(String category) {
    switch (category) {
      case 'Kurus':
        return AppColors.underweightFill;
      case 'Normal':
        return AppColors.normalFill;
      case 'Gemuk':
        return AppColors.overweightFill;
      case 'Obesitas':
        return AppColors.obeseFill;
      default:
        return AppColors.dividerSoft;
    }
  }

  /// Returns a minimalist vector icon representing the BMI category.
  static IconData categoryIcon(String category) {
    switch (category) {
      case 'Kurus':
        return Icons.trending_down_rounded;
      case 'Normal':
        return Icons.check_circle_outline_rounded;
      case 'Gemuk':
        return Icons.trending_up_rounded;
      case 'Obesitas':
        return Icons.priority_high_rounded;
      default:
        return Icons.monitor_weight_outlined;
    }
  }

  /// Formats a [DateTime] into a concise Indonesian date string (e.g. `27 Nov 2026`).
  static String formatDate(DateTime date) {
    final monthName = _indonesianMonths[date.month - 1];
    return '${date.day} $monthName ${date.year}';
  }

  /// Formats decimal values without trailing `.0` when whole.
  static String formatMeasurement(double value) {
    return value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(1);
  }
}
