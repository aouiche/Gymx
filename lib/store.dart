import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

const int trackingDays = 183;

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

const _wd = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _mo = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
String fmtShort(DateTime d) => '${d.day} ${_mo[d.month - 1]}';
String fmtFull(DateTime d) => '${_wd[d.weekday - 1]} ${d.day} ${_mo[d.month - 1]} ${d.year}';

double? numOf(Map<String, dynamic> e, String k) {
  final v = e[k];
  return v is num ? v.toDouble() : null;
}

class Settings {
  DateTime startDate;
  double startWeight, startWaist, kcal, protein, sessions, steps, water, sleep;
  Settings({
    required this.startDate,
    this.startWeight = 120,
    this.startWaist = 120,
    this.kcal = 2400,
    this.protein = 170,
    this.sessions = 4,
    this.steps = 8000,
    this.water = 2.5,
    this.sleep = 7,
  });

  factory Settings.defaults() => Settings(startDate: DateTime(2026, 12, 18));

  Map<String, dynamic> toJson() => {
        'startDate': dayKey(startDate),
        'startWeight': startWeight,
        'startWaist': startWaist,
        'kcal': kcal,
        'protein': protein,
        'sessions': sessions,
        'steps': steps,
        'water': water,
        'sleep': sleep,
      };

  factory Settings.fromJson(Map<String, dynamic> j) {
    final d = Settings.defaults();
    double g(String k, double def) => (j[k] is num) ? (j[k] as num).toDouble() : def;
    return Settings(
      startDate: j['startDate'] is String ? DateTime.parse(j['startDate'] as String) : d.startDate,
      startWeight: g('startWeight', d.startWeight),
      startWaist: g('startWaist', d.startWaist),
      kcal: g('kcal', d.kcal),
      protein: g('protein', d.protein),
      sessions: g('sessions', d.sessions),
      steps: g('steps', d.steps),
      water: g('water', d.water),
      sleep: g('sleep', d.sleep),
    );
  }
}

class Point {
  final DateTime date;
  final double value;
  const Point(this.date, this.value);
}

class TrackerStore extends ChangeNotifier {
  Settings settings = Settings.defaults();
  final Map<String, Map<String, dynamic>> entries = {};
  SharedPreferences? _prefs;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final s = _prefs!.getString('settings');
    if (s != null) settings = Settings.fromJson(jsonDecode(s) as Map<String, dynamic>);
    final e = _prefs!.getString('entries');
    if (e != null) {
      final m = jsonDecode(e) as Map<String, dynamic>;
      m.forEach((k, v) => entries[k] = Map<String, dynamic>.from(v as Map));
    }
  }

  Future<void> _persist() async {
    await _prefs?.setString('settings', jsonEncode(settings.toJson()));
    await _prefs?.setString('entries', jsonEncode(entries));
  }

  Map<String, dynamic> entryFor(DateTime d) => entries[dayKey(d)] ?? <String, dynamic>{};

  Future<void> saveEntry(DateTime d, Map<String, dynamic> data) async {
    final clean = <String, dynamic>{};
    data.forEach((k, v) {
      if (v == null) return;
      if (v is String && v.trim().isEmpty) return;
      clean[k] = v;
    });
    if (clean.isEmpty) {
      entries.remove(dayKey(d));
    } else {
      entries[dayKey(d)] = clean;
    }
    await _persist();
    notifyListeners();
  }

  Future<void> saveSettings(Settings s) async {
    settings = s;
    await _persist();
    notifyListeners();
  }

  Future<void> resetAll() async {
    entries.clear();
    settings = Settings.defaults();
    await _persist();
    notifyListeners();
  }

  // ---- aggregates ----
  Iterable<MapEntry<DateTime, Map<String, dynamic>>> between(DateTime from, DateTime to) sync* {
    for (final e in entries.entries) {
      final d = DateTime.parse(e.key);
      if (!d.isBefore(from) && !d.isAfter(to)) yield MapEntry(d, e.value);
    }
  }

  DateTime get endDate => settings.startDate.add(const Duration(days: trackingDays - 1));

  double? avg(String key, DateTime from, DateTime to) {
    double sum = 0;
    int n = 0;
    for (final e in between(from, to)) {
      final v = numOf(e.value, key);
      if (v != null && v > 0) {
        sum += v;
        n++;
      }
    }
    return n == 0 ? null : sum / n;
  }

  double sum(String key, DateTime from, DateTime to) {
    double s = 0;
    for (final e in between(from, to)) {
      s += numOf(e.value, key) ?? 0;
    }
    return s;
  }

  int count(String key, DateTime from, DateTime to, bool Function(dynamic) test) {
    int n = 0;
    for (final e in between(from, to)) {
      if (test(e.value[key])) n++;
    }
    return n;
  }

  int strengthSessions(DateTime from, DateTime to) => count('strength', from, to, (v) => v == true);

  List<Point> series(String key) {
    final out = <Point>[];
    final keys = entries.keys.toList()..sort();
    for (final k in keys) {
      final v = numOf(entries[k]!, key);
      if (v != null && v > 0) out.add(Point(DateTime.parse(k), v));
    }
    return out;
  }

  double? latest(String key) {
    final s = series(key);
    return s.isEmpty ? null : s.last.value;
  }

  int get daysElapsed {
    final n = dateOnly(DateTime.now()).difference(settings.startDate).inDays + 1;
    return n.clamp(1, trackingDays);
  }
}
