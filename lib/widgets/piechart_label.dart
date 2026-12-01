import 'dart:math';

import 'package:flutter/material.dart';

import '../utils/category_stats.dart';

class PiechartLabel extends StatelessWidget {
  final List<CategoryStat> stats;
  final double height;

  const PiechartLabel({super.key, required this.stats, this.height = 280});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _PiePainter(stats)),
    );
  }
}

class _LabelItem {
  final Offset edge;
  final Offset elbow;
  final Offset dir;
  final bool right;
  final String category;
  final String pctText;
  final Color color;
  final double height;
  double y;

  _LabelItem(
    this.edge,
    this.elbow,
    this.dir,
    this.right,
    this.category,
    this.pctText,
    this.color,
    this.height,
  ) : y = elbow.dy;
}

class _PiePainter extends CustomPainter {
  final List<CategoryStat> stats;
  _PiePainter(this.stats);

  TextPainter _line(String text, double maxWidth, {bool bold = false}) {
    return TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: Colors.black87,
          fontSize: 11,
          height: 1.25,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: maxWidth);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (stats.isEmpty) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width * 0.20, size.height / 2 - 28);
    final rect = Rect.fromCircle(center: center, radius: radius);

    final separator = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.2;

    const radialLead = 22.0;
    const sideLead = 10.0;
    const straightLead = 12.0;
    const curve = 6.0;
    const minGap = 4.0;

    final itemHeight =
        _line('Ag', 200).height + _line('0%', 200, bold: true).height;

    final items = <_LabelItem>[];
    final starts = <double>[];
    var start = -pi / 2;

    for (final s in stats) {
      final sweep = s.percent / 100 * 2 * pi;
      final color = colorForCategory(s.category);
      starts.add(start);

      canvas.drawArc(rect, start, sweep, true, Paint()..color = color);

      final mid = start + sweep / 2;
      final dir = Offset(cos(mid), sin(mid));
      final right = dir.dx >= 0;

      final edge = center + dir * radius;
      final elbow = center + dir * (radius + radialLead);
      final pctText = s.percent < 1 ? '<1%' : '${s.percent.round()}%';

      items.add(
        _LabelItem(
          edge,
          elbow,
          dir,
          right,
          s.category,
          pctText,
          color,
          itemHeight,
        ),
      );
      start += sweep;
    }

    if (stats.length > 1) {
      for (final a in starts) {
        canvas.drawLine(
          center,
          center + Offset(cos(a) * radius, sin(a) * radius),
          separator,
        );
      }
    }

    for (final side in [true, false]) {
      final group = items.where((i) => i.right == side).toList()
        ..sort((a, b) => a.y.compareTo(b.y));

      if (group.isEmpty) continue;

      for (var i = 0; i < group.length; i++) {
        final minY = i == 0
            ? group[i].height / 2 + 4
            : group[i - 1].y +
                  (group[i - 1].height + group[i].height) / 2 +
                  minGap;
        if (group[i].y < minY) group[i].y = minY;
      }

      // Tarik sedikit ke atas kalau menumpuk ke bawah
      final topLimit = group.first.height / 2 + 4;
      final excess = group.last.y - group.last.elbow.dy;
      if (excess > 0 && group.first.y > topLimit) {
        final shift = min(group.first.y - topLimit, excess / 2);
        for (final item in group) {
          item.y -= shift;
        }
      }

      for (var i = group.length - 1; i >= 0; i--) {
        final maxY = i == group.length - 1
            ? size.height - group[i].height / 2 - 4
            : group[i + 1].y -
                  (group[i + 1].height + group[i].height) / 2 -
                  minGap;
        if (group[i].y > maxY) group[i].y = maxY;
      }
    }

    final safeRadius = radius + 22.0;

    for (final i in items) {
      // Pastikan endX tidak pernah masuk ke dalam lingkaran pada posisi i.y
      final dy = (i.y - center.dy).abs();
      final minOffsetX = dy < safeRadius
          ? sqrt(safeRadius * safeRadius - dy * dy)
          : 16.0;
      final naturalX = i.elbow.dx + (i.right ? sideLead : -sideLead);
      final endX = i.right
          ? max(naturalX, center.dx + minOffsetX)
          : min(naturalX, center.dx - minOffsetX);

      final maxWidth = max(30.0, i.right ? size.width - endX - 8 : endX - 8);
      final name = _line(i.category, maxWidth);
      final pct = _line(i.pctText, maxWidth, bold: true);

      final linePaint = Paint()
        ..color = i.color
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      final straightEnd = center + i.dir * (radius + straightLead);
      final dxSpan = (endX - straightEnd.dx).abs();
      final c = min(curve, dxSpan * 0.45);

      final path = Path()
        ..moveTo(i.edge.dx, i.edge.dy)
        ..lineTo(straightEnd.dx, straightEnd.dy)
        ..cubicTo(
          straightEnd.dx + i.dir.dx * c,
          straightEnd.dy + i.dir.dy * c,
          endX + (i.right ? -c : c),
          i.y,
          endX,
          i.y,
        );
      canvas.drawPath(path, linePaint);

      final top = i.y - i.height / 2;
      if (i.right) {
        final x = endX + 4;
        name.paint(canvas, Offset(x, top));
        pct.paint(canvas, Offset(x, top + name.height));
      } else {
        final x = endX - 4;
        name.paint(canvas, Offset(x - name.width, top));
        pct.paint(canvas, Offset(x - pct.width, top + name.height));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PiePainter oldDelegate) => true;
}
