import 'package:flutter/material.dart';
import 'store.dart';
import 'ui.dart';

class WeeklyScreen extends StatelessWidget {
  final TrackerStore store;
  const WeeklyScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final s = store.settings;
        final today = dateOnly(DateTime.now());
        const weeks = 27;
        final cards = <Widget>[];
        double? prevWeight;
        for (int i = 0; i < weeks; i++) {
          final from = s.startDate.add(Duration(days: 7 * i));
          final to = from.add(const Duration(days: 6));
          final started = !from.isAfter(today);
          final hasData = store.between(from, to).isNotEmpty;
          final aw = store.avg('weight', from, to);
          final change = (aw != null && prevWeight != null) ? aw - prevWeight : null;
          if (aw != null) prevWeight = aw;
          if (!started && !hasData) continue;

          final kcal = store.avg('kcal', from, to);
          final prot = store.avg('protein', from, to);
          final steps = store.avg('steps', from, to);
          final walk = store.sum('walking', from, to);
          final run = store.sum('running', from, to);
          final sess = store.strengthSessions(from, to);
          final isCurrent = !from.isAfter(today) && !to.isBefore(today);
          final sessStatus = sess >= s.sessions ? Status.ok : (to.isBefore(today) ? Status.warn : Status.none);

          cards.add(Card(
            margin: const EdgeInsets.only(bottom: 10),
            shape: isCurrent
                ? RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: Color(0xFF2563EB), width: 2),
                  )
                : null,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('Week ${i + 1}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      const SizedBox(width: 8),
                      Text('${fmtShort(from)} – ${fmtShort(to)}', style: TextStyle(color: Colors.grey.shade600)),
                      const Spacer(),
                      if (isCurrent) const StatusChip('Current', Status.none),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _row('Avg weight', aw == null ? '–' : '${n1(aw)} kg${change == null ? '' : '  (${signed1(change)})'}', null),
                  _row('Avg calories', kcal == null ? '–' : '${n0(kcal)} kcal', kcalStatus(kcal, s)),
                  _row('Avg protein', prot == null ? '–' : '${n0(prot)} g', atLeast(prot, s.protein)),
                  _row('Avg steps', steps == null ? '–' : n0(steps), atLeast(steps, s.steps)),
                  _row('Walking / running', '${n0(walk)} / ${n0(run)} min', null),
                  _row('Strength sessions', '$sess of ${s.sessions.round()}', sessStatus),
                ],
              ),
            ),
          ));
        }
        return Scaffold(
          appBar: AppBar(title: const Text('Weekly review')),
          body: ListView(padding: const EdgeInsets.all(12), children: cards.reversed.toList()),
        );
      },
    );
  }

  Widget _row(String label, String value, Status? st) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(label, style: TextStyle(color: Colors.grey.shade700))),
          if (st == null) Text(value, style: const TextStyle(fontWeight: FontWeight.w600)) else StatusChip(value, st),
        ],
      ),
    );
  }
}
