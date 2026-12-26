import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../cubit/bean_inventory_cubit.dart';
import '../../cubit/bean_inventory_state.dart';
import '../../models/coffee_bean_model.dart';
import '../widgets/bean_card.dart';
import 'bean_editor_screen.dart';

/// Kahve çekirdeği stoklarını, tazelik dönemlerini ve gramaj tüketimini
/// yöneten Çekirdek Kileri ekranı.
class BeanInventoryScreen extends StatelessWidget {
  const BeanInventoryScreen({super.key});

  void _openEditor(BuildContext context, [CoffeeBeanModel? bean]) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BeanEditorScreen(initialBean: bean),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    CoffeeBeanModel bean,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.border, width: 1),
          ),
          title: Text('Çekirdeği Sil', style: AppTypography.titleLarge),
          content: Text(
            '${bean.name} paketi kilerden kalıcı olarak silinecek. Devam etmek istiyor musun?',
            style: AppTypography.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(
                'İptal',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.roast,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(
                'Sil',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.danger,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      await context.read<BeanInventoryCubit>().deleteBean(bean.id);
    }
  }

  String _formatGrams(double grams) {
    if (grams == grams.truncateToDouble()) {
      return grams.toInt().toString();
    }
    return grams.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'bean_inventory_fab',
        onPressed: () => _openEditor(context),
        backgroundColor: AppColors.terracotta,
        foregroundColor: AppColors.surface,
        elevation: 2,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Yeni Çekirdek'),
      ),
      body: SafeArea(
        child: BlocBuilder<BeanInventoryCubit, BeanInventoryState>(
          builder: (context, state) {
            final visibleBeans = state.visibleBeans;

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'STOK VE TAZELİK',
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.terracotta,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Çekirdek Kileri',
                    style: AppTypography.displayLarge,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Kavrum tarihine göre tazelik penceresini ve kalan gramajını takip et.',
                    style: AppTypography.bodyLarge,
                  ),
                  const SizedBox(height: 18),
                  _InventorySummaryStrip(
                    totalRemainingText:
                        '${_formatGrams(state.totalRemainingGrams)} g',
                    packageCountText: '${state.beans.length}',
                    lowStockCountText: '${state.lowStockCount}',
                    hasLowStock: state.lowStockCount > 0,
                  ),
                  const SizedBox(height: 14),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FilterChip(
                      label: const Text('Sadece Stoktakiler'),
                      selected: state.showOnlyInStock,
                      onSelected: (_) => context
                          .read<BeanInventoryCubit>()
                          .toggleInStockFilter(),
                      selectedColor: AppColors.terracottaSoft,
                      checkmarkColor: AppColors.terracotta,
                      backgroundColor: AppColors.surface,
                      side: BorderSide(
                        color: state.showOnlyInStock
                            ? AppColors.terracotta
                            : AppColors.border,
                        width: 0.9,
                      ),
                      labelStyle: AppTypography.bodyMedium.copyWith(
                        fontWeight: state.showOnlyInStock
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: state.showOnlyInStock
                            ? AppColors.terracotta
                            : AppColors.roast,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (state.status == BeanInventoryStatus.loading &&
                      state.beans.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 48),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.terracotta,
                        ),
                      ),
                    )
                  else if (visibleBeans.isEmpty)
                    _EmptyBeansCard(
                      isFilteredEmpty:
                          state.showOnlyInStock && state.beans.isNotEmpty,
                      onAddTap: () => _openEditor(context),
                      onResetFilter: () => context
                          .read<BeanInventoryCubit>()
                          .toggleInStockFilter(),
                    )
                  else
                    Column(
                      children: [
                        for (var i = 0; i < visibleBeans.length; i++) ...[
                          if (i > 0) const SizedBox(height: 12),
                          BeanCard(
                            bean: visibleBeans[i],
                            onQuickConsume: () => context
                                .read<BeanInventoryCubit>()
                                .consumeGrams(visibleBeans[i].id, 15),
                            onEdit: () => _openEditor(context, visibleBeans[i]),
                            onDelete: () =>
                                _confirmDelete(context, visibleBeans[i]),
                          ),
                        ],
                      ],
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _InventorySummaryStrip extends StatelessWidget {
  const _InventorySummaryStrip({
    required this.totalRemainingText,
    required this.packageCountText,
    required this.lowStockCountText,
    required this.hasLowStock,
  });

  final String totalRemainingText;
  final String packageCountText;
  final String lowStockCountText;
  final bool hasLowStock;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: _SummaryColumn(
                label: 'KALAN STOK',
                value: totalRemainingText,
                valueColor: AppColors.espresso,
              ),
            ),
            const VerticalDivider(
              width: 16,
              thickness: 0.7,
              color: AppColors.border,
            ),
            Expanded(
              child: _SummaryColumn(
                label: 'PAKET',
                value: packageCountText,
                valueColor: AppColors.espresso,
              ),
            ),
            const VerticalDivider(
              width: 16,
              thickness: 0.7,
              color: AppColors.border,
            ),
            Expanded(
              child: _SummaryColumn(
                label: 'AZALAN',
                value: lowStockCountText,
                valueColor: hasLowStock ? AppColors.amber : AppColors.espresso,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryColumn extends StatelessWidget {
  const _SummaryColumn({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppTypography.labelMedium.copyWith(fontSize: 10),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: AppTypography.headlineMedium.copyWith(
              color: valueColor,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
            maxLines: 1,
          ),
        ),
      ],
    );
  }
}

class _EmptyBeansCard extends StatelessWidget {
  const _EmptyBeansCard({
    required this.isFilteredEmpty,
    required this.onAddTap,
    required this.onResetFilter,
  });

  final bool isFilteredEmpty;
  final VoidCallback onAddTap;
  final VoidCallback onResetFilter;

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
              Icons.inventory_2_rounded,
              size: 26,
              color: AppColors.terracotta,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            isFilteredEmpty
                ? 'Stokta çekirdek kalmamış'
                : 'Kilerinde henüz çekirdek yok',
            style: AppTypography.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            isFilteredEmpty
                ? 'Tükenen paketleri görmek için stok filtresini kaldırabilir veya yeni bir paket ekleyebilirsin.'
                : 'Kavrum tarihi ve gramaj takibini başlatmak için ilk kahve çekirdeği paketini ekle.',
            style: AppTypography.bodyMedium.copyWith(color: AppColors.muted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: isFilteredEmpty ? onResetFilter : onAddTap,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.terracotta,
              foregroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: Icon(
              isFilteredEmpty
                  ? Icons.filter_alt_off_rounded
                  : Icons.add_rounded,
            ),
            label: Text(
              isFilteredEmpty ? 'Tüm Paketleri Göster' : 'Çekirdek Ekle',
            ),
          ),
        ],
      ),
    );
  }
}
