import 'package:material_ui/material_ui.dart';

/// BrewCraft 60-30-10 sıcak editorial açık renk paleti.
///
/// - %60 Ana zemin: [background] (Warm Cream `#FBF8F3`)
/// - %30 İkincil yüzeyler: [surface] (`#FFFFFF`) ve [surfaceSecondary] (`#F3ECE1`)
/// - %10 Ana vurgu: [terracotta] (`#C45D35`)
abstract final class AppColors {
  /// %60 — Warm Cream ana ekran zemini.
  static const Color background = Color(0xFFFBF8F3);

  /// Saf kart yüzeyi.
  static const Color surface = Color(0xFFFFFFFF);

  /// %30 — İkincil sıcak taş yüzeyi.
  static const Color surfaceSecondary = Color(0xFFF3ECE1);

  /// İnce kenar çizgisi (0.5 - 1.0 dp dokunsal çerçeveler için).
  static const Color border = Color(0xFFE6DCCE);

  /// Ana koyu metin & başlık.
  static const Color espresso = Color(0xFF241712);

  /// İkincil metin.
  static const Color roast = Color(0xFF5A453B);

  /// Yardımcı / soluk metin.
  static const Color muted = Color(0xFF8C776B);

  /// %10 — Ana vurgu rengi (Terracotta).
  static const Color terracotta = Color(0xFFC45D35);

  /// Vurgu zemin tonu.
  static const Color terracottaSoft = Color(0xFFF7E3DA);

  /// Başarı / tamamlandı / pozitif ton.
  static const Color sage = Color(0xFF3D6B5B);

  /// Başarı zemin tonu.
  static const Color sageSoft = Color(0xFFE2EFEA);

  /// Yıldız / puan / sıcaklık tonu.
  static const Color amber = Color(0xFFC98A2E);

  /// Hata / uyarı tonu.
  static const Color danger = Color(0xFFB83B3B);
}
