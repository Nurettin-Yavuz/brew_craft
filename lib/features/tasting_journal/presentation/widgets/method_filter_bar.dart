import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../brew_guide/data/brew_method_catalog.dart';

/// Yatay kaydirilabilir "Tümü" ve demleme yontemleri filtre cubugu.
class MethodFilterBar extends StatelessWidget {
  const MethodFilterBar({
    super.key,
    required this.selectedMethodId,
    required this.onSelected,
  });

  final String? selectedMethodId;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final methods = BrewMethodCatalog.methods;
    final totalCount = methods.length + 1;

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: totalCount,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          if (index == 0) {
            final isSelected =
                selectedMethodId == null || selectedMethodId?.isEmpty == true;
            return _FilterChipItem(
              label: 'Tümü',
              isSelected: isSelected,
              onTap: () => onSelected(null),
            );
          }

          final method = methods[index - 1];
          final isSelected = selectedMethodId == method.id;
          return _FilterChipItem(
            label: method.name,
            isSelected: isSelected,
            onTap: () => onSelected(isSelected ? null : method.id),
          );
        },
      ),
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  const _FilterChipItem({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(12);
    return Material(
      color: isSelected ? AppColors.terracotta : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: isSelected ? AppColors.terracotta : AppColors.border,
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Center(
            child: Text(
              label,
              style: AppTypography.bodyMedium.copyWith(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? AppColors.surface : AppColors.roast,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
