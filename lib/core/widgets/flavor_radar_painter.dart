import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Kahve tadım profili için 5 eksenli radar grafiği.
class FlavorRadarChart extends StatelessWidget {
  const FlavorRadarChart({
    super.key,
    required this.values,
    this.size = 220,
    this.accentColor = AppColors.terracotta,
  });

  /// Eksen adı -> 0.0 ile 5.0 arası puan eşlemesi.
  final Map<String, double> values;

  /// Grafik boyutu (kare alan).
  final double size;

  /// Dolgu ve kenar vurgu rengi.
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: FlavorRadarPainter(
            values: values,
            accentColor: accentColor,
          ),
        ),
      ),
    );
  }
}

/// 5 eksenli (veya dinamik eksenli) tadım radar grafiğini çizen [CustomPainter].
class FlavorRadarPainter extends CustomPainter {
  const FlavorRadarPainter({
    required this.values,
    this.accentColor = AppColors.terracotta,
  });

  final Map<String, double> values;
  final Color accentColor;

  static const int _gridLevels = 5;
  static const double _maxScore = 5.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final entries = values.entries.toList(growable: false);
    final axisCount = entries.length;
    if (axisCount < 3) return;

    final center = Offset(size.width / 2, size.height / 2);
    // Eksen etiketlerinin sığması için güvenli kenar boşluğu.
    const labelMargin = 34.0;
    final radius = math.max(
      16.0,
      math.min(size.width, size.height) / 2 - labelMargin,
    );
    const startAngle = -math.pi / 2;
    final angleStep = (2 * math.pi) / axisCount;

    final gridPaint = Paint()
      ..color = AppColors.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // 1. Eşmerkezli 5 seviyeli çokgen ızgara
    for (int level = 1; level <= _gridLevels; level++) {
      final levelRadius = radius * (level / _gridLevels);
      final gridPath = Path();

      for (int i = 0; i < axisCount; i++) {
        final angle = startAngle + i * angleStep;
        final point = Offset(
          center.dx + levelRadius * math.cos(angle),
          center.dy + levelRadius * math.sin(angle),
        );
        if (i == 0) {
          gridPath.moveTo(point.dx, point.dy);
        } else {
          gridPath.lineTo(point.dx, point.dy);
        }
      }
      gridPath.close();
      canvas.drawPath(gridPath, gridPaint);
    }

    // 2. Eksen çizgileri
    final axisPaint = Paint()
      ..color = AppColors.border.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (int i = 0; i < axisCount; i++) {
      final angle = startAngle + i * angleStep;
      final outerPoint = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      canvas.drawLine(center, outerPoint, axisPaint);
    }

    // 3. Değer çokgeni (yarı saydam dolgu + net kenar çizgisi)
    final dataPoints = <Offset>[];
    final valuePath = Path();

    for (int i = 0; i < axisCount; i++) {
      final score = entries[i].value.clamp(0.0, _maxScore);
      final normalized = score / _maxScore;
      final angle = startAngle + i * angleStep;
      final point = Offset(
        center.dx + radius * normalized * math.cos(angle),
        center.dy + radius * normalized * math.sin(angle),
      );
      dataPoints.add(point);
      if (i == 0) {
        valuePath.moveTo(point.dx, point.dy);
      } else {
        valuePath.lineTo(point.dx, point.dy);
      }
    }
    valuePath.close();

    final fillPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.22)
      ..style = PaintingStyle.fill;
    canvas.drawPath(valuePath, fillPaint);

    final strokePaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(valuePath, strokePaint);

    // 4. Köşe noktaları
    final dotFillPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill;
    final dotBorderPaint = Paint()
      ..color = AppColors.surface
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    for (final point in dataPoints) {
      canvas.drawCircle(point, 4, dotFillPaint);
      canvas.drawCircle(point, 4, dotBorderPaint);
    }

    // 5. Taşmayan eksen etiketleri
    final labelStyle = AppTypography.labelMedium.copyWith(
      fontSize: 10.5,
      letterSpacing: 0.2,
      color: AppColors.roast,
    );

    for (int i = 0; i < axisCount; i++) {
      final angle = startAngle + i * angleStep;
      final label = entries[i].key;
      final textPainter = TextPainter(
        text: TextSpan(text: label, style: labelStyle),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: 72);

      final labelRadius = radius + 14;
      final cosA = math.cos(angle);
      final sinA = math.sin(angle);

      double dx = center.dx + labelRadius * cosA;
      double dy = center.dy + labelRadius * sinA;

      if (cosA.abs() < 0.15) {
        dx -= textPainter.width / 2;
      } else if (cosA > 0) {
        // Sağ tarafta sola yasla (dışarı taşmayı azalt)
        dx = dx;
      } else {
        dx -= textPainter.width;
      }

      if (sinA.abs() < 0.15) {
        dy -= textPainter.height / 2;
      } else if (sinA > 0) {
        dy = dy;
      } else {
        dy -= textPainter.height;
      }

      final clampedX = dx
          .clamp(0.0, math.max(0.0, size.width - textPainter.width))
          .toDouble();
      final clampedY = dy
          .clamp(0.0, math.max(0.0, size.height - textPainter.height))
          .toDouble();
      textPainter.paint(canvas, Offset(clampedX, clampedY));
    }
  }

  @override
  bool shouldRepaint(covariant FlavorRadarPainter oldDelegate) {
    return oldDelegate.accentColor != accentColor ||
        !mapEquals(oldDelegate.values, values);
  }
}
