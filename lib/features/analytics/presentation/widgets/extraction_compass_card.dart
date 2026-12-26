import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/surface_card.dart';

enum _TasteIssue { sour, bitter, watery, heavy }

/// Fincandaki tat profiline göre bilimsel nedeni ve reçete düzeltme
/// adımlarını sunan interaktif Ekstraksiyon / Tat Düzeltme Pusulası kartı.
class ExtractionCompassCard extends StatefulWidget {
  const ExtractionCompassCard({super.key});

  @override
  State<ExtractionCompassCard> createState() => _ExtractionCompassCardState();
}

class _ExtractionCompassCardState extends State<ExtractionCompassCard> {
  _TasteIssue _selectedIssue = _TasteIssue.sour;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final diagnosis = _diagnosisFor(_selectedIssue);

    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TAT DÜZELTME PUSULASI',
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.terracotta,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Fincanın nasıl hissediliyor?',
                      style: AppTypography.titleLarge,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.surfaceSecondary,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border, width: 0.7),
                ),
                child: const Icon(
                  Icons.explore_rounded,
                  size: 18,
                  color: AppColors.terracotta,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 8.0;
              final itemWidth = (constraints.maxWidth - spacing) / 2;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: _TasteIssue.values
                    .map((issue) {
                      final item = _diagnosisFor(issue);
                      final isSelected = issue == _selectedIssue;

                      return SizedBox(
                        width: itemWidth,
                        child: _TasteChip(
                          label: item.tasteLabel,
                          accentColor: item.accentColor,
                          isSelected: isSelected,
                          reduceMotion: reduceMotion,
                          onTap: () {
                            if (_selectedIssue == issue) return;
                            HapticFeedback.selectionClick();
                            setState(() => _selectedIssue = issue);
                          },
                        ),
                      );
                    })
                    .toList(growable: false),
              );
            },
          ),
          const SizedBox(height: 16),
          Divider(
            height: 1,
            thickness: 0.7,
            color: AppColors.border.withValues(alpha: 0.9),
          ),
          const SizedBox(height: 16),
          AnimatedSwitcher(
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: Column(
              key: ValueKey<_TasteIssue>(_selectedIssue),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: diagnosis.accentColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: diagnosis.accentColor.withValues(alpha: 0.35),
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
                              color: diagnosis.accentColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            diagnosis.causeTitle,
                            style: AppTypography.labelMedium.copyWith(
                              color: diagnosis.accentColor,
                              letterSpacing: 0.7,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(diagnosis.causeSummary, style: AppTypography.bodyMedium),
                const SizedBox(height: 14),
                _ActionRow(
                  badgeLabel: 'ÖĞÜTÜM',
                  badgeColor: AppColors.terracotta,
                  icon: Icons.grain_rounded,
                  actionText: diagnosis.grindAction,
                ),
                Divider(
                  height: 18,
                  thickness: 0.7,
                  color: AppColors.border.withValues(alpha: 0.75),
                ),
                _ActionRow(
                  badgeLabel: 'SICAKLIK',
                  badgeColor: AppColors.amber,
                  icon: Icons.thermostat_rounded,
                  actionText: diagnosis.tempAction,
                ),
                Divider(
                  height: 18,
                  thickness: 0.7,
                  color: AppColors.border.withValues(alpha: 0.75),
                ),
                _ActionRow(
                  badgeLabel: 'ORAN',
                  badgeColor: AppColors.sage,
                  icon: Icons.balance_rounded,
                  actionText: diagnosis.ratioAction,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static _CompassDiagnosis _diagnosisFor(_TasteIssue issue) {
    switch (issue) {
      case _TasteIssue.sour:
        return const _CompassDiagnosis(
          tasteLabel: 'Ekşi / Keskin',
          causeTitle: 'Eksik Ekstraksiyon',
          causeSummary: 'Su, kahvedeki tatlı ve dengeli bileşenleri yeterince çözemeden akışı tamamlamış.',
          accentColor: AppColors.amber,
          grindAction: 'Öğütümü 1–2 kademe daha incelt; temas süresini uzat.',
          tempAction: 'Su sıcaklığını 2–3 °C artır (ör. 92 °C → 95 °C).',
          ratioAction:
              'Daha uzun demleme için su oranını hafifçe artır (1:16).',
        );
      case _TasteIssue.bitter:
        return const _CompassDiagnosis(
          tasteLabel: 'Acı / Buruk',
          causeTitle: 'Aşırı Ekstraksiyon',
          causeSummary: 'Kahve yatağı gerektiğinden fazla çözünmüş; acı ve kurutucu bileşenler öne çıkmış.',
          accentColor: AppColors.danger,
          grindAction: 'Öğütümü 1–2 kademe kalınlaştır; akışı hızlandır.',
          tempAction: 'Su sıcaklığını 2–3 °C düşür (ör. 93 °C → 90 °C).',
          ratioAction: 'Aşırı çözünmeyi kesmek için oranı biraz kısalt (1:15).',
        );
      case _TasteIssue.watery:
        return const _CompassDiagnosis(
          tasteLabel: 'Sulu / Zayıf',
          causeTitle: 'Düşük Konsantrasyon',
          causeSummary: 'Çözünen kahve katıları su miktarına göre az kalmış; gövde zayıf hissediliyor.',
          accentColor: AppColors.terracotta,
          grindAction: 'Öğütümü hafifçe inceltip gövdeyi destekle.',
          tempAction: 'Sıcaklığı koru; ön demlemeyi (bloom) eksiksiz yap.',
          ratioAction: 'Kahve dozunu artır veya oranı daralt (1:16 → 1:14.5).',
        );
      case _TasteIssue.heavy:
        return const _CompassDiagnosis(
          tasteLabel: 'Çok Yoğun / Ağır',
          causeTitle: 'Yüksek Konsantrasyon',
          causeSummary: 'Birim su başına çözünen kahve miktarı yüksek; aroma katmanları baskılanmış.',
          accentColor: AppColors.sage,
          grindAction: 'Öğütümü hafifçe kalınlaştırarak berraklık kazandır.',
          tempAction: 'Sıcaklığı 1–2 °C düşürüp tatlılığı yumuşat.',
          ratioAction:
              'Su oranını yükselt veya kahve gramajını azalt (1:15 → 1:17).',
        );
    }
  }
}

final class _CompassDiagnosis {
  const _CompassDiagnosis({
    required this.tasteLabel,
    required this.causeTitle,
    required this.causeSummary,
    required this.accentColor,
    required this.grindAction,
    required this.tempAction,
    required this.ratioAction,
  });

  final String tasteLabel;
  final String causeTitle;
  final String causeSummary;
  final Color accentColor;
  final String grindAction;
  final String tempAction;
  final String ratioAction;
}

class _TasteChip extends StatelessWidget {
  const _TasteChip({
    required this.label,
    required this.accentColor,
    required this.isSelected,
    required this.reduceMotion,
    required this.onTap,
  });

  final String label;
  final Color accentColor;
  final bool isSelected;
  final bool reduceMotion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        splashColor: accentColor.withValues(alpha: 0.12),
        highlightColor: accentColor.withValues(alpha: 0.06),
        child: AnimatedContainer(
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: isSelected
                ? accentColor.withValues(alpha: 0.11)
                : AppColors.surfaceSecondary,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? accentColor.withValues(alpha: 0.65)
                  : AppColors.border,
              width: isSelected ? 1.0 : 0.7,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isSelected ? accentColor : AppColors.muted,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 12.5,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? AppColors.espresso : AppColors.roast,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.badgeLabel,
    required this.badgeColor,
    required this.icon,
    required this.actionText,
  });

  final String badgeLabel;
  final Color badgeColor;
  final IconData icon;
  final String actionText;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: badgeColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13, color: badgeColor),
              const SizedBox(width: 4),
              Text(
                badgeLabel,
                style: AppTypography.labelMedium.copyWith(
                  fontSize: 10,
                  letterSpacing: 0.8,
                  color: badgeColor,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Text(
              actionText,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.espresso,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
