import 'package:flutter/material.dart';
import 'store.dart';

class LineChart extends StatelessWidget {
  final List<Point> points;
  final Color color;
  final String unit;
  const LineChart({super.key, required this.points, required this.color, this.unit = ''});

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return SizedBox(
        height: 160,
        child: Center(child: Text('No data yet', style: TextStyle(color: Colors.grey.shade600))),
      );
    }
    return SizedBox(
      height: 180,
      width: double.infinity,
      child: CustomPaint(painter: _LinePainter(points, color)),
    );
  }
}

class _LinePainter extends CustomPainter {
  final List<Point> pts;
  final Color color;
  _LinePainter(this.pts, this.color);

  void _text(Canvas c, String t, Offset o, {bool right = false, bool center = false}) {
    final tp = TextPainter(
      text: TextSpan(text: t, style: const TextStyle(fontSize: 10, color: Color(0xFF6B7280))),
      textDirection: TextDirection.ltr,
    )..layout();
    double dx = o.dx;
    if (right) dx -= tp.width;
    if (center) dx -= tp.width / 2;
    tp.paint(c, Offset(dx, o.dy - tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    const left = 38.0, right = 10.0, top = 10.0, bottom = 24.0;
    final w = size.width - left - right, h = size.height - top - bottom;
    double minV = pts.first.value, maxV = pts.first.value;
    for (final p in pts) {
      if (p.value < minV) minV = p.value;
      if (p.value > maxV) maxV = p.value;
    }
    double pad = (maxV - minV) * 0.15;
    if (pad == 0) pad = 1;
    final lo = minV - pad, hi = maxV + pad;

    final grid = Paint()
      ..color = const Color(0xFFE5E7EB)
      ..strokeWidth = 1;
    for (int i = 0; i <= 4; i++) {
      final y = top + h * i / 4;
      canvas.drawLine(Offset(left, y), Offset(left + w, y), grid);
      _text(canvas, (hi - (hi - lo) * i / 4).toStringAsFixed(0), Offset(left - 6, y), right: true);
    }

    final t0 = pts.first.date, t1 = pts.last.date;
    final span = t1.difference(t0).inDays;
    Offset at(Point p) {
      final fx = span == 0 ? 0.5 : p.date.difference(t0).inDays / span;
      return Offset(left + w * fx, top + h * (1 - (p.value - lo) / (hi - lo)));
    }

    final line = Paint()
      ..color = color
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    final path = Path();
    for (int i = 0; i < pts.length; i++) {
      final o = at(pts[i]);
      if (i == 0) {
        path.moveTo(o.dx, o.dy);
      } else {
        path.lineTo(o.dx, o.dy);
      }
    }
    canvas.drawPath(path, line);
    final dot = Paint()..color = color;
    for (final p in pts) {
      canvas.drawCircle(at(p), 3, dot);
    }

    _text(canvas, fmtShort(t0), Offset(left, size.height - 8));
    if (span > 0) _text(canvas, fmtShort(t1), Offset(left + w, size.height - 8), right: true);
  }

  @override
  bool shouldRepaint(covariant _LinePainter old) => true;
}
