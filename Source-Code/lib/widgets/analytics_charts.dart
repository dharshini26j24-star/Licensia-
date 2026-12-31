import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../services/analytics_service.dart';

/// Gradient line chart displaying chronological quiz score trends with a 70% pass guideline.
class ScoreTrendLineChart extends StatelessWidget {
  const ScoreTrendLineChart({
    super.key,
    required this.points,
    this.height = 190,
  });

  final List<ScoreTrendPoint> points;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (points.isEmpty) {
      return SizedBox(
        height: 100,
        child: Center(
          child: Text(
            'Complete a quiz to visualize your score improvement trend.',
            style: theme.textTheme.bodyMedium,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: height,
          child: CustomPaint(
            painter: _LineChartPainter(
              points: points,
              lineColor: colors.primary,
              gridColor: colors.outlineVariant,
              textColor: theme.textTheme.bodySmall?.color ?? Colors.black54,
            ),
            child: const SizedBox.expand(),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: points
              .map(
                (p) => Text(
                  '${p.label}\n${p.percentage.round()}%',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class _LineChartPainter extends CustomPainter {
  _LineChartPainter({
    required this.points,
    required this.lineColor,
    required this.gridColor,
    required this.textColor,
  });

  final List<ScoreTrendPoint> points;
  final Color lineColor;
  final Color gridColor;
  final Color textColor;

  @override
  void paint(Canvas canvas, Size size) {
    const topPad = 16.0;
    const bottomPad = 14.0;
    const sidePad = 18.0;
    final chartH = math.max(1.0, size.height - topPad - bottomPad);
    final chartW = math.max(1.0, size.width - sidePad * 2);

    // Grid lines at 0%, 50%, 70% (pass), 100%
    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.5)
      ..strokeWidth = 1;
    for (final pct in [0.0, 50.0, 100.0]) {
      final y = topPad + chartH * (1 - pct / 100.0);
      canvas.drawLine(
        Offset(sidePad, y),
        Offset(size.width - sidePad, y),
        gridPaint,
      );
    }

    // 70% pass benchmark line
    final passY = topPad + chartH * (1 - 0.7);
    final passPaint = Paint()
      ..color = const Color(0xFF16A34A).withValues(alpha: 0.45)
      ..strokeWidth = 1.4;
    canvas.drawLine(
      Offset(sidePad, passY),
      Offset(size.width - sidePad, passY),
      passPaint,
    );

    final coords = <Offset>[];
    for (int i = 0; i < points.length; i++) {
      final x = points.length == 1
          ? size.width / 2
          : sidePad + (chartW * i / (points.length - 1));
      final clampedPct = points[i].percentage.clamp(0.0, 100.0);
      final y = topPad + chartH * (1 - clampedPct / 100.0);
      coords.add(Offset(x, y));
    }

    // Filled gradient area under line
    if (coords.length > 1) {
      final fillPath = Path()..moveTo(coords.first.dx, topPad + chartH);
      for (final c in coords) {
        fillPath.lineTo(c.dx, c.dy);
      }
      fillPath
        ..lineTo(coords.last.dx, topPad + chartH)
        ..close();

      final fillPaint = Paint()
        ..shader = LinearGradient(
          colors: [
            lineColor.withValues(alpha: 0.28),
            lineColor.withValues(alpha: 0.02),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, topPad, size.width, chartH));
      canvas.drawPath(fillPath, fillPaint);

      final linePath = Path()..moveTo(coords.first.dx, coords.first.dy);
      for (int i = 1; i < coords.length; i++) {
        linePath.lineTo(coords[i].dx, coords[i].dy);
      }
      final strokePaint = Paint()
        ..color = lineColor
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(linePath, strokePaint);
    }

    // Data point dots
    final dotFill = Paint()..color = lineColor;
    final dotRing = Paint()..color = Colors.white;
    for (final c in coords) {
      canvas.drawCircle(c, 6.5, dotRing);
      canvas.drawCircle(c, 4.5, dotFill);
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) =>
      oldDelegate.points != points || oldDelegate.lineColor != lineColor;
}

/// Horizontal color-coded bar chart for topic-wise performance.
class TopicBarChart extends StatelessWidget {
  const TopicBarChart({super.key, required this.metrics});

  final List<TopicPerformanceMetric> metrics;

  Color _colorForScore(double pct) {
    if (pct >= 80) return const Color(0xFF16A34A);
    if (pct >= 50) return const Color(0xFF1565C0);
    return const Color(0xFFD97706);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: metrics.map((m) {
        final barColor = _colorForScore(m.percentage);
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      m.topic,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    '${m.percentage.round()}%',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: barColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (m.percentage / 100.0).clamp(0.0, 1.0),
                  minHeight: 10,
                  backgroundColor: barColor.withValues(alpha: 0.14),
                  valueColor: AlwaysStoppedAnimation<Color>(barColor),
                ),
              ),
              const SizedBox(height: 3),
              Text(m.detail, style: theme.textTheme.bodySmall),
            ],
          ),
        );
      }).toList(),
    );
  }
}

/// Visual Pre-Test vs. Post-Test improvement bar chart.
class PrePostComparisonChart extends StatelessWidget {
  const PrePostComparisonChart({
    super.key,
    required this.prePercent,
    required this.postPercent,
    required this.improvementPoints,
  });

  final double? prePercent;
  final double? postPercent;
  final double? improvementPoints;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pre = (prePercent ?? 0).clamp(0.0, 100.0);
    final post = (postPercent ?? 0).clamp(0.0, 100.0);

    return Wrap(
      spacing: 20,
      runSpacing: 16,
      alignment: WrapAlignment.spaceEvenly,
      crossAxisAlignment: WrapCrossAlignment.end,
      children: [
        _VerticalBar(
          label: 'Pre-Test',
          valueLabel: prePercent == null ? '—' : '${pre.round()}%',
          fraction: pre / 100.0,
          color: const Color(0xFF0284C7),
        ),
        _VerticalBar(
          label: 'Post-Test',
          valueLabel: postPercent == null ? '—' : '${post.round()}%',
          fraction: post / 100.0,
          color: const Color(0xFF16A34A),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              (improvementPoints ?? 0) >= 0
                  ? Icons.trending_up_rounded
                  : Icons.trending_down_rounded,
              color: (improvementPoints ?? 0) >= 0
                  ? const Color(0xFF16A34A)
                  : const Color(0xFFDC2626),
              size: 32,
            ),
            const SizedBox(height: 6),
            Text(
              improvementPoints == null
                  ? 'Pending'
                  : '${improvementPoints! >= 0 ? '+' : ''}${improvementPoints!.round()}%',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            Text('Improvement', style: theme.textTheme.bodySmall),
          ],
        ),
      ],
    );
  }
}

class _VerticalBar extends StatelessWidget {
  const _VerticalBar({
    required this.label,
    required this.valueLabel,
    required this.fraction,
    required this.color,
  });

  final String label;
  final String valueLabel;
  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const maxHeight = 120.0;
    final barHeight = math.max(8.0, maxHeight * fraction);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          valueLabel,
          style: theme.textTheme.labelLarge?.copyWith(
            color: color,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: 48,
          height: maxHeight,
          alignment: Alignment.bottomCenter,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            width: 48,
            height: barHeight,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: theme.textTheme.bodySmall),
      ],
    );
  }
}
