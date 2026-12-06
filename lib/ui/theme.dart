import 'package:flutter/material.dart';

/// Number Merge'ün renk ve yazı sistemi.
///
/// Sıcak krem bir zemin üzerinde pastel bloklar. Ağ üzerinden yazı tipi
/// indirilmez; sistemin varsayılan yazı tipi kalın ağırlıklarla kullanılır.
class AppColors {
  AppColors._();

  static const background = Color(0xFFFBF5EC);
  static const backgroundTop = Color(0xFFFFFAF3);
  static const board = Color(0xFFEADFCF);
  static const slot = Color(0xFFF4ECE0);
  static const slotPressed = Color(0xFFE6D8C4);
  static const ink = Color(0xFF4A4038);
  static const inkSoft = Color(0xFF9A8B7C);
  static const card = Color(0xFFFFFFFF);
  static const accent = Color(0xFFEC8460);
  static const accentDark = Color(0xFFD0623D);
  static const shadow = Color(0x1F6B5440);
}

/// Bir blok değerinin rengi ve üstündeki yazının rengi.
class TileStyle {
  final Color color;
  final Color text;
  const TileStyle(this.color, this.text);
}

class TilePalette {
  TilePalette._();

  static const _light = AppColors.ink;
  static const _white = Color(0xFFFFFFFF);

  /// Üs sırasıyla (2^1 = 2, 2^2 = 4, ...) renkler.
  static const List<TileStyle> _styles = [
    TileStyle(Color(0xFFFFD6C9), _light), // 2    şeftali
    TileStyle(Color(0xFFFFE7A3), _light), // 4    tereyağı
    TileStyle(Color(0xFFC6E8BF), _light), // 8    nane
    TileStyle(Color(0xFFA6DDD5), _light), // 16   su yeşili
    TileStyle(Color(0xFFB3CBF2), _light), // 32   açık mavi
    TileStyle(Color(0xFFD2C1F2), _light), // 64   lavanta
    TileStyle(Color(0xFFF6B5D0), _light), // 128  pembe
    TileStyle(Color(0xFFF59C86), _white), // 256  mercan
    TileStyle(Color(0xFFEDBB45), _white), // 512  altın
    TileStyle(Color(0xFF72C29E), _white), // 1024 yeşil
    TileStyle(Color(0xFF6AA4DB), _white), // 2048 mavi
    TileStyle(Color(0xFF8C79C6), _white), // 4096 mor
    TileStyle(Color(0xFFE07097), _white), // 8192 gül
  ];

  static const _beyond = TileStyle(Color(0xFF4A4038), Color(0xFFFFD98A));

  static TileStyle of(int value) {
    var exp = 0;
    var v = value;
    while (v > 1) {
      v >>= 1;
      exp++;
    }
    final i = exp - 1;
    if (i < 0) return _styles.first;
    if (i >= _styles.length) return _beyond;
    return _styles[i];
  }

  /// Rengin biraz koyusu: blokların alt kenarındaki "kalınlık" için.
  static Color depthOf(Color c) =>
      Color.lerp(c, const Color(0xFF6B5440), 0.22)!;
}

/// Büyük sayılar bloğa sığsın diye basamak sayısına göre yazı boyutu.
double tileFontSize(int value, double tileSize) {
  final digits = value.toString().length;
  final factor = switch (digits) {
    1 => 0.50,
    2 => 0.44,
    3 => 0.36,
    4 => 0.29,
    _ => 0.24,
  };
  return tileSize * factor;
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.accent,
      surface: AppColors.background,
    ),
    scaffoldBackgroundColor: AppColors.background,
    splashFactory: NoSplash.splashFactory,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    ),
  );
}

const softShadow = [
  BoxShadow(color: AppColors.shadow, blurRadius: 18, offset: Offset(0, 6)),
];
