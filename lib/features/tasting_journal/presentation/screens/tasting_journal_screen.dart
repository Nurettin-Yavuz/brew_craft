import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../cubit/tasting_journal_cubit.dart';
import '../../cubit/tasting_journal_state.dart';
import '../../models/tasting_note_model.dart';
import '../widgets/method_filter_bar.dart';
import '../widgets/tasting_note_card.dart';
import 'tasting_detail_screen.dart';
import 'tasting_editor_screen.dart';

/// Nitelikli kahve tadim gunlugu ana ekrani.
class TastingJournalScreen extends StatefulWidget {
  const TastingJournalScreen({super.key});

  @override
  State<TastingJournalScreen> createState() => _TastingJournalScreenState();
}

class _TastingJournalScreenState extends State<TastingJournalScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    final initialQuery = context.read<TastingJournalCubit>().state.searchQuery;
    _searchController = TextEditingController(text: initialQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openNewTasting() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const TastingEditorScreen()),
    );
  }

  void _openDetail(TastingNoteModel note) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TastingDetailScreen(noteId: note.id),
      ),
    );
  }

  void _clearFilters() {
    _searchController.clear();
    final cubit = context.read<TastingJournalCubit>();
    cubit.updateSearchQuery('');
    cubit.selectMethodFilter(null);
    if (cubit.state.favoritesOnly) {
      cubit.toggleFavoritesOnly();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'tasting_journal_fab',
        onPressed: _openNewTasting,
        backgroundColor: AppColors.terracotta,
        foregroundColor: AppColors.surface,
        elevation: 2,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Yeni Tadım'),
      ),
      body: SafeArea(
        child: BlocBuilder<TastingJournalCubit, TastingJournalState>(
          builder: (context, state) {
            final filteredNotes = state.filteredNotes;
            final hasActiveFilter =
                state.searchQuery.trim().isNotEmpty ||
                state.favoritesOnly ||
                (state.selectedMethodId != null &&
                    state.selectedMethodId?.isNotEmpty == true);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'KAHVE ARŞİVİ',
                        style: AppTypography.labelMedium,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          const Expanded(
                            child: Text(
                              'Tadım Günlüğü',
                              style: AppTypography.displayLarge,
                            ),
                          ),
                          Text(
                            '${state.notes.length} kayıt',
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.muted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _searchController,
                        onChanged: (value) {
                          context.read<TastingJournalCubit>().updateSearchQuery(
                            value,
                          );
                        },
                        decoration: InputDecoration(
                          hintText: 'Çekirdek, kavurucu veya menşei ara...',
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: AppColors.muted,
                          ),
                          suffixIcon: state.searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    color: AppColors.muted,
                                  ),
                                  tooltip: 'Aramayı temizle',
                                  onPressed: () {
                                    _searchController.clear();
                                    context
                                        .read<TastingJournalCubit>()
                                        .updateSearchQuery('');
                                  },
                                )
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
                MethodFilterBar(
                  selectedMethodId: state.selectedMethodId,
                  onSelected: (methodId) {
                    context.read<TastingJournalCubit>().selectMethodFilter(
                      methodId,
                    );
                  },
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                  child: Row(
                    children: [
                      FilterChip(
                        selected: state.favoritesOnly,
                        showCheckmark: false,
                        avatar: Icon(
                          state.favoritesOnly
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 16,
                          color: state.favoritesOnly
                              ? AppColors.terracotta
                              : AppColors.muted,
                        ),
                        label: const Text('Favoriler'),
                        onSelected: (_) {
                          context
                              .read<TastingJournalCubit>()
                              .toggleFavoritesOnly();
                        },
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: PopupMenuButton<JournalSortOption>(
                            initialValue: state.sortOption,
                            tooltip: 'Sırala',
                            onSelected: (option) {
                              context.read<TastingJournalCubit>().setSortOption(
                                option,
                              );
                            },
                            itemBuilder: (context) => JournalSortOption.values
                                .map(
                                  (option) => PopupMenuItem<JournalSortOption>(
                                    value: option,
                                    child: Row(
                                      children: [
                                        Icon(
                                          option == state.sortOption
                                              ? Icons.check_rounded
                                              : Icons.sort_rounded,
                                          size: 18,
                                          color: option == state.sortOption
                                              ? AppColors.terracotta
                                              : AppColors.muted,
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          option.label,
                                          style: AppTypography.bodyMedium
                                              .copyWith(
                                                fontWeight:
                                                    option == state.sortOption
                                                    ? FontWeight.w600
                                                    : FontWeight.w400,
                                                color:
                                                    option == state.sortOption
                                                    ? AppColors.terracotta
                                                    : AppColors.espresso,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                                .toList(growable: false),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: AppColors.border,
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.sort_rounded,
                                    size: 16,
                                    color: AppColors.roast,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      state.sortOption.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.bodyMedium.copyWith(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.espresso,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  const Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    size: 18,
                                    color: AppColors.muted,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: switch (state.status) {
                    JournalStatus.initial ||
                    JournalStatus.loading => const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.terracotta,
                      ),
                    ),
                    JournalStatus.error => _JournalErrorView(
                      message:
                          state.errorMessage ??
                          'Tadım kayıtları yüklenirken bir hata oluştu.',
                      onRetry: () =>
                          context.read<TastingJournalCubit>().loadNotes(),
                    ),
                    JournalStatus.loaded when filteredNotes.isEmpty =>
                      _JournalEmptyView(
                        hasActiveFilter: hasActiveFilter,
                        onClearFilters: _clearFilters,
                        onAddFirst: _openNewTasting,
                      ),
                    JournalStatus.loaded => ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
                      itemCount: filteredNotes.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final note = filteredNotes[index];
                        return TastingNoteCard(
                          note: note,
                          onTap: () => _openDetail(note),
                          onToggleFavorite: () {
                            context.read<TastingJournalCubit>().toggleFavorite(
                              note.id,
                            );
                          },
                        );
                      },
                    ),
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _JournalEmptyView extends StatelessWidget {
  const _JournalEmptyView({
    required this.hasActiveFilter,
    required this.onClearFilters,
    required this.onAddFirst,
  });

  final bool hasActiveFilter;
  final VoidCallback onClearFilters;
  final VoidCallback onAddFirst;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: AppColors.surfaceSecondary,
                shape: BoxShape.circle,
              ),
              child: Icon(
                hasActiveFilter
                    ? Icons.search_off_rounded
                    : Icons.menu_book_rounded,
                size: 30,
                color: AppColors.terracotta,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              hasActiveFilter
                  ? 'Eşleşen tadım kaydı yok'
                  : 'Henüz tadım kaydı eklenmedi',
              style: AppTypography.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              hasActiveFilter
                  ? 'Farklı bir arama kelimesi deneyin veya aktif demleme '
                        'filtresini temizleyin.'
                  : 'İlk nitelikli kahve demlemenizi kaydederek kişisel '
                        'lezzet arşivinizi oluşturmaya başlayın.',
              style: AppTypography.bodyMedium.copyWith(color: AppColors.muted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            if (hasActiveFilter)
              OutlinedButton.icon(
                onPressed: onClearFilters,
                icon: const Icon(Icons.filter_alt_off_rounded),
                label: const Text('Filtreleri Temizle'),
              )
            else
              FilledButton.icon(
                onPressed: onAddFirst,
                icon: const Icon(Icons.add_rounded),
                label: const Text('İlk Tadımı Ekle'),
              ),
          ],
        ),
      ),
    );
  }
}

class _JournalErrorView extends StatelessWidget {
  const _JournalErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 40,
              color: AppColors.danger,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: AppTypography.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Tekrar Dene'),
            ),
          ],
        ),
      ),
    );
  }
}
