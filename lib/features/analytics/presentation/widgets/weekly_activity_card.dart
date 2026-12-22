import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../../../core/widgets/weekly_bar_chart_painter.dart';
import '../../models/analytics_summary_model.dart';

/// [WeeklyBarChart] kullanarak son 7 günlük demleme aktivitesini sunan kart.
class WeeklyActivityCard extends StatelessWidget {
  const WeeklyActivityCard({
    super.key,
    required this.activities,
  });

  final List<DailyActivity> activities;

  @override
  Widget build(BuildContext context) {
    final labels = activities.map((a) => a.label).toList(growable: false);
    final counts = activities.map((a) => a.count).toList(growable: false);
    final weeklyTotal = counts.fold<int>(0, (sum, count) => sum + count);

    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SON 7 GÜN',
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.terracotta,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Haftalık Demleme Aktivitesi',
                      style: AppTypography.titleLarge,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSecondary,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.border, width: 0.7),
                ),
                child: Text(
                  '$weeklyTotal fincan',
                  style: AppTypography.labelMedium.copyWith(
                    letterSpacing: 0.3,
                    color: AppColors.espresso,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (activities.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'Son 7 güne ait demleme aktivitesi bulunmuyor.',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.muted,
                  ),
                ),
              ),
            )
          else
            WeeklyBarChart(
              labels: labels,
              counts: counts,
              height: 168,
            ),
        ],
      ),
    );
  }
}
