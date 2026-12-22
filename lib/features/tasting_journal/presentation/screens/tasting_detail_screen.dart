import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/flavor_radar_painter.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../cubit/tasting_journal_cubit.dart';
import '../../cubit/tasting_journal_state.dart';
import '../../models/tasting_note_model.dart';
import 'tasting_editor_screen.dart';

/// Tek bir tadim kaydinin canli detay ve lezzet profili ekrani.
class TastingDetailScreen extends StatelessWidget {
  const TastingDetailScreen({
    super.key,
    required this.noteId,
  });

  final String noteId;

  TastingNoteModel? _findNote(List<TastingNoteModel> notes) {
    for (final note in notes) {
      if (note.id == noteId) {
        return note;
      }
    }
    return null;
  }

  Future<void> _confirmDelete(
    BuildContext context,
    TastingNoteModel note,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Tadım Kaydını Sil',
            style: AppTypography.titleLarge,
          ),
          content: Text(
            '"${note.beanName}" kaydını günlüğünüzden kalıcı olarak silmek '
            'istediğinize emin misiniz?',
            style: AppTypography.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(
                'Vazgeç',
                style: AppTypography.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.roast,
                ),
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.danger,
                foregroundColor: AppColors.surface,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Sil'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    await context.read<TastingJournalCubit>().deleteNote(note.id);
    if (!context.mounted) return;
    Navigator.of(context).pop();
  }

  void _openEditor(BuildContext context, TastingNoteModel note) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TastingEditorScreen(initialNote: note),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TastingJournalCubit, TastingJournalState>(
      builder: (context, state) {
        final note = _findNote(state.notes);
        if (note == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Tadım Detayı')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.local_cafe_rounded,
                      size: 44,
                      color: AppColors.muted,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Tadım kaydı bulunamadı',
                      style: AppTypography.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Bu kayıt silinmiş veya artık mevcut değil.',
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.muted,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final ratio = note.coffeeGrams > 0
            ? note.waterMl / note.coffeeGrams
            : 0.0;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Tadım Detayı'),
            actions: [
              IconButton(
                icon: Icon(
                  note.isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: note.isFavorite
                      ? AppColors.terracotta
                      : AppColors.muted,
                ),
                tooltip: note.isFavorite
                    ? 'Favorilerden çıkar'
                    : 'Favorilere ekle',
                onPressed: () {
                  context.read<TastingJournalCubit>().toggleFavorite(note.id);
                },
              ),
              IconButton(
                icon: const Icon(Icons.edit_rounded),
                tooltip: 'Düzenle',
                onPressed: () => _openEditor(context, note),
              ),
              IconButton(
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.danger,
                ),
                tooltip: 'Sil',
                onPressed: () => _confirmDelete(context, note),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SurfaceCard(
                    padding: const EdgeInsets.all(20),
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
                                    style: AppTypography.headlineMedium,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${note.roaster} · ${note.origin}',
                                    style: AppTypography.bodyLarge.copyWith(
                                      color: AppColors.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.amber.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 20,
                                    color: AppColors.amber,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    note.rating.toStringAsFixed(1),
                                    style: AppTypography.titleMedium.copyWith(
                                      fontFeatures: const <FontFeature>[
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        const Divider(height: 1),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            _RecipeMetric(
                              icon: Icons.local_cafe_rounded,
                              label: 'YÖNTEM',
                              value: note.methodName,
                            ),
                            _RecipeMetric(
                              icon: Icons.scale_rounded,
                              label: 'KAHVE',
                              value: '${_formatMetric(note.coffeeGrams)} g',
                            ),
                            _RecipeMetric(
                              icon: Icons.water_drop_rounded,
                              label: 'SU',
                              value: '${_formatMetric(note.waterMl)} ml',
                            ),
                            if (ratio > 0)
                              _RecipeMetric(
                                icon: Icons.tune_rounded,
                                label: 'ORAN',
                                value: formatRatio(ratio),
                              ),
                            _RecipeMetric(
                              icon: Icons.calendar_today_rounded,
                              label: 'TARİH',
                              value: formatShortDate(note.brewDate),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SurfaceCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'LEZZET PROFİLİ',
                          style: AppTypography.labelMedium,
                        ),
                        const SizedBox(height: 12),
                        Center(
                          child: FlavorRadarChart(
                            values: note.flavorProfile.toMap(),
                            size: 230,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: note.flavorProfile
                              .toMap()
                              .entries
                              .map(
                                (entry) => Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceSecondary,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '${entry.key}: ${entry.value.toStringAsFixed(1)}',
                                    style: AppTypography.bodyMedium.copyWith(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.espresso,
                                    ),
                                  ),
                                ),
                              )
                              .toList(growable: false),
                        ),
                      ],
                    ),
                  ),
                  if (note.flavorTags.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    SurfaceCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'TAT NOTALARI',
                            style: AppTypography.labelMedium,
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: note.flavorTags
                                .map(
                                  (tag) => Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.terracotta.withValues(
                                        alpha: 0.1,
                                      ),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: AppColors.terracotta.withValues(
                                          alpha: 0.25,
                                        ),
                                        width: 0.8,
                                      ),
                                    ),
                                    child: Text(
                                      tag,
                                      style: AppTypography.bodyMedium.copyWith(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.terracotta,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(growable: false),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  SurfaceCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'TADIM NOTLARI',
                          style: AppTypography.labelMedium,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          note.notes.trim().isNotEmpty
                              ? note.notes.trim()
                              : 'Bu demleme için henüz duyusal not eklenmedi.',
                          style: AppTypography.bodyLarge.copyWith(
                            color: note.notes.trim().isNotEmpty
                                ? AppColors.roast
                                : AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _formatMetric(double value) {
    if (value == value.truncateToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(1);
  }
}

class _RecipeMetric extends StatelessWidget {
  const _RecipeMetric({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceSecondary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.terracotta),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppTypography.labelMedium.copyWith(fontSize: 10),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppTypography.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.espresso,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
