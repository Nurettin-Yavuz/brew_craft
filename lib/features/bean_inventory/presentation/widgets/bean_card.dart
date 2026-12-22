import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../models/coffee_bean_model.dart';

/// Çekirdek kilerindeki tek bir kahve paketini, tazelik durumunu ve kalan
/// stok ilerlemesini gösteren dokunsal kart.
class BeanCard extends StatelessWidget {
  const BeanCard({
    super.key,
    required this.bean,
    this.onQuickConsume,
    this.onEdit,
    this.onDelete,
  });

  final CoffeeBeanModel bean;
  final VoidCallback? onQuickConsume;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  Color _freshnessColor(FreshnessStatus status) => switch (status) {
    FreshnessStatus.resting => AppColors.amber,
    FreshnessStatus.peak => AppColors.sage,
    FreshnessStatus.mature => AppColors.roast,
    FreshnessStatus.stale => AppColors.danger,
  };

  String _formatGrams(double grams) {
    if (grams == grams.truncateToDouble()) {
      return grams.toInt().toString();
    }
    return grams.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    final freshnessColor = _freshnessColor(bean.freshnessStatus);
    final subtitleParts = <String>[
      if (bean.roaster.trim().isNotEmpty) bean.roaster.trim(),
      if (bean.origin.trim().isNotEmpty) bean.origin.trim(),
    ];

    final progressColor = bean.isDepleted
        ? AppColors.danger
        : bean.isLowStock
        ? AppColors.amber
        : AppColors.terracotta;

    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _MetaPill(label: bean.roastLevel.label),
                  _MetaPill(label: bean.processMethod.label),
                ],
              ),
              _FreshnessBadge(
                label: bean.freshnessStatus.label,
                daysSinceRoast: bean.daysSinceRoast,
                color: freshnessColor,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            bean.name,
            style: AppTypography.titleLarge,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (subtitleParts.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              subtitleParts.join(' · '),
              style: AppTypography.bodyMedium.copyWith(color: AppColors.muted),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${_formatGrams(bean.remainingGrams)} g',
                        style: AppTypography.titleMedium.copyWith(
                          color: bean.isDepleted
                              ? AppColors.muted
                              : AppColors.espresso,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                      TextSpan(
                        text: ' / ${_formatGrams(bean.totalGrams)} g',
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.muted,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (bean.isDepleted)
                const _StatusBadge(
                  label: 'Tükendi',
                  color: AppColors.danger,
                  icon: Icons.block_rounded,
                )
              else if (bean.isLowStock)
                const _StatusBadge(
                  label: 'Azalıyor',
                  color: AppColors.amber,
                  icon: Icons.warning_amber_rounded,
                ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: bean.remainingFraction,
              minHeight: 7,
              backgroundColor: AppColors.surfaceSecondary,
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
            ),
          ),
          if (bean.tastingNotes.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: bean.tastingNotes
                  .map((note) => _TastingTagChip(label: note))
                  .toList(growable: false),
            ),
          ],
          const SizedBox(height: 14),
          Divider(
            height: 1,
            thickness: 0.7,
            color: AppColors.border.withValues(alpha: 0.9),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _ActionButton(
                  icon: Icons.local_cafe_rounded,
                  label: '-15g Kullan',
                  color: bean.isDepleted
                      ? AppColors.muted
                      : AppColors.terracotta,
                  backgroundColor: bean.isDepleted
                      ? AppColors.surfaceSecondary
                      : AppColors.terracottaSoft,
                  onTap: bean.isDepleted ? null : onQuickConsume,
                ),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _ActionButton(
                      icon: Icons.edit_rounded,
                      label: 'Düzenle',
                      color: AppColors.roast,
                      backgroundColor: AppColors.surfaceSecondary,
                      onTap: onEdit,
                    ),
                    _ActionButton(
                      icon: Icons.delete_outline_rounded,
                      label: 'Sil',
                      color: AppColors.danger,
                      backgroundColor: AppColors.danger.withValues(alpha: 0.08),
                      onTap: onDelete,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceSecondary,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border, width: 0.7),
      ),
      child: Text(
        label,
        style: AppTypography.bodyMedium.copyWith(
          fontSize: 11.5,
          fontWeight: FontWeight.w500,
          color: AppColors.roast,
        ),
      ),
    );
  }
}

class _FreshnessBadge extends StatelessWidget {
  const _FreshnessBadge({
    required this.label,
    required this.daysSinceRoast,
    required this.color,
  });

  final String label;
  final int daysSinceRoast;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: color.withValues(alpha: 0.35),
          width: 0.7,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '$label · $daysSinceRoast gün',
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: color,
              fontFeatures: const <FontFeature>[
                FontFeature.tabularFigures(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.label,
    required this.color,
    required this.icon,
  });

  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 0.7,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _TastingTagChip extends StatelessWidget {
  const _TastingTagChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border, width: 0.7),
      ),
      child: Text(
        label,
        style: AppTypography.bodyMedium.copyWith(
          fontSize: 11.5,
          color: AppColors.roast,
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.backgroundColor,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color backgroundColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: color),
              const SizedBox(width: 5),
              Text(
                label,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
