/// Uygulama genelinde sure, tarih ve oran bicimlendirme yardimcilari.
abstract final class BrewFormatters {
  static const List<String> _turkishMonthsShort = <String>[
    'Oca',
    'Şub',
    'Mar',
    'Nis',
    'May',
    'Haz',
    'Tem',
    'Ağu',
    'Eyl',
    'Eki',
    'Kas',
    'Ara',
  ];

  static const List<String> _turkishWeekdaysShort = <String>[
    'Pzt',
    'Sal',
    'Çar',
    'Per',
    'Cum',
    'Cmt',
    'Paz',
  ];

  /// Toplam saniyeyi `mm:ss` formatina cevirir. Negatif degerler 00:00 olarak ele alinir.
  static String formatDuration(int totalSeconds) {
    final safeSeconds = totalSeconds < 0 ? 0 : totalSeconds;
    final minutes = safeSeconds ~/ 60;
    final seconds = safeSeconds % 60;
    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');
    return '$mm:$ss';
  }

  /// Tarihi saf Turkce kisa formatta (`22 Ara 2026`) dondurur.
  static String formatShortDate(DateTime date) {
    final monthIndex = (date.month - 1).clamp(0, 11);
    final monthLabel = _turkishMonthsShort[monthIndex];
    return '${date.day} $monthLabel ${date.year}';
  }

  /// Kahve/su oranini tam sayiysa `1:16`, ondalikliysa `1:15.5` biciminde dondurur.
  static String formatRatio(double ratio) {
    final rounded = (ratio * 10).round() / 10;
    if (rounded == rounded.truncateToDouble()) {
      return '1:${rounded.toInt()}';
    }
    return '1:${rounded.toStringAsFixed(1)}';
  }

  /// Haftanin gununu kisa Turkce etiketiyle (`Pzt`, `Sal`, ...) dondurur.
  static String formatWeekdayShort(DateTime date) {
    final weekdayIndex = (date.weekday - 1).clamp(0, 6);
    return _turkishWeekdaysShort[weekdayIndex];
  }
}

/// Toplam saniyeyi `mm:ss` biciminde donduren ust duzey yardimci.
String formatDuration(int totalSeconds) =>
    BrewFormatters.formatDuration(totalSeconds);

/// Tarihi Turkce kisa bicimde (`22 Ara 2026`) donduren ust duzey yardimci.
String formatShortDate(DateTime date) => BrewFormatters.formatShortDate(date);

/// Kahve/su oranini `1:16` veya `1:15.5` biciminde donduren ust duzey yardimci.
String formatRatio(double ratio) => BrewFormatters.formatRatio(ratio);

/// Haftanin gununu Turkce kisa etiketle donduren ust duzey yardimci.
String formatWeekdayShort(DateTime date) =>
    BrewFormatters.formatWeekdayShort(date);
