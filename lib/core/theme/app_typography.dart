import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// BrewCraft sistem fontlarıyla yüksek kontrastlı editorial tipografi.
abstract final class AppTypography {
  /// Büyük ekran başlıkları (örn. ana hero / özet başlığı).
  static const TextStyle displayLarge = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.8,
    height: 1.15,
    color: AppColors.espresso,
  );

  /// Bölüm ve sayfa başlıkları.
  static const TextStyle headlineMedium = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.6,
    height: 1.2,
    color: AppColors.espresso,
  );

  /// Kart ve grup başlıkları.
  static const TextStyle titleLarge = TextStyle(
    fontSize: 19,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.4,
    height: 1.25,
    color: AppColors.espresso,
  );

  /// Liste satırı ve alt başlıklar.
  static const TextStyle titleMedium = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    height: 1.3,
    color: AppColors.espresso,
  );

  /// Ana gövde metni.
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.1,
    height: 1.45,
    color: AppColors.roast,
  );

  /// İkincil gövde / açıklama metni.
  static const TextStyle bodyMedium = TextStyle(
    fontSize: 13.5,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.4,
    color: AppColors.roast,
  );

  /// Büyük harfli mikro etiketler ve rozet metinleri.
  static const TextStyle labelMedium = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.1,
    height: 1.2,
    color: AppColors.muted,
  );

  /// Zamanlayıcı, gramaj ve oran sayıları için sabit genişlikli rakam stili.
  static const TextStyle monoLarge = TextStyle(
    fontSize: 44,
    fontWeight: FontWeight.w700,
    letterSpacing: -1.0,
    height: 1.05,
    color: AppColors.espresso,
    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
  );
}
