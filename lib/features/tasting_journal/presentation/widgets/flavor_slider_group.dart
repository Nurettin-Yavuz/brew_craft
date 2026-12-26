import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../models/tasting_note_model.dart';

/// Asidite, Govde, Tatlilik, Aroma ve Bitis icin 1.0 - 5.0 (0.5 adimli) slider grubu.
class FlavorSliderGroup extends StatelessWidget {
  const FlavorSliderGroup({
    super.key,
    required this.profile,
    required this.onChanged,
  });

  final FlavorProfile profile;
  final ValueChanged<FlavorProfile> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FlavorSliderRow(
          label: 'Asidite',
          icon: Icons.bolt_rounded,
          value: profile.acidity,
          onChanged: (value) => onChanged(profile.copyWith(acidity: value)),
        ),
        const SizedBox(height: 8),
        _FlavorSliderRow(
          label: 'Gövde',
          icon: Icons.water_drop_rounded,
          value: profile.body,
          onChanged: (value) => onChanged(profile.copyWith(body: value)),
        ),
        const SizedBox(height: 8),
        _FlavorSliderRow(
          label: 'Tatlılık',
          icon: Icons.spa_rounded,
          value: profile.sweetness,
          onChanged: (value) => onChanged(profile.copyWith(sweetness: value)),
        ),
        const SizedBox(height: 8),
        _FlavorSliderRow(
          label: 'Aroma',
          icon: Icons.air_rounded,
          value: profile.aroma,
          onChanged: (value) => onChanged(profile.copyWith(aroma: value)),
        ),
        const SizedBox(height: 8),
        _FlavorSliderRow(
          label: 'Bitiş',
          icon: Icons.auto_awesome_rounded,
          value: profile.aftertaste,
          onChanged: (value) => onChanged(profile.copyWith(aftertaste: value)),
        ),
      ],
    );
  }
}

class _FlavorSliderRow extends StatelessWidget {
  const _FlavorSliderRow({
    required this.label,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final IconData icon;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: AppColors.terracotta),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: AppTypography.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.espresso,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.surfaceSecondary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                value.toStringAsFixed(1),
                style: AppTypography.bodyMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.espresso,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
            ),
          ],
        ),
        Slider(
          value: value.clamp(1.0, 5.0),
          min: 1.0,
          max: 5.0,
          divisions: 8,
          label: value.toStringAsFixed(1),
          onChanged: (next) {
            final snapped = (next * 2).round() / 2;
            onChanged(snapped.clamp(1.0, 5.0));
          },
        ),
      ],
    );
  }
}
