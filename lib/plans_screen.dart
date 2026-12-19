import 'package:flutter/material.dart';
import 'plans.dart';
import 'ui.dart';

class PlansScreen extends StatelessWidget {
  const PlansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Plans'),
          bottom: const TabBar(tabs: [Tab(text: 'Workout'), Tab(text: 'Meals')]),
        ),
        body: const TabBarView(children: [_WorkoutTab(), _MealTab()]),
      ),
    );
  }
}

class _WorkoutTab extends StatelessWidget {
  const _WorkoutTab();

  @override
  Widget build(BuildContext context) {
    final days = <String>[];
    for (final e in workoutPlan) {
      if (!days.contains(e.day)) days.add(e.day);
    }
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        for (final d in days) ...[
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$d · ${workoutPlan.firstWhere((e) => e.day == d).focus}',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 6),
                  for (final e in workoutPlan.where((e) => e.day == d))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(child: Text(e.name)),
                          Text(
                            e.sets12 == e.sets3 ? '${e.sets12} × ${e.reps}' : '${e.sets12}→${e.sets3} × ${e.reps}',
                            style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
        Text('Sets shown as weeks 1-2 → from week 3 (when they differ).', style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
        const SizedBox(height: 8),
        Text('* $workoutNote', style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _MealTab extends StatelessWidget {
  const _MealTab();

  Status _tag(String t) {
    if (t == 'Training day') return Status.ok;
    if (t == 'Recovery') return Status.none;
    return Status.none;
  }

  Widget _meal(String label, String text) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label.toUpperCase(), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.grey.shade600)),
            Text(text),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        for (final m in mealPlan)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Text(m.day, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    const Spacer(),
                    StatusChip(m.tag, _tag(m.tag)),
                  ]),
                  _meal('Breakfast', m.breakfast),
                  _meal('Lunch', m.lunch),
                  _meal('Snack', m.snack),
                  _meal('Dinner', m.dinner),
                ],
              ),
            ),
          ),
        Text(mealNote, style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
        const SizedBox(height: 16),
      ],
    );
  }
}
