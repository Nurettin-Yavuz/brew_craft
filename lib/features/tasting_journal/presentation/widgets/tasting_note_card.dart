import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../models/tasting_note_model.dart';

/// Tek bir kahve tadim kaydini ozetleyen editorial kart.
class TastingNoteCard extends StatelessWidget {
  const TastingNoteCard({
    super.key,
    required this.note,
    required this.onTap,
    this.onToggleFavorite,
  });

  final TastingNoteModel note;
  final VoidCallback onTap;
  final VoidCallback? onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final subtitleParts = <String>[
      if (note.roaster.trim().isNotEmpty) note.roaster.trim(),
      if (note.origin.trim().isNotEmpty) note.origin.trim(),
    ];
    final subtitle = subtitleParts.join(' · ');
    final visibleTags = note.flavorTags.take(3).toList(growable: false);
    final overflowTagCount = note.flavorTags.length - visibleTags.length;

    return SurfaceCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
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
                      note.beanName,
                      style: AppTypography.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.muted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _RatingBadge(rating: note.rating),
              if (onToggleFavorite != null) ...[
                const SizedBox(width: 4),
                IconButton(
                  onPressed: onToggleFavorite,
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(
                    minWidth: 34,
                    minHeight: 34,
                  ),
                  padding: EdgeInsets.zero,
                  tooltip: note.isFavorite
                      ? 'Favorilerden çıkar'
                      : 'Favorilere ekle',
                  icon: Icon(
                    note.isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: 20,
                    color: note.isFavorite
                        ? AppColors.terracotta
                        : AppColors.muted,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _MethodBadge(label: note.methodName),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.calendar_today_rounded,
                    size: 13,
                    color: AppColors.muted,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    formatShortDate(note.brewDate),
                    style: AppTypography.labelMedium.copyWith(
                      letterSpacing: 0.2,
                      fontWeight: FontWeight.w500,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (visibleTags.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final tag in visibleTags) _FlavorTagPill(label: tag),
                if (overflowTagCount > 0)
                  _FlavorTagPill(
                    label: '+$overflowTagCount',
                    isOverflow: true,
                  ),
              ],
            ),
          ],
          if (note.notes.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              note.notes.trim(),
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.roast,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}

class _FlavorTagPill extends StatelessWidget {
  const _FlavorTagPill({
    required this.label,
    this.isOverflow = false,
  });

  final String label;
  final bool isOverflow;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isOverflow
            ? AppColors.terracotta.withValues(alpha: 0.12)
            : AppColors.surfaceSecondary,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isOverflow
              ? AppColors.terracotta.withValues(alpha: 0.25)
              : AppColors.border,
          width: 0.8,
        ),
      ),
      child: Text(
        label,
        style: AppTypography.labelMedium.copyWith(
          fontSize: 11,
          letterSpacing: 0.1,
          fontWeight: FontWeight.w600,
          color: isOverflow ? AppColors.terracotta : AppColors.roast,
        ),
      ),
    );
  }
}

class _RatingBadge extends StatelessWidget {
  const _RatingBadge({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.amber.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.star_rounded,
            size: 16,
            color: AppColors.amber,
          ),
          const SizedBox(width: 3),
          Text(
            rating.toStringAsFixed(1),
            style: AppTypography.bodyMedium.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.espresso,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _MethodBadge extends StatelessWidget {
  const _MethodBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.terracottaSoft,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.local_cafe_rounded,
            size: 13,
            color: AppColors.terracotta,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: AppTypography.labelMedium.copyWith(
              letterSpacing: 0.2,
              color: AppColors.terracotta,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
