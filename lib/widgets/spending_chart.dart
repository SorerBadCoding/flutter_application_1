import 'package:flutter/material.dart';

import '../theme.dart';

/// Bar chart of daily spending, drawn by hand with a CustomPainter
/// (no chart package needed).
class SpendingChart extends StatelessWidget {
  const SpendingChart({
    super.key,
    required this.values,
    required this.today,
    required this.barColor,
    required this.labelColor,
    required this.gridColor,
  });

  final List<double> values; // one value per day
  final int today; // day of the month to highlight
  final Color barColor;
  final Color labelColor;
  final Color gridColor;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.infinite,
      painter: _SpendingChartPainter(
        values: values,
        today: today,
        barColor: barColor,
        labelColor: labelColor,
        gridColor: gridColor,
      ),
    );
  }
}

class _SpendingChartPainter extends CustomPainter {
  _SpendingChartPainter({
    required this.values,
    required this.today,
    required this.barColor,
    required this.labelColor,
    required this.gridColor,
  });

  final List<double> values;
  final int today;
  final Color barColor;
  final Color labelColor;
  final Color gridColor;

  static const double maxValue = 30;
  static const double rightLabelWidth = 44;
  static const double bottomLabelHeight = 30;

  @override
  void paint(Canvas canvas, Size size) {
    final chartWidth = size.width - rightLabelWidth;
    final chartHeight = size.height - bottomLabelHeight;

    // Dashed grid lines with $ labels on the right.
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (final v in [0.0, 15.0, 30.0]) {
      final y = chartHeight - v / maxValue * chartHeight;
      for (double x = 0; x < chartWidth; x += 8) {
        canvas.drawLine(Offset(x, y), Offset(x + 4, y), gridPaint);
      }
      _drawText(canvas, '\$${v.toInt()}', Offset(chartWidth + 8, y - 8));
    }

    // Bars.
    final slot = chartWidth / values.length;
    final barWidth = slot * 0.65;
    final barPaint = Paint()..color = barColor;
    for (var i = 0; i < values.length; i++) {
      if (values[i] <= 0) continue;
      var height = values[i].clamp(0, maxValue) / maxValue * chartHeight;
      if (height < 3) height = 3;
      final rect = Rect.fromLTWH(
        i * slot + (slot - barWidth) / 2,
        chartHeight - height,
        barWidth,
        height,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(2)),
        barPaint,
      );
    }

    // Day labels under the chart, with today highlighted in a circle.
    final days = [1, 5, 10, 15, 20, 25, 30]
        .where((d) => (d - today).abs() > 2)
        .toList()
      ..add(today);
    for (final day in days) {
      final x = (day - 1) * slot + slot / 2;
      final y = chartHeight + 16;
      if (day == today) {
        canvas.drawCircle(Offset(x, y), 13, Paint()..color = barColor);
      }
      _drawText(
        canvas,
        '$day',
        Offset(x, y),
        center: true,
        color: day == today ? Colors.black : labelColor,
        bold: day == today,
      );
    }
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset position, {
    bool center = false,
    Color? color,
    bool bold = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: appFont,
          fontFamilyFallback: appFontFallback,
          color: color ?? labelColor,
          fontSize: 12,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final offset = center
        ? position - Offset(painter.width / 2, painter.height / 2)
        : position;
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _SpendingChartPainter old) =>
      old.values != values || old.today != today || old.barColor != barColor;
}
