import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Demleme ilerlemesini adım çentikleri ve yumuşak uçlu halka ile gösteren widget.
class BrewRingWidget extends StatelessWidget {
  const BrewRingWidget({
    super.key,
    required this.progress,
    required this.stepFractions,
    required this.activeStepIndex,
    required this.child,
    this.size = 240,
  });

  /// 0.0 ile 1.0 arasında toplam ilerleme oranı.
  final double progress;

  /// Her demleme adımının toplam süre içindeki oranı (örn. `[0.2, 0.3, 0.5]`).
  final List<double> stepFractions;

  /// Şu an aktif olan adımın indeksi.
  final int activeStepIndex;

  /// Halkanın ortasında gösterilecek içerik (örn. süre sayacı).
  final Widget child;

  /// Halkanın genişlik ve yükseklik ölçüsü.
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: BrewRingPainter(
            progress: progress,
            stepFractions: stepFractions,
            activeStepIndex: activeStepIndex,
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}

/// Demleme halkasını çizen [CustomPainter].
class BrewRingPainter extends CustomPainter {
  const BrewRingPainter({
    required this.progress,
    required this.stepFractions,
    required this.activeStepIndex,
  });

  final double progress;
  final List<double> stepFractions;
  final int activeStepIndex;

  static const double _strokeWidth = 12;
  static const double _startAngle = -math.pi / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - _strokeWidth - 12) / 2;
    if (radius <= 0) return;

    final rect = Rect.fromCircle(center: center, radius: radius);
    final clampedProgress = progress.clamp(0.0, 1.0);

    // 1. Arka halka (sıcak taş tonu)
    final trackPaint = Paint()
      ..color = AppColors.surfaceSecondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    // 2. İnce dış/iç kenar tanımlayıcı halka
    final borderPaint = Paint()
      ..color = AppColors.border.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    canvas.drawCircle(center, radius + _strokeWidth / 2, borderPaint);

    // 3. Adım ayırıcı çentikler
    if (stepFractions.isNotEmpty) {
      final totalFraction = stepFractions.fold<double>(
        0,
        (sum, item) => sum + (item > 0 ? item : 0),
      );

      if (totalFraction > 0) {
        double accumulated = 0;
        for (int i = 0; i < stepFractions.length; i++) {
          final fraction = stepFractions[i];
          if (fraction <= 0) continue;

          if (i > 0) {
            final angle =
                _startAngle + (accumulated / totalFraction) * 2 * math.pi;
            final isActiveBoundary = i == activeStepIndex;
            final tickPaint = Paint()
              ..color = isActiveBoundary
                  ? AppColors.terracotta.withValues(alpha: 0.85)
                  : AppColors.background
              ..style = PaintingStyle.stroke
              ..strokeWidth = isActiveBoundary ? 2.5 : 2.0
              ..strokeCap = StrokeCap.round;

            final inner = Offset(
              center.dx + (radius - _strokeWidth * 0.65) * math.cos(angle),
              center.dy + (radius - _strokeWidth * 0.65) * math.sin(angle),
            );
            final outer = Offset(
              center.dx + (radius + _strokeWidth * 0.65) * math.cos(angle),
              center.dy + (radius + _strokeWidth * 0.65) * math.sin(angle),
            );
            canvas.drawLine(inner, outer, tickPaint);
          }

          accumulated += fraction;
        }
      }
    }

    // 4. Yumuşak yuvarlatılmış uçlu Terracotta ilerleme yayı
    if (clampedProgress > 0) {
      final sweepAngle = clampedProgress * 2 * math.pi;

      final progressPaint = Paint()
        ..color = AppColors.terracotta
        ..style = PaintingStyle.stroke
        ..strokeWidth = _strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(rect, _startAngle, sweepAngle, false, progressPaint);

      // 5. Parlak uç noktası (indicator dot)
      final endAngle = _startAngle + sweepAngle;
      final tipCenter = Offset(
        center.dx + radius * math.cos(endAngle),
        center.dy + radius * math.sin(endAngle),
      );

      final haloPaint = Paint()
        ..color = AppColors.terracotta.withValues(alpha: 0.22)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(tipCenter, _strokeWidth * 0.85, haloPaint);

      final dotPaint = Paint()
        ..color = AppColors.surface
        ..style = PaintingStyle.fill;
      canvas.drawCircle(tipCenter, _strokeWidth * 0.34, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant BrewRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeStepIndex != activeStepIndex ||
        !listEquals(oldDelegate.stepFractions, stepFractions);
  }
}
