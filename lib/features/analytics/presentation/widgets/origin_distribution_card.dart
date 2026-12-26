import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surface_card.dart';

/// Çekirdek menşei/ülke dağılımını yatay ilerleme çubuklarıyla gösteren kart.
class OriginDistributionCard extends StatelessWidget {
  const OriginDistributionCard({
    super.key,
    required this.originCounts,
    required this.totalBrews,
  });

  final Map<String, int> originCounts;
  final int totalBrews;

  @override
  Widget build(BuildContext context) {
    final entries = originCounts.entries.toList(growable: false);

    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'MENŞEİ DAĞILIMI',
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.terracotta,
            ),
          ),
          const SizedBox(height: 4),
          Text('Tercih Edilen Kökenler', style: AppTypography.titleLarge),
          const SizedBox(height: 16),
          if (entries.isEmpty || totalBrews <= 0)
            Text(
              'Henüz menşei kaydı bulunmuyor.',
              style: AppTypography.bodyMedium.copyWith(color: AppColors.muted),
            )
          else
            Column(
              children: List<Widget>.generate(entries.length, (index) {
                final entry = entries[index];
                final fraction = (entry.value / totalBrews).clamp(0.0, 1.0);
                final percent = (fraction * 100).round();
                final isTop = index == 0;

                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index == entries.length - 1 ? 0 : 14,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              entry.key,
                              style: AppTypography.titleMedium.copyWith(
                                fontSize: 14.5,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${entry.value} demleme (%$percent)',
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 12.5,
                              color: isTop
                                  ? AppColors.terracotta
                                  : AppColors.muted,
                              fontWeight: isTop
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              fontFeatures: const <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: fraction,
                          minHeight: 7,
                          backgroundColor: AppColors.surfaceSecondary,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isTop
                                ? AppColors.terracotta
                                : AppColors.terracotta.withValues(alpha: 0.45),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
        ],
      ),
    );
  }
}
