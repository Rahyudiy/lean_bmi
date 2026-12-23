import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:lean_bmi_calc/models/bmi_record.dart';

/// Local persistence service handling CRUD operations for [BmiRecord] items
/// using [SharedPreferences] and JSON serialization.
class BmiStorageService {
  const BmiStorageService();

  static const String _storageKey = 'lean_bmi_records_v1';

  /// Loads all saved BMI records from local storage, ordered newest-first.
  Future<List<BmiRecord>> loadRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final rawJson = prefs.getString(_storageKey);
    if (rawJson == null || rawJson.trim().isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! List) return [];

      return decoded
          .whereType<Map>()
          .map(
            (item) => BmiRecord.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    } on FormatException {
      return [];
    } on TypeError {
      return [];
    }
  }

  /// Overwrites the stored list of BMI records.
  Future<void> saveRecords(List<BmiRecord> records) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      records.map((record) => record.toJson()).toList(),
    );
    await prefs.setString(_storageKey, encoded);
  }

  /// Inserts a new [record] at the top of the persisted list and returns it.
  Future<List<BmiRecord>> addRecord(BmiRecord record) async {
    final records = await loadRecords();
    final updated = [record, ...records];
    await saveRecords(updated);
    return updated;
  }

  /// Replaces an existing record matching [updatedRecord.id] and persists it.
  Future<List<BmiRecord>> updateRecord(BmiRecord updatedRecord) async {
    final records = await loadRecords();
    final index = records.indexWhere((r) => r.id == updatedRecord.id);
    if (index != -1) {
      records[index] = updatedRecord;
      await saveRecords(records);
    }
    return records;
  }

  /// Removes the record with [id] from local storage and returns the updated list.
  Future<List<BmiRecord>> deleteRecord(String id) async {
    final records = await loadRecords();
    records.removeWhere((r) => r.id == id);
    await saveRecords(records);
    return records;
  }

  /// Clears all persisted BMI records.
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}
