import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/health.dart';
import 'design.dart';

class HealthTrendChart extends StatefulWidget {
  const HealthTrendChart({
    super.key,
    required this.points,
    required this.primaryColor,
    required this.primaryLabel,
    this.secondaryColor,
    this.secondaryLabel,
    required this.unit,
  });

  final List<ChartPoint> points;
  final Color primaryColor;
  final String primaryLabel;
  final Color? secondaryColor;
  final String? secondaryLabel;
  final String unit;

  @override
  State<HealthTrendChart> createState() => _HealthTrendChartState();
}

class _HealthTrendChartState extends State<HealthTrendChart> {
  int? selected;

  void _selectAt(double dx, double width) {
    if (widget.points.isEmpty) return;
    const leftPad = 36.0;
    const rightPad = 12.0;
    final usable = width - leftPad - rightPad;
    if (usable <= 0) return;
    if (widget.points.length == 1) {
      setState(() => selected = 0);
      return;
    }
    final ratio = ((dx - leftPad) / usable).clamp(0.0, 1.0);
    final idx = (ratio * (widget.points.length - 1)).round();
    setState(() => selected = idx);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.points.isEmpty) return const SizedBox.shrink();
    final safeIdx =
        selected != null && selected! < widget.points.length ? selected : null;
    final active = safeIdx == null ? null : widget.points[safeIdx];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(spacing: 14, runSpacing: 6, children: [
          _LegendDot(widget.primaryColor, widget.primaryLabel),
          if (widget.secondaryColor != null && widget.secondaryLabel != null)
            _LegendDot(widget.secondaryColor!, widget.secondaryLabel!),
          Text(widget.unit,
              style: TextStyle(color: context.textMuted, fontSize: 12)),
        ]),
        const SizedBox(height: 8),
        AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 180),
          child: active == null
              ? const SizedBox.shrink()
              : Container(
                  key: ValueKey(active.detail),
                  margin: const EdgeInsets.only(bottom: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: context.softBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: context.cardBorder),
                  ),
                  child: Text(
                    active.detail,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: context.textPrimary),
                  ),
                ),
        ),
        LayoutBuilder(
          builder: (context, constraints) => GestureDetector(
            onTapDown: (d) =>
                _selectAt(d.localPosition.dx, constraints.maxWidth),
            onHorizontalDragUpdate: (d) =>
                _selectAt(d.localPosition.dx, constraints.maxWidth),
            child: TweenAnimationBuilder<double>(
              key: ValueKey((widget.primaryLabel, widget.unit, widget.points.length)),
              tween: Tween(begin: 0, end: 1),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 420),
              curve: Curves.easeOutCubic,
              builder: (_, progress, __) => SizedBox(
                height: 180,
                width: double.infinity,
                  child: CustomPaint(
                    painter: _TrendPainter(
                      points: widget.points,
                      primaryColor: widget.primaryColor,
                      secondaryColor: widget.secondaryColor,
                      selectedIndex: safeIdx,
                      progress: progress,
                      gridColor: context.cardBorder,
                      labelColor: context.textMuted,
                    ),
                  ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot(this.color, this.label);
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(label,
              style: TextStyle(
                  fontSize: 12,
                  color: context.textPrimary,
                  fontWeight: FontWeight.w600)),
        ],
      );
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({
    required this.points,
    required this.primaryColor,
    this.secondaryColor,
    this.selectedIndex,
    this.progress = 1,
    required this.gridColor,
    required this.labelColor,
  });

  final List<ChartPoint> points;
  final Color primaryColor;
  final Color? secondaryColor;
  final int? selectedIndex;
  final double progress;
  final Color gridColor;
  final Color labelColor;

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 36.0;
    const rightPad = 12.0;
    const topPad = 10.0;
    const bottomPad = 26.0;
    final w = size.width - leftPad - rightPad;
    final h = size.height - topPad - bottomPad;
    if (w <= 0 || h <= 0) return;

    var minVal = double.infinity;
    var maxVal = double.negativeInfinity;
    for (final p in points) {
      minVal = math.min(minVal, p.primary);
      maxVal = math.max(maxVal, p.primary);
      if (p.secondary != null) {
        minVal = math.min(minVal, p.secondary!);
        maxVal = math.max(maxVal, p.secondary!);
      }
    }
    if (minVal == maxVal) {
      minVal -= 10;
      maxVal += 10;
    }
    final pad = (maxVal - minVal) * 0.14;
    minVal = math.max(0, minVal - pad);
    maxVal = maxVal + pad;
    final range = maxVal - minVal;

    double xFor(int i) => points.length == 1
        ? leftPad + w / 2
        : leftPad + w * i / (points.length - 1);
    double yFor(double v) => topPad + h - ((v - minVal) / range) * h;

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    final labelStyle = TextStyle(color: labelColor, fontSize: 10);

    for (var i = 0; i <= 3; i++) {
      final frac = i / 3;
      final val = minVal + range * frac;
      final y = yFor(val);
      canvas.drawLine(Offset(leftPad, y), Offset(leftPad + w, y), gridPaint);
      final tp = TextPainter(
        text: TextSpan(text: val.round().toString(), style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: leftPad - 4);
      tp.paint(canvas, Offset(leftPad - tp.width - 5, y - tp.height / 2));
    }

    if (selectedIndex != null) {
      final sx = xFor(selectedIndex!);
      canvas.drawLine(
        Offset(sx, topPad),
        Offset(sx, topPad + h),
        Paint()
          ..color = const Color(0xffb5d3cc)
          ..strokeWidth = 1.5,
      );
    }

    void drawSeries(List<double?> values, Color color) {
      final path = Path();
      var started = false;
      for (var i = 0; i < values.length; i++) {
        final v = values[i];
        if (v == null) continue;
        final pt = Offset(xFor(i), yFor(v));
        if (!started) {
          path.moveTo(pt.dx, pt.dy);
          started = true;
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      for (var i = 0; i < values.length; i++) {
        final v = values[i];
        if (v == null) continue;
        final isSel = selectedIndex == i;
        final pt = Offset(xFor(i), yFor(v));
        canvas.drawCircle(
          pt,
          isSel ? 6 : 4,
          Paint()..color = isSel ? Colors.white : color,
        );
        if (isSel) {
          canvas.drawCircle(
            pt,
            6,
            Paint()
              ..color = color
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.5,
          );
        }
      }
    }

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(
      0,
      0,
      leftPad + (w + rightPad) * progress.clamp(0.0, 1.0),
      size.height,
    ));
    drawSeries([for (final p in points) p.primary], primaryColor);
    if (secondaryColor != null) {
      drawSeries([for (final p in points) p.secondary], secondaryColor!);
    }
    canvas.restore();

    // X-axis labels (show up to 5 evenly spaced labels so they never collide)
    final step = points.length <= 5 ? 1 : (points.length / 4).ceil();
    for (var i = 0; i < points.length; i++) {
      if (i % step != 0 && i != points.length - 1) continue;
      final tp = TextPainter(
        text: TextSpan(text: points[i].label, style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      final x = (xFor(i) - tp.width / 2).clamp(0.0, size.width - tp.width);
      tp.paint(canvas, Offset(x, topPad + h + 7));
    }
  }

  @override
  bool shouldRepaint(covariant _TrendPainter oldDelegate) =>
      oldDelegate.points != points ||
      oldDelegate.selectedIndex != selectedIndex ||
      oldDelegate.progress != progress ||
      oldDelegate.primaryColor != primaryColor ||
      oldDelegate.secondaryColor != secondaryColor;
}
