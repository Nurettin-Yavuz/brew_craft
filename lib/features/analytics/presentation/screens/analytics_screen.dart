import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/flavor_radar_painter.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../cubit/analytics_cubit.dart';
import '../../cubit/analytics_state.dart';
import '../../models/analytics_summary_model.dart';
import '../widgets/extraction_compass_card.dart';
import '../widgets/metric_tile.dart';
import '../widgets/origin_distribution_card.dart';
import '../widgets/weekly_activity_card.dart';

/// Demleme alışkanlıkları, haftalık aktivite ve ortalama lezzet profilini sunan
/// analitik ekranı.
class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: BlocBuilder<AnalyticsCubit, AnalyticsState>(
          builder: (context, state) {
            final summary = state.summary;

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DEMLEME ANALİZİ',
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.terracotta,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text('İstatistikler', style: AppTypography.displayLarge),
                  const SizedBox(height: 6),
                  Text(
                    'Tadım kayıtlarından oluşan kişisel kahve profilin ve demleme ritmin.',
                    style: AppTypography.bodyLarge,
                  ),
                  const SizedBox(height: 22),
                  if (summary.totalBrews == 0) ...[
                    const _EmptyAnalyticsCard(),
                    const SizedBox(height: 16),
                    const ExtractionCompassCard(),
                  ] else ...[
                    _KpiGrid(summary: summary),
                    const SizedBox(height: 16),
                    _ConsumptionSummaryCard(summary: summary),
                    const SizedBox(height: 16),
                    WeeklyActivityCard(activities: summary.weeklyActivity),
                    const SizedBox(height: 16),
                    _FlavorProfileCard(summary: summary),
                    const SizedBox(height: 16),
                    OriginDistributionCard(
                      originCounts: summary.originCounts,
                      totalBrews: summary.totalBrews,
                    ),
                    const SizedBox(height: 16),
                    const ExtractionCompassCard(),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.summary});

  final AnalyticsSummaryModel summary;

  @override
  Widget build(BuildContext context) {
    final tiles = <Widget>[
      MetricTile(
        icon: Icons.local_cafe_rounded,
        title: 'Toplam Demleme',
        value: '${summary.totalBrews}',
        subtitle: 'kayıtlı fincan',
        accentColor: AppColors.terracotta,
      ),
      MetricTile(
        icon: Icons.star_rounded,
        title: 'Ortalama Puan',
        value: '${summary.averageRating.toStringAsFixed(1)} / 5',
        subtitle: 'genel memnuniyet',
        accentColor: AppColors.amber,
      ),
      MetricTile(
        icon: Icons.auto_awesome_rounded,
        title: 'Favori Yöntem',
        value: summary.favoriteMethodName,
        subtitle: 'en sık tercih edilen',
        accentColor: AppColors.sage,
      ),
      MetricTile(
        icon: Icons.public_rounded,
        title: 'Menşei Çeşidi',
        value: '${summary.originCounts.length}',
        subtitle: 'farklı köken',
        accentColor: AppColors.espresso,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 720 ? 4 : 2;
        const spacing = 12.0;
        final itemWidth = (width - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: tiles
              .map((tile) => SizedBox(width: itemWidth, child: tile))
              .toList(growable: false),
        );
      },
    );
  }
}

class _ConsumptionSummaryCard extends StatelessWidget {
  const _ConsumptionSummaryCard({required this.summary});

  final AnalyticsSummaryModel summary;

  String _formatGrams(double grams) {
    if (grams == grams.truncateToDouble()) {
      return grams.toInt().toString();
    }
    return grams.toStringAsFixed(1);
  }

  String _formatWater(int waterMl) {
    if (waterMl >= 1000) {
      return '${(waterMl / 1000).toStringAsFixed(2)} L';
    }
    return '$waterMl ml';
  }

  @override
  Widget build(BuildContext context) {
    final items = <({IconData icon, Color color, String label, String value})>[
      (
        icon: Icons.grain_rounded,
        color: AppColors.terracotta,
        label: 'Toplam Çekirdek',
        value: '${_formatGrams(summary.totalCoffeeGrams)} g',
      ),
      (
        icon: Icons.water_drop_rounded,
        color: AppColors.sage,
        label: 'Toplam Su',
        value: _formatWater(summary.totalWaterMl),
      ),
      (
        icon: Icons.bolt_rounded,
        color: AppColors.amber,
        label: 'Tahmini Kafein',
        value: '${summary.estimatedCaffeineMg} mg',
      ),
      (
        icon: Icons.favorite_rounded,
        color: AppColors.danger,
        label: 'Favori Tadım',
        value: '${summary.favoriteCount}',
      ),
    ];

    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TÜKETİM ÖZETİ',
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.terracotta,
            ),
          ),
          const SizedBox(height: 4),
          Text('Kümülatif Kahve Hacmi', style: AppTypography.titleLarge),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 600 ? 4 : 2;
              const spacing = 10.0;
              final itemWidth =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: items
                    .map((item) {
                      return Container(
                        width: itemWidth,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceSecondary,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.border,
                            width: 0.7,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                Icon(item.icon, size: 15, color: item.color),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    item.label,
                                    style: AppTypography.bodyMedium.copyWith(
                                      fontSize: 12,
                                      color: AppColors.muted,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                item.value,
                                style: AppTypography.titleLarge.copyWith(
                                  fontFeatures: const <FontFeature>[
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                                maxLines: 1,
                              ),
                            ),
                          ],
                        ),
                      );
                    })
                    .toList(growable: false),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _FlavorProfileCard extends StatelessWidget {
  const _FlavorProfileCard({required this.summary});

  final AnalyticsSummaryModel summary;

  @override
  Widget build(BuildContext context) {
    final flavorMap = summary.averageFlavorProfile.toMap();

    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'DUYUSAL PROFİL',
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.terracotta,
            ),
          ),
          const SizedBox(height: 4),
          Text('Ortalama Lezzet Dengesi', style: AppTypography.titleLarge),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final chartSize = math
                  .min(240.0, constraints.maxWidth)
                  .clamp(180.0, 240.0);

              return Center(
                child: FlavorRadarChart(values: flavorMap, size: chartSize),
              );
            },
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: flavorMap.entries
                .map((entry) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSecondary,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border, width: 0.7),
                    ),
                    child: Text(
                      '${entry.key}: ${entry.value.toStringAsFixed(1)}',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.espresso,
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                  );
                })
                .toList(growable: false),
          ),
        ],
      ),
    );
  }
}

class _EmptyAnalyticsCard extends StatelessWidget {
  const _EmptyAnalyticsCard();

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: AppColors.terracottaSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.insights_rounded,
              size: 26,
              color: AppColors.terracotta,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Henüz analiz edilecek kayıt yok',
            style: AppTypography.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Tadım Günlüğü sekmesinden ilk kahve notunu eklediğinde haftalık '
            'ritmin, favori yöntemin ve lezzet profilin burada otomatik oluşur.',
            style: AppTypography.bodyMedium.copyWith(color: AppColors.muted),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
