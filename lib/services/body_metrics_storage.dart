import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/body_metrics_entry.dart';

/// Local, namespaced storage for measurements. It never writes to profile
/// height or weight preferences used by the Profile screen.
class BodyMetricsStorage {
  static const _entriesKey = 'body_metrics_entries_v1';

  Future<List<BodyMetricsEntry>> loadEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_entriesKey);
    if (saved == null || saved.isEmpty) return [];
    try {
      final raw = jsonDecode(saved) as List<dynamic>;
      final entries = <BodyMetricsEntry>[];
      for (final item in raw) {
        try {
          entries.add(BodyMetricsEntry.fromJson(
            Map<String, dynamic>.from(item as Map),
          ));
        } on Object {
          // Skip an invalid row without discarding other locally saved data.
        }
      }
      entries.sort((a, b) => a.date.compareTo(b.date));
      return entries;
    } on Object {
      return [];
    }
  }

  Future<void> saveEntries(List<BodyMetricsEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final sorted = [...entries]..sort((a, b) => a.date.compareTo(b.date));
    await prefs.setString(
      _entriesKey,
      jsonEncode(sorted.map((entry) => entry.toJson()).toList()),
    );
  }
}
