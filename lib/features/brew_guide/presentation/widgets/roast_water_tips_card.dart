import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surface_card.dart';

enum _RoastLevel { light, medium, dark }

/// Kavrum derecesine göre önerilen su sıcaklığı, öğütüm ve ekstraksiyon
/// ipuçlarını sunan etkileşimli, daraltılabilir rehber kartı.
class RoastWaterTipsCard extends StatefulWidget {
  const RoastWaterTipsCard({super.key});

  @override
  State<RoastWaterTipsCard> createState() => _RoastWaterTipsCardState();
}

class _RoastWaterTipsCardState extends State<RoastWaterTipsCard> {
  _RoastLevel _selectedRoast = _RoastLevel.medium;
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final profile = _profileFor(_selectedRoast);

    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _isExpanded = !_isExpanded);
            },
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'KAVRUM PROFİLİ',
                          style: AppTypography.labelMedium.copyWith(
                            color: AppColors.terracotta,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Kavruma Göre Demleme İpuçları',
                          style: AppTypography.titleLarge,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: _isExpanded ? 0.5 : 0.0,
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSecondary,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border, width: 0.7),
                      ),
                      child: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 20,
                        color: AppColors.espresso,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSecondary,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border, width: 0.7),
                  ),
                  child: Row(
                    children: _RoastLevel.values
                        .map((roast) {
                          final isSelected = roast == _selectedRoast;
                          final item = _profileFor(roast);
                          return Expanded(
                            child: GestureDetector(
                              onTap: () {
                                if (_selectedRoast == roast) return;
                                HapticFeedback.selectionClick();
                                setState(() => _selectedRoast = roast);
                              },
                              child: AnimatedContainer(
                                duration: reduceMotion
                                    ? Duration.zero
                                    : const Duration(milliseconds: 180),
                                curve: Curves.easeOutCubic,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                  horizontal: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.surface
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(9),
                                  border: isSelected
                                      ? Border.all(
                                          color: AppColors.border,
                                          width: 0.7,
                                        )
                                      : null,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 7,
                                      height: 7,
                                      decoration: BoxDecoration(
                                        color: item.dotColor,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        item.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.bodyMedium
                                            .copyWith(
                                              fontSize: 12.5,
                                              fontWeight: isSelected
                                                  ? FontWeight.w600
                                                  : FontWeight.w500,
                                              color: isSelected
                                                  ? AppColors.espresso
                                                  : AppColors.muted,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        })
                        .toList(growable: false),
                  ),
                ),
                const SizedBox(height: 16),
                AnimatedSwitcher(
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: Column(
                    key: ValueKey<_RoastLevel>(_selectedRoast),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _MetricRow(
                        icon: Icons.thermostat_rounded,
                        iconColor: AppColors.terracotta,
                        label: 'SU SICAKLIĞI',
                        value: profile.waterTempRange,
                      ),
                      Divider(
                        height: 18,
                        thickness: 0.7,
                        color: AppColors.border.withValues(alpha: 0.8),
                      ),
                      _MetricRow(
                        icon: Icons.tune_rounded,
                        iconColor: AppColors.espresso,
                        label: 'ÖĞÜTÜM AYARI',
                        value: profile.grindAdjustment,
                      ),
                      Divider(
                        height: 18,
                        thickness: 0.7,
                        color: AppColors.border.withValues(alpha: 0.8),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Icon(
                              Icons.lightbulb_outline_rounded,
                              size: 17,
                              color: profile.dotColor,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'EKSTRAKSİYON İPUCU',
                                  style: AppTypography.labelMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  profile.tip,
                                  style: AppTypography.bodyMedium.copyWith(
                                    color: AppColors.espresso,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            crossFadeState: _isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 220),
            sizeCurve: Curves.easeOutCubic,
          ),
        ],
      ),
    );
  }

  static _RoastProfile _profileFor(_RoastLevel level) {
    switch (level) {
      case _RoastLevel.light:
        return const _RoastProfile(
          label: 'Açık',
          dotColor: AppColors.amber,
          waterTempRange: '94 – 96 °C',
          grindAdjustment: 'Standarttan biraz daha ince',
          tip: 'Yoğun ve sert çekirdek yapısı çözünmeye direnç gösterir. Yüksek su sıcaklığı ve hafif ince öğütüm, çiçeksi ve meyvemsi asiditeyi dengeli şekilde ortaya çıkarır.',
        );
      case _RoastLevel.medium:
        return const _RoastProfile(
          label: 'Orta',
          dotColor: AppColors.terracotta,
          waterTempRange: '90 – 93 °C',
          grindAdjustment: 'Orta (yöntem referansı)',
          tip: 'Dengeli gövde ve karamelize tatlılık için standart sıcaklık idealdir. Döküş hızını sabit tutarak temiz ve tatlı bir fincan elde edebilirsin.',
        );
      case _RoastLevel.dark:
        return const _RoastProfile(
          label: 'Koyu',
          dotColor: AppColors.espresso,
          waterTempRange: '85 – 88 °C',
          grindAdjustment: 'Standarttan biraz daha kalın',
          tip: 'Gözenekli çekirdek çok hızlı çözünür. Düşük su sıcaklığı ve biraz daha kalın öğütüm, yanık acılığı önleyip kakao ve fındık notalarını öne çıkarır.',
        );
    }
  }
}

final class _RoastProfile {
  const _RoastProfile({
    required this.label,
    required this.dotColor,
    required this.waterTempRange,
    required this.grindAdjustment,
    required this.tip,
  });

  final String label;
  final Color dotColor;
  final String waterTempRange;
  final String grindAdjustment;
  final String tip;
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: iconColor),
        const SizedBox(width: 10),
        Expanded(child: Text(label, style: AppTypography.labelMedium)),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTypography.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.espresso,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
