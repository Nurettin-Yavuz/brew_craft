import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Haftalık demleme adetlerini gösteren dikey çubuk grafik bileşeni.
class WeeklyBarChart extends StatelessWidget {
  const WeeklyBarChart({
    super.key,
    required this.labels,
    required this.counts,
    this.height = 160,
    this.activeIndex,
  });

  /// Gün etiketleri (örn. `['Pzt', 'Sal', 'Çar', ...]`).
  final List<String> labels;

  /// Her güne karşılık gelen demleme sayısı.
  final List<int> counts;

  /// Grafik yüksekliği.
  final double height;

  /// Vurgulanacak aktif çubuk indeksi. Null ise en yüksek değerli çubuk vurgulanır.
  final int? activeIndex;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: WeeklyBarChartPainter(
            labels: labels,
            counts: counts,
            activeIndex: activeIndex,
          ),
        ),
      ),
    );
  }
}

/// Haftalık çubuk grafiği çizen [CustomPainter].
class WeeklyBarChartPainter extends CustomPainter {
  const WeeklyBarChartPainter({
    required this.labels,
    required this.counts,
    this.activeIndex,
  });

  final List<String> labels;
  final List<int> counts;
  final int? activeIndex;

  static const double _topPadding = 22;
  static const double _bottomPadding = 24;
  static const int _guideLines = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final itemCount = math.min(labels.length, counts.length);
    if (itemCount == 0) return;

    final chartHeight = math.max(
      16.0,
      size.height - _topPadding - _bottomPadding,
    );
    final chartBottom = _topPadding + chartHeight;

    // 1. Yatay hafif kılavuz çizgileri
    final guidePaint = Paint()
      ..color = AppColors.border.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (int i = 0; i <= _guideLines; i++) {
      final y = _topPadding + (chartHeight / _guideLines) * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), guidePaint);
    }

    int maxCount = 0;
    int maxIndex = -1;
    for (int i = 0; i < itemCount; i++) {
      final count = counts[i] < 0 ? 0 : counts[i];
      if (count > maxCount) {
        maxCount = count;
        maxIndex = i;
      }
    }

    final highlightedIndex = activeIndex ?? maxIndex;
    final slotWidth = size.width / itemCount;
    final barWidth = math.min(26.0, slotWidth * 0.52);

    final labelStyle = AppTypography.labelMedium.copyWith(
      fontSize: 10.5,
      letterSpacing: 0.2,
      color: AppColors.muted,
    );
    final activeLabelStyle = labelStyle.copyWith(
      color: AppColors.espresso,
      fontWeight: FontWeight.w700,
    );
    final valueStyle = AppTypography.labelMedium.copyWith(
      fontSize: 10.5,
      letterSpacing: 0,
      color: AppColors.roast,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );

    for (int i = 0; i < itemCount; i++) {
      final count = counts[i] < 0 ? 0 : counts[i];
      final centerX = slotWidth * i + slotWidth / 2;
      final isHighlighted = i == highlightedIndex && count > 0;

      // 2. Çubuk yüksekliği ve yuvarlatılmış üst köşeli çubuk
      final ratio = maxCount > 0 ? count / maxCount : 0.0;
      final barHeight = count > 0 ? math.max(6.0, chartHeight * ratio) : 3.0;
      final barRect = Rect.fromLTWH(
        centerX - barWidth / 2,
        chartBottom - barHeight,
        barWidth,
        barHeight,
      );

      final barRRect = RRect.fromRectAndCorners(
        barRect,
        topLeft: const Radius.circular(8),
        topRight: const Radius.circular(8),
        bottomLeft: const Radius.circular(3),
        bottomRight: const Radius.circular(3),
      );

      final barPaint = Paint()
        ..color = count == 0
            ? AppColors.surfaceSecondary
            : (isHighlighted
                  ? AppColors.terracotta
                  : AppColors.terracotta.withValues(alpha: 0.32))
        ..style = PaintingStyle.fill;

      canvas.drawRRect(barRRect, barPaint);

      // 3. Üst değer rakamı
      if (count > 0) {
        final valuePainter = TextPainter(
          text: TextSpan(
            text: '$count',
            style: isHighlighted
                ? valueStyle.copyWith(
                    color: AppColors.terracotta,
                    fontWeight: FontWeight.w700,
                  )
                : valueStyle,
          ),
          textDirection: TextDirection.ltr,
        )..layout();

        final valueX = centerX - valuePainter.width / 2;
        final valueY = math.max(0.0, barRect.top - valuePainter.height - 4);
        valuePainter.paint(canvas, Offset(valueX, valueY));
      }

      // 4. Alt gün etiketi
      final labelPainter = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: isHighlighted ? activeLabelStyle : labelStyle,
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout(maxWidth: slotWidth);

      final labelX = centerX - labelPainter.width / 2;
      final labelY = chartBottom + 6;
      labelPainter.paint(canvas, Offset(labelX, labelY));
    }
  }

  @override
  bool shouldRepaint(covariant WeeklyBarChartPainter oldDelegate) {
    return oldDelegate.activeIndex != activeIndex ||
        !listEquals(oldDelegate.labels, labels) ||
        !listEquals(oldDelegate.counts, counts);
  }
}
