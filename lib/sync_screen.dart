import 'package:flutter/material.dart';
import 'health_sync.dart';
import 'store.dart';

class WatchSyncScreen extends StatefulWidget {
  final TrackerStore store;
  const WatchSyncScreen({super.key, required this.store});

  @override
  State<WatchSyncScreen> createState() => _WatchSyncScreenState();
}

class _WatchSyncScreenState extends State<WatchSyncScreen> {
  int range = 7; // 7, 30, or 0 = since start date
  bool overwrite = false;
  bool busy = false;
  String? message;
  bool isError = false;

  Future<void> _go() async {
    setState(() {
      busy = true;
      message = null;
    });
    final today = dateOnly(DateTime.now());
    final from = range == 0 ? widget.store.settings.startDate : today.subtract(Duration(days: range - 1));
    final res = await WatchSync.run(widget.store, from.isAfter(today) ? today : from, today, overwrite: overwrite);
    if (!mounted) return;
    setState(() {
      busy = false;
      isError = res.error != null;
      message = res.error ??
          (res.days == 0
              ? 'Nothing new to import. ${res.notes.join(' ')}'.trim()
              : 'Imported ${res.values} values across ${res.days} day(s). Review them in the Log tab.');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Import from watch')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('How it works', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 8),
                  const Text(
                    'This app reads your watch data from Android Health Connect, not directly over Bluetooth. '
                    'Your watch app (Mibro Fit) must first copy its data into Health Connect.',
                  ),
                  const SizedBox(height: 8),
                  const Text('1. In the watch app, turn on sharing / sync with Google Fit or Health Connect.'),
                  const Text('2. Open Health Connect > Data and access and check your watch app appears as a source for Steps.'),
                  const Text('3. Come back here and tap Import.'),
                  const SizedBox(height: 8),
                  Text(
                    'If the watch app only shares with Google Fit, a free bridge app such as Health Sync can copy it into Health Connect. '
                    'If nothing appears in Health Connect, this import cannot see the data.',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Period', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(label: const Text('Last 7 days'), selected: range == 7, onSelected: (_) => setState(() => range = 7)),
                      ChoiceChip(label: const Text('Last 30 days'), selected: range == 30, onSelected: (_) => setState(() => range = 30)),
                      ChoiceChip(label: const Text('Since start date'), selected: range == 0, onSelected: (_) => setState(() => range = 0)),
                    ],
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Overwrite values I already entered'),
                    subtitle: const Text('Off: only empty fields are filled.'),
                    value: overwrite,
                    onChanged: (v) => setState(() => overwrite = v),
                  ),
                  const Text(
                    'Fills: steps, sleep, weight, water, active calories, and walking / running / strength workouts (minutes, distance). '
                    'Food, waist, mood and notes stay manual. Health Connect usually only keeps the last 30 days unless history access is granted.',
                    style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: busy ? null : _go,
                      icon: busy
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.watch),
                      label: Text(busy ? 'Importing...' : 'Connect and import'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isError ? const Color(0xFFFEE2E2) : const Color(0xFFDCFCE7),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(message!, style: TextStyle(color: isError ? const Color(0xFF991B1B) : const Color(0xFF166534))),
            ),
          ],
        ],
      ),
    );
  }
}
