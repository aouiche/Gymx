import 'package:flutter/material.dart';
import 'fields.dart';
import 'store.dart';
import 'ui.dart';
import 'sync_screen.dart';

class LogScreen extends StatefulWidget {
  final TrackerStore store;
  const LogScreen({super.key, required this.store});

  @override
  State<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends State<LogScreen> {
  DateTime day = dateOnly(DateTime.now());

  void _shift(int d) => setState(() => day = day.add(Duration(days: d)));

  Future<void> _pick() async {
    final p = await showDatePicker(
      context: context,
      initialDate: day,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (p != null) setState(() => day = dateOnly(p));
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.store.settings;
    final n = day.difference(s.startDate).inDays + 1;
    final label = (n >= 1 && n <= trackingDays) ? 'Day $n of $trackingDays' : 'Outside the 6-month plan';
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily log'),
        actions: [
          IconButton(
            tooltip: 'Import from watch',
            icon: const Icon(Icons.watch),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => WatchSyncScreen(store: widget.store))),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(
              children: [
                IconButton(onPressed: () => _shift(-1), icon: const Icon(Icons.chevron_left)),
                Expanded(
                  child: InkWell(
                    onTap: _pick,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        children: [
                          Text(fmtFull(day), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                        ],
                      ),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() => day = dateOnly(DateTime.now())),
                  child: const Text('Today'),
                ),
                IconButton(onPressed: () => _shift(1), icon: const Icon(Icons.chevron_right)),
              ],
            ),
          ),
          Expanded(child: EntryForm(key: ValueKey(dayKey(day)), store: widget.store, day: day)),
        ],
      ),
    );
  }
}

class EntryForm extends StatefulWidget {
  final TrackerStore store;
  final DateTime day;
  const EntryForm({super.key, required this.store, required this.day});

  @override
  State<EntryForm> createState() => _EntryFormState();
}

class _EntryFormState extends State<EntryForm> {
  final Map<String, TextEditingController> ctl = {};
  bool? strength;

  @override
  void initState() {
    super.initState();
    final e = widget.store.entryFor(widget.day);
    for (final f in fields) {
      if (f.kind == Kind.yesNo) {
        final v = e[f.key];
        strength = v is bool ? v : null;
        continue;
      }
      final v = e[f.key];
      String t = '';
      if (v is num) {
        t = (v == v.roundToDouble()) ? v.toInt().toString() : v.toString();
      } else if (v is String) {
        t = v;
      }
      ctl[f.key] = TextEditingController(text: t);
    }
  }

  @override
  void dispose() {
    for (final c in ctl.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final data = <String, dynamic>{};
    String? error;
    for (final f in fields) {
      if (f.kind == Kind.yesNo) {
        if (strength != null) data[f.key] = strength;
        continue;
      }
      final t = ctl[f.key]!.text.trim();
      if (t.isEmpty) continue;
      if (f.kind == Kind.text) {
        data[f.key] = t;
        continue;
      }
      final v = double.tryParse(t.replaceAll(',', '.'));
      if (v == null || v < 0) {
        error = '${f.label}: enter a number of 0 or more.';
        break;
      }
      if (f.kind == Kind.integer) {
        if (v < 1 || v > 5 || v != v.roundToDouble()) {
          error = '${f.label}: enter a whole number from 1 to 5.';
          break;
        }
        data[f.key] = v.toInt();
      } else {
        data[f.key] = v;
      }
    }
    final messenger = ScaffoldMessenger.of(context);
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    await widget.store.saveEntry(widget.day, data);
    messenger.showSnackBar(const SnackBar(content: Text('Saved')));
  }

  Widget _numberField(Field f, double width) {
    return SizedBox(
      width: width,
      child: TextField(
        controller: ctl[f.key],
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: inputDeco(f.label, f.unit),
      ),
    );
  }

  Widget _group(String g) {
    final gf = fields.where((f) => f.group == g).toList();
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: LayoutBuilder(builder: (context, c) {
          final half = (c.maxWidth - 10) / 2;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(g.toUpperCase(),
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.primary)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final f in gf)
                    if (f.kind == Kind.yesNo)
                      SizedBox(
                        width: c.maxWidth,
                        child: Row(
                          children: [
                            Expanded(child: Text(f.label)),
                            ChoiceChip(
                              label: const Text('Yes'),
                              selected: strength == true,
                              onSelected: (s) => setState(() => strength = s ? true : null),
                            ),
                            const SizedBox(width: 8),
                            ChoiceChip(
                              label: const Text('No'),
                              selected: strength == false,
                              onSelected: (s) => setState(() => strength = s ? false : null),
                            ),
                          ],
                        ),
                      )
                    else if (f.kind == Kind.text)
                      SizedBox(
                        width: c.maxWidth,
                        child: TextField(
                          controller: ctl[f.key],
                          minLines: 1,
                          maxLines: 3,
                          decoration: inputDeco(f.label, ''),
                        ),
                      )
                    else
                      _numberField(f, half),
                ],
              ),
            ],
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 12),
            children: [for (final g in groups) _group(g)],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(onPressed: _save, icon: const Icon(Icons.save), label: const Text('Save entry')),
            ),
          ),
        ),
      ],
    );
  }
}
