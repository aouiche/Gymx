import 'package:health/health.dart';
import 'store.dart';

class SyncResult {
  int days = 0;
  int values = 0;
  String? error;
  final List<String> notes = [];
}

/// Reads watch data through Android Health Connect and merges it into the log.
/// Works with any watch app that writes to Health Connect.
class WatchSync {
  static final Health _health = Health();

  static const _types = <HealthDataType>[
    HealthDataType.ACTIVE_ENERGY_BURNED,
    HealthDataType.SLEEP_ASLEEP,
    HealthDataType.SLEEP_SESSION,
    HealthDataType.WEIGHT,
    HealthDataType.WATER,
    HealthDataType.WORKOUT,
  ];

  static double? _num(HealthDataPoint p) {
    final v = p.value;
    if (v is NumericHealthValue) return v.numericValue.toDouble();
    return null;
  }

  static Future<SyncResult> run(TrackerStore store, DateTime from, DateTime to, {required bool overwrite}) async {
    final r = SyncResult();
    try {
      await _health.configure();
      final status = await _health.getHealthConnectSdkStatus();
      if (status != HealthConnectSdkStatus.sdkAvailable) {
        r.error = 'Health Connect is not installed or needs an update. Install it from the Play Store, then try again.';
        return r;
      }
      final all = <HealthDataType>[HealthDataType.STEPS, ..._types];
      final granted = await _health.requestAuthorization(
        all,
        permissions: all.map((_) => HealthDataAccess.READ).toList(),
      );
      if (!granted) {
        r.error = 'Permission was not granted. Allow access in Health Connect and try again.';
        return r;
      }

      final start = dateOnly(from);
      final end = dateOnly(to).add(const Duration(days: 1));
      final pts = await _health.getHealthDataFromTypes(types: _types, startTime: start, endTime: end);

      final byDay = <String, Map<String, dynamic>>{};
      final sleepAsleep = <String, double>{};
      final sleepSession = <String, double>{};
      final weightAt = <String, DateTime>{};
      Map<String, dynamic> day(DateTime d) => byDay.putIfAbsent(dayKey(dateOnly(d)), () => <String, dynamic>{});
      String k(DateTime d) => dayKey(dateOnly(d));

      for (final p in pts) {
        final end0 = p.dateTo.toLocal();
        final dk = k(end0);
        final v = _num(p);
        switch (p.type) {
          case HealthDataType.ACTIVE_ENERGY_BURNED:
            if (v != null) day(end0)['activekcal'] = ((day(end0)['activekcal'] ?? 0.0) as double) + v;
            break;
          case HealthDataType.SLEEP_ASLEEP:
            if (v != null) sleepAsleep[dk] = (sleepAsleep[dk] ?? 0) + v / 60.0;
            break;
          case HealthDataType.SLEEP_SESSION:
            if (v != null) sleepSession[dk] = (sleepSession[dk] ?? 0) + v / 60.0;
            break;
          case HealthDataType.WEIGHT:
            if (v != null && (weightAt[dk] == null || end0.isAfter(weightAt[dk]!))) {
              weightAt[dk] = end0;
              day(end0)['weight'] = v;
            }
            break;
          case HealthDataType.WATER:
            if (v != null) day(end0)['water'] = ((day(end0)['water'] ?? 0.0) as double) + v;
            break;
          case HealthDataType.WORKOUT:
            final name = (p.workoutSummary?.workoutType ?? '').toString().toUpperCase();
            final mins = p.dateTo.difference(p.dateFrom).inMinutes.toDouble();
            final m = day(end0);
            final meters = (p.workoutSummary?.totalDistance ?? 0).toDouble();
            if (name.contains('RUNNING')) {
              m['running'] = ((m['running'] ?? 0.0) as double) + mins;
              m['distance'] = ((m['distance'] ?? 0.0) as double) + meters / 1000.0;
            } else if (name.contains('WALKING')) {
              m['walking'] = ((m['walking'] ?? 0.0) as double) + mins;
              m['distance'] = ((m['distance'] ?? 0.0) as double) + meters / 1000.0;
            } else if (name.contains('STRENGTH') || name.contains('WEIGHTLIFTING')) {
              m['strength'] = true;
              m['duration'] = ((m['duration'] ?? 0.0) as double) + mins;
              m['workout'] = 'Strength training (watch)';
            }
            break;
          default:
            break;
        }
      }
      for (final e in sleepSession.entries) {
        final a = sleepAsleep[e.key];
        byDay.putIfAbsent(e.key, () => <String, dynamic>{})['sleep'] = (a != null && a > 0) ? a : e.value;
      }
      for (final e in sleepAsleep.entries) {
        byDay.putIfAbsent(e.key, () => <String, dynamic>{})['sleep'] = e.value;
      }

      // Steps: one aggregated (de-duplicated) total per day.
      for (DateTime d = start; d.isBefore(end); d = d.add(const Duration(days: 1))) {
        final next = d.add(const Duration(days: 1));
        final steps = await _health.getTotalStepsInInterval(d, next);
        if (steps != null && steps > 0) {
          byDay.putIfAbsent(dayKey(d), () => <String, dynamic>{})['steps'] = steps;
        }
      }

      for (final e in byDay.entries) {
        final date = DateTime.parse(e.key);
        final existing = Map<String, dynamic>.from(store.entryFor(date));
        int added = 0;
        e.value.forEach((key, value) {
          dynamic out = value;
          if (value is double) {
            if (value <= 0) return;
            out = (key == 'activekcal' || key == 'running' || key == 'walking' || key == 'duration')
                ? value.round()
                : double.parse(value.toStringAsFixed(key == 'water' ? 2 : 1));
          }
          if (overwrite || existing[key] == null) {
            existing[key] = out;
            added++;
          }
        });
        if (added > 0) {
          await store.saveEntry(date, existing);
          r.days++;
          r.values += added;
        }
      }
      if (byDay.isEmpty) {
        r.notes.add('Health Connect returned no data for this period. Check that your watch app is syncing into Health Connect.');
      }
    } catch (e) {
      r.error = 'Could not read Health Connect: $e';
    }
    return r;
  }
}
