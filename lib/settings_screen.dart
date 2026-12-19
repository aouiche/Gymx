import 'package:flutter/material.dart';
import 'store.dart';
import 'ui.dart';
import 'sync_screen.dart';

class SettingsScreen extends StatefulWidget {
  final TrackerStore store;
  const SettingsScreen({super.key, required this.store});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late DateTime start;
  final Map<String, TextEditingController> c = {};

  static const items = <List<String>>[
    ['startWeight', 'Start weight', 'kg'],
    ['startWaist', 'Start waist', 'cm'],
    ['kcal', 'Daily calorie target', 'kcal'],
    ['protein', 'Daily protein target', 'g'],
    ['sessions', 'Strength sessions per week', ''],
    ['steps', 'Daily steps goal', ''],
    ['water', 'Daily water goal', 'L'],
    ['sleep', 'Daily sleep goal', 'h'],
  ];

  double _get(Settings s, String k) {
    switch (k) {
      case 'startWeight':
        return s.startWeight;
      case 'startWaist':
        return s.startWaist;
      case 'kcal':
        return s.kcal;
      case 'protein':
        return s.protein;
      case 'sessions':
        return s.sessions;
      case 'steps':
        return s.steps;
      case 'water':
        return s.water;
      default:
        return s.sleep;
    }
  }

  @override
  void initState() {
    super.initState();
    final s = widget.store.settings;
    start = s.startDate;
    for (final it in items) {
      final v = _get(s, it[0]);
      c[it[0]] = TextEditingController(text: v == v.roundToDouble() ? v.toInt().toString() : v.toString());
    }
  }

  @override
  void dispose() {
    for (final t in c.values) {
      t.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final vals = <String, double>{};
    for (final it in items) {
      final v = double.tryParse(c[it[0]]!.text.trim().replaceAll(',', '.'));
      if (v == null || v <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${it[1]}: enter a number greater than 0.')));
        return;
      }
      vals[it[0]] = v;
    }
    await widget.store.saveSettings(Settings(
      startDate: start,
      startWeight: vals['startWeight']!,
      startWaist: vals['startWaist']!,
      kcal: vals['kcal']!,
      protein: vals['protein']!,
      sessions: vals['sessions']!,
      steps: vals['steps']!,
      water: vals['water']!,
      sleep: vals['sleep']!,
    ));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Settings saved')));
  }

  Future<void> _pickDate() async {
    final p = await showDatePicker(context: context, initialDate: start, firstDate: DateTime(2020), lastDate: DateTime(2100));
    if (p != null) setState(() => start = dateOnly(p));
  }

  Future<void> _reset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete all data?'),
        content: const Text('This removes every daily entry and restores the default settings. It cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) {
      await widget.store.resetAll();
      if (!mounted) return;
      final s = widget.store.settings;
      setState(() {
        start = s.startDate;
        for (final it in items) {
          final v = _get(s, it[0]);
          c[it[0]]!.text = v == v.roundToDouble() ? v.toInt().toString() : v.toString();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Start date'),
                    subtitle: Text(fmtFull(start)),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: _pickDate,
                  ),
                  const SizedBox(height: 6),
                  for (final it in items) ...[
                    TextField(
                      controller: c[it[0]],
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: inputDeco(it[1], it[2]),
                    ),
                    const SizedBox(height: 10),
                  ],
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Steps, water and sleep goals are editable defaults; they were not in the original spreadsheet.',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(width: double.infinity, child: FilledButton(onPressed: _save, child: const Text('Save settings'))),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.watch),
              title: const Text('Import from watch'),
              subtitle: const Text('Steps, sleep, weight and workouts via Health Connect'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => WatchSyncScreen(store: widget.store))),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _reset,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Delete all data'),
          ),
        ],
      ),
    );
  }
}
