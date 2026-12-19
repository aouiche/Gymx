import 'package:flutter/material.dart';
import 'store.dart';

const okBg = Color(0xFFDCFCE7), okFg = Color(0xFF166534);
const warnBg = Color(0xFFFEF3C7), warnFg = Color(0xFF92400E);
const badBg = Color(0xFFFEE2E2), badFg = Color(0xFF991B1B);
const calorieTolerance = 0.10;

enum Status { ok, warn, bad, none }

Status kcalStatus(double? v, Settings s) {
  if (v == null || v <= 0) return Status.none;
  if (v > s.kcal * (1 + calorieTolerance)) return Status.bad;
  if (v < s.kcal * (1 - calorieTolerance)) return Status.warn;
  return Status.ok;
}

Status atLeast(double? v, double target) {
  if (v == null || v <= 0) return Status.none;
  return v >= target ? Status.ok : Status.warn;
}

class StatusChip extends StatelessWidget {
  final String text;
  final Status status;
  const StatusChip(this.text, this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    Color bg = const Color(0xFFE5E7EB), fg = const Color(0xFF374151);
    if (status == Status.ok) {
      bg = okBg;
      fg = okFg;
    } else if (status == Status.warn) {
      bg = warnBg;
      fg = warnFg;
    } else if (status == Status.bad) {
      bg = badBg;
      fg = badFg;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(text, style: TextStyle(color: fg, fontWeight: FontWeight.w600, fontSize: 12)),
    );
  }
}

class StatCard extends StatelessWidget {
  final String label, value, sub;
  final Color accent;
  final double width;
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.sub,
    required this.accent,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Card(
        clipBehavior: Clip.antiAlias,
        margin: EdgeInsets.zero,
        child: Container(
          decoration: BoxDecoration(border: Border(top: BorderSide(color: accent, width: 3))),
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.grey.shade600, letterSpacing: .5)),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 2),
              Text(sub, style: TextStyle(fontSize: 11, color: Colors.grey.shade600), maxLines: 2, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }
}

String n0(double v) {
  final s = v.round().toString();
  final b = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0 && s[i - 1] != '-') b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}

String n1(double v) => v.toStringAsFixed(1);
String signed1(double v) => (v > 0 ? '+' : '') + v.toStringAsFixed(1);

InputDecoration inputDeco(String label, String unit) => InputDecoration(
      labelText: label,
      suffixText: unit.isEmpty ? null : unit,
      filled: true,
      fillColor: const Color(0xFFFFF9DB),
      isDense: true,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    );
