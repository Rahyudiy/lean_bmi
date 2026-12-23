/// Represents a single BMI measurement record.
class BmiRecord {
  const BmiRecord({
    required this.id,
    required this.name,
    required this.weightKg,
    required this.heightCm,
    required this.date,
    required this.bmi,
    required this.category,
  });

  final String id;
  final String name;
  final double weightKg;
  final double heightCm;
  final DateTime date;
  final double bmi;
  final String category;

  BmiRecord copyWith({
    String? id,
    String? name,
    double? weightKg,
    double? heightCm,
    DateTime? date,
    double? bmi,
    String? category,
  }) {
    return BmiRecord(
      id: id ?? this.id,
      name: name ?? this.name,
      weightKg: weightKg ?? this.weightKg,
      heightCm: heightCm ?? this.heightCm,
      date: date ?? this.date,
      bmi: bmi ?? this.bmi,
      category: category ?? this.category,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'weightKg': weightKg,
      'heightCm': heightCm,
      'date': date.toIso8601String(),
      'bmi': bmi,
      'category': category,
    };
  }

  factory BmiRecord.fromJson(Map<String, dynamic> json) {
    return BmiRecord(
      id: json['id'] as String,
      name: json['name'] as String,
      weightKg: (json['weightKg'] as num).toDouble(),
      heightCm: (json['heightCm'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
      bmi: (json['bmi'] as num).toDouble(),
      category: json['category'] as String,
    );
  }
}
