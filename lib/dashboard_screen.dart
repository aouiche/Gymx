import 'package:flutter/material.dart';
import 'chart.dart';
import 'store.dart';
import 'ui.dart';

class DashboardScreen extends StatelessWidget {
  final TrackerStore store;
  const DashboardScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final s = store.settings;
        final from = s.startDate, to = store.endDate;
        final w = (MediaQuery.of(context).size.width - 12 * 2 - 10) / 2;

        final weight = store.latest('weight') ?? s.startWeight;
        final waist = store.latest('waist') ?? s.startWaist;
        final kcal = store.avg('kcal', from, to);
        final prot = store.avg('protein', from, to);
        final steps = store.avg('steps', from, to);
        final sleep = store.avg('sleep', from, to);
        final water = store.avg('water', from, to);
        final mood = store.avg('mood', from, to);
        final sessions = store.strengthSessions(from, to);
        final perWeek = sessions / (store.daysElapsed / 7);
        final foodDays = store.count('kcal', from, to, (v) => v is num && v > 0);
        final walk = store.sum('walking', from, to);
        final run = store.sum('running', from, to);
        final dist = store.sum('distance', from, to);
        final moodCount = store.count('mood', from, to, (v) => v is num);

        const blue = Color(0xFF2563EB), amber = Color(0xFFD97706), green = Color(0xFF059669);
        const teal = Color(0xFF0D9488), purple = Color(0xFF7C3AED), slate = Color(0xFF475569);

        Widget card(String l, String v, String sub, Color c) => StatCard(label: l, value: v, sub: sub, accent: c, width: w);

        return Scaffold(
          appBar: AppBar(title: const Text('Dashboard')),
          body: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  card('CURRENT WEIGHT', '${n1(weight)} kg', 'Since start: ${signed1(weight - s.startWeight)} kg', blue),
                  card('CURRENT WAIST', '${n1(waist)} cm', 'Since start: ${signed1(waist - s.startWaist)} cm', blue),
                  card('AVG DAILY CALORIES', kcal == null ? '–' : '${n0(kcal)} kcal',
                      kcal == null ? 'Target ${n0(s.kcal)} kcal' : '${((kcal / s.kcal - 1) * 100).round()}% vs target of ${n0(s.kcal)}', amber),
                  card('AVG DAILY PROTEIN', prot == null ? '–' : '${n0(prot)} g',
                      prot == null ? 'Target ${n0(s.protein)} g' : '${(prot / s.protein * 100).round()}% of ${n0(s.protein)} g target', amber),
                  card('AVG DAILY STEPS', steps == null ? '–' : n0(steps),
                      steps == null ? 'Goal ${n0(s.steps)}' : '${(steps / s.steps * 100).round()}% of ${n0(s.steps)} goal', green),
                  card('STRENGTH SESSIONS', '$sessions', 'Avg ${n1(perWeek)} / week · target ${s.sessions.round()}', teal),
                  card('DAYS WITH FOOD LOGGED', '$foodDays', 'of $trackingDays days · ${(foodDays / trackingDays * 100).round()}%', slate),
                  card('AVG SLEEP', sleep == null ? '–' : '${n1(sleep)} h',
                      'Goal ${n1(s.sleep)} h · water avg ${water == null ? '–' : n1(water)} L', purple),
                  card('WALKING TOTAL', '${n0(walk)} min', '${n1(walk / 60)} hours', green),
                  card('RUNNING TOTAL', '${n0(run)} min', '${n1(run / 60)} hours', green),
                  card('CARDIO DISTANCE', '${n1(dist)} km', 'Total logged', green),
                  card('AVG MOOD / ENERGY', mood == null ? '–' : '${n1(mood)} / 5', '$moodCount entries', purple),
                ],
              ),
              const SizedBox(height: 12),
              _chartCard('Weight (kg)', store.series('weight'), blue),
              const SizedBox(height: 10),
              _chartCard('Waist (cm)', store.series('waist'), teal),
              const SizedBox(height: 10),
              _chartCard('Calories (kcal)', store.series('kcal'), amber),
              const SizedBox(height: 10),
              _chartCard('Steps', store.series('steps'), green),
            ],
          ),
        );
      },
    );
  }

  Widget _chartCard(String title, List<Point> pts, Color c) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            LineChart(points: pts, color: c),
          ],
        ),
      ),
    );
  }
}
