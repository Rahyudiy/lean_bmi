/// Input validation helpers for BMI form fields.
abstract final class Validators {
  /// Validates that the full name field is non-empty after trimming whitespace.
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama lengkap wajib diisi';
    }
    return null;
  }

  /// Parses a numeric string, accepting either `.` or `,` as decimal separator.
  static double? parsePositiveNumber(String? value) {
    if (value == null) return null;
    final normalized = value.trim().replaceAll(',', '.');
    if (normalized.isEmpty) return null;
    final parsed = double.tryParse(normalized);
    if (parsed == null || parsed.isNaN || parsed.isInfinite || parsed <= 0) {
      return null;
    }
    return parsed;
  }

  /// Validates that a numeric field contains a valid number greater than zero.
  static String? validatePositiveNumber(String? value, String fieldLabel) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldLabel wajib diisi';
    }
    if (parsePositiveNumber(value) == null) {
      return '$fieldLabel harus berupa angka lebih dari 0';
    }
    return null;
  }
}
