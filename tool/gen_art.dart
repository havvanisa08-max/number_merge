// Number Merge'ün ikon, açılış (splash) ve mağaza görsellerini çizer.
//
// Tüm görseller sıfırdan, oyunun kendi renk paletiyle Flutter Canvas'a çizilir.
// Rakamlar Flutter SDK ile gelen Roboto yazı tipiyle yazılır (Apache 2.0).
//
// Çalıştırma (proje kökünden):
//   flutter test tool/gen_art.dart
//   dart run flutter_launcher_icons
//   dart run flutter_native_splash:create
//
// Üretilenler:
//   assets/icon/icon.png              1024x1024, tam kare (eski Android + iOS)
//   assets/icon/icon_foreground.png   1024x1024, şeffaf, uyarlanabilir ikon önü
//   assets/icon/icon_monochrome.png   1024x1024, tek renk (Android 13 temalı ikon)
//   assets/splash/splash_logo.png     1152x1152, şeffaf, açılış logosu
//   store/icon_512.png                512x512, Play Store ikonu
//   store/feature_graphic.png         1024x500, Play Store öne çıkan görsel (alfasız)
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// Oyunun paleti (lib/ui/theme.dart ile aynı).
const cream = Color(0xFFFBF5EC);
const creamTop = Color(0xFFFFFAF3);
const ink = Color(0xFF4A4038);
const inkSoft = Color(0xFF9A8B7C);
const accent = Color(0xFFEC8460);
const accentDark = Color(0xFFD0623D);
const tileColors = <int, Color>{
  2: Color(0xFFFFD6C9),
  4: Color(0xFFFFE7A3),
  8: Color(0xFFC6E8BF),
  16: Color(0xFFA6DDD5),
  32: Color(0xFFB3CBF2),
  64: Color(0xFFD2C1F2),
};

const font = 'RobotoArt';

void main() {
  testWidgets('görselleri üret', (tester) async {
    await tester.runAsync(() async {
      await _loadFont();

      await _save('assets/icon/icon.png', 1024, 1024, (c, s) {
        c.drawRect(Offset.zero & s, Paint()..color = cream);
        _drawMark(c, s.center(Offset.zero), 1.18);
      });
      await _save('assets/icon/icon_foreground.png', 1024, 1024, (c, s) {
        // Uyarlanabilir ikonda yalnızca ortadaki ~%61'lik daire her zaman
        // görünür; işaret bu alana sığacak ölçekte çizilir.
        _drawMark(c, s.center(Offset.zero), 0.84);
      });
      await _save('assets/icon/icon_monochrome.png', 1024, 1024, (c, s) {
        _drawMark(c, s.center(Offset.zero), 0.84, mono: true);
      });
      await _save('assets/splash/splash_logo.png', 1152, 1152, (c, s) {
        // Android 12+ açılış ikonu: 1152 px içinde 768 px'lik daire görünür.
        _drawMark(c, s.center(Offset.zero), 1.1);
      });
      await _save('store/icon_512.png', 512, 512, (c, s) {
        c.scale(0.5);
        c.drawRect(
            Offset.zero & const Size(1024, 1024), Paint()..color = cream);
        _drawMark(c, const Offset(512, 512), 1.18);
      });
      await _save('store/feature_graphic.png', 1024, 500, _featureGraphic,
          opaque: true);
    });
  });
}

/// Logo işareti: iki "2" bloğu birleşip öndeki büyük "4" bloğunu oluşturur.
/// [scale] 1.0 iken işaret yaklaşık 560x560 px yer kaplar.
void _drawMark(Canvas c, Offset center, double scale, {bool mono = false}) {
  c.save();
  c.translate(center.dx, center.dy);
  c.scale(scale);
  c.translate(0, 12); // işaretin görsel ortası

  // Hareket izleri: küçük bloklardan büyüğe doğru kısa çizgiler.
  final trail = Paint()
    ..color = mono ? Colors.white : accent.withValues(alpha: 0.55)
    ..strokeWidth = 16
    ..strokeCap = StrokeCap.round;
  if (!mono) {
    c.drawLine(const Offset(-118, -18), const Offset(-92, 8), trail);
    c.drawLine(const Offset(118, -18), const Offset(92, 8), trail);
  }

  _tile(c, const Offset(-150, -150), 190, -12, 2, tileColors[2]!, ink,
      mono: mono);
  _tile(c, const Offset(150, -150), 190, 12, 2, tileColors[2]!, ink,
      mono: mono);
  _tile(c, const Offset(0, 75), 330, 0, 4, accent, Colors.white,
      depthColor: accentDark, mono: mono);
  c.restore();
}

/// Oyundaki blok görünümü: yuvarlak köşeli, altında koyu "kalınlık" şeridi,
/// üstten hafif aydınlık geçiş ve yumuşak gölge.
void _tile(
  Canvas c,
  Offset center,
  double size,
  double angleDeg,
  int value,
  Color color,
  Color text, {
  Color? depthColor,
  bool mono = false,
}) {
  c.save();
  c.translate(center.dx, center.dy);
  c.rotate(angleDeg * math.pi / 180);
  final r = Radius.circular(size * 0.22);
  final depth = size * 0.06;
  final body = Rect.fromCenter(center: Offset.zero, width: size, height: size);
  final rr = RRect.fromRectAndRadius(body, r);
  final face = RRect.fromRectAndRadius(
      Rect.fromLTRB(body.left, body.top, body.right, body.bottom - depth), r);

  if (mono) {
    // Temalı ikon: bloklar beyaz, rakamlar boşluk olarak kesilir.
    c.saveLayer(body.inflate(4), Paint());
    c.drawRRect(rr, Paint()..color = Colors.white);
    _digit(
        c,
        face.center,
        value,
        size,
        Paint()
          ..color = Colors.black
          ..blendMode = BlendMode.clear);
    c.restore();
    c.restore();
    return;
  }

  c.drawRRect(
    rr.shift(Offset(0, size * 0.06)),
    Paint()
      ..color = color.withValues(alpha: 0.45)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, size * 0.08),
  );
  c.drawRRect(rr, Paint()..color = depthColor ?? _depthOf(color));
  c.drawRRect(
    face,
    Paint()
      ..shader = ui.Gradient.linear(
        face.outerRect.topCenter,
        face.outerRect.bottomCenter,
        [Color.lerp(color, Colors.white, 0.18)!, color],
      ),
  );
  _digit(c, face.center, value, size, Paint()..color = text);
  c.restore();
}

Color _depthOf(Color c) => Color.lerp(c, const Color(0xFF6B5440), 0.16)!;

void _digit(Canvas c, Offset center, int value, double size, Paint paint) {
  final digits = value.toString().length;
  final fontSize = size *
      (digits == 1
          ? 0.56
          : digits == 2
              ? 0.46
              : 0.36);
  final tp = TextPainter(
    text: TextSpan(
      text: '$value',
      style: TextStyle(
        fontFamily: font,
        fontSize: fontSize,
        height: 1.0,
        foreground: paint,
        letterSpacing: -fontSize * 0.02,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  // Rakamın görsel ortası (yazı kutusu değil) bloğun ortasına gelsin.
  final metrics = tp.computeLineMetrics().first;
  final capHeight = fontSize * 0.711; // Roboto rakam yüksekliği
  final top = center.dy - (metrics.baseline - capHeight / 2);
  tp.paint(c, Offset(center.dx - tp.width / 2, top));
}

void _featureGraphic(Canvas c, Size s) {
  c.drawRect(
    Offset.zero & s,
    Paint()
      ..shader = ui.Gradient.linear(
          Offset.zero, Offset(0, s.height), [creamTop, cream]),
  );
  // Arka plandaki yumuşak renk lekeleri.
  for (final (pos, rad, col) in [
    (const Offset(80, 430), 160.0, tileColors[4]!),
    (const Offset(980, 40), 190.0, tileColors[16]!),
    (const Offset(560, 520), 120.0, tileColors[2]!),
  ]) {
    c.drawCircle(pos, rad, Paint()..color = col.withValues(alpha: 0.35));
  }

  // Sol: başlık.
  void text(String t, double x, double y, double size, Color color,
      {double spacing = 0, FontWeight weight = FontWeight.w900}) {
    final tp = TextPainter(
      text: TextSpan(
        text: t,
        style: TextStyle(
          fontFamily: font,
          fontSize: size,
          color: color,
          letterSpacing: spacing,
          fontWeight: weight,
          height: 1.0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, Offset(x, y));
  }

  text('NUMBER', 70, 150, 96, ink, spacing: 4);
  text('MERGE', 72, 250, 96, accentDark, spacing: 18);
  text('Yerleştir · Birleştir · Zincirle', 76, 370, 30, inkSoft,
      weight: FontWeight.w700);

  // Sağ: eğik duran bloklar ve logo işareti.
  _tile(c, const Offset(585, 105), 84, -8, 8, tileColors[8]!, ink);
  _tile(c, const Offset(978, 112), 76, 7, 32, tileColors[32]!, ink);
  _tile(c, const Offset(598, 410), 84, -10, 64, tileColors[64]!, ink);
  _tile(c, const Offset(972, 405), 88, 9, 16, tileColors[16]!, ink);
  _drawMark(c, const Offset(788, 262), 0.52);
}

// ---------------------------------------------------------------------------

Future<void> _loadFont() async {
  final root = _flutterRoot();
  final file =
      File('$root/bin/cache/artifacts/material_fonts/roboto-black.ttf');
  final loader = FontLoader(font)
    ..addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
  await loader.load();
}

String _flutterRoot() {
  final env = Platform.environment['FLUTTER_ROOT'];
  if (env != null && env.isNotEmpty) return env;
  // flutter test, dart yürütücüsünü <flutter>/bin/cache/dart-sdk altından çalıştırır.
  return File(Platform.resolvedExecutable)
      .parent
      .parent
      .parent
      .parent
      .parent
      .path;
}

Future<void> _save(
  String path,
  int w,
  int h,
  void Function(Canvas, Size) paint, {
  bool opaque = false,
}) async {
  final rec = ui.PictureRecorder();
  final canvas = Canvas(rec);
  paint(canvas, Size(w.toDouble(), h.toDouble()));
  final image = await rec.endRecording().toImage(w, h);
  final data =
      await image.toByteData(format: ui.ImageByteFormat.rawStraightRgba);
  final png = _encodePng(data!.buffer.asUint8List(), w, h, alpha: !opaque);
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(png);
  // ignore: avoid_print
  print('yazıldı: $path (${w}x$h)');
}

/// Küçük bir PNG kodlayıcı: RGBA (renk tipi 6) ya da alfasız RGB (renk tipi 2).
/// Play Store öne çıkan görseli alfa kanalsız olmalı.
Uint8List _encodePng(Uint8List rgba, int w, int h, {required bool alpha}) {
  final ch = alpha ? 4 : 3;
  final raw = BytesBuilder();
  for (var y = 0; y < h; y++) {
    raw.addByte(0); // filtre: yok
    for (var x = 0; x < w; x++) {
      final i = (y * w + x) * 4;
      raw.add(rgba.sublist(i, i + ch));
    }
  }
  final out = BytesBuilder()
    ..add([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
  void chunk(String type, List<int> data) {
    final t = type.codeUnits;
    out.add(_u32(data.length));
    out.add(t);
    out.add(data);
    out.add(_u32(_crc32([...t, ...data])));
  }

  chunk('IHDR', [..._u32(w), ..._u32(h), 8, alpha ? 6 : 2, 0, 0, 0]);
  chunk('IDAT', ZLibCodec(level: 9).encode(raw.takeBytes()));
  chunk('IEND', const []);
  return out.takeBytes();
}

List<int> _u32(int v) =>
    [(v >> 24) & 0xFF, (v >> 16) & 0xFF, (v >> 8) & 0xFF, v & 0xFF];

final _crcTable = List<int>.generate(256, (n) {
  var c = n;
  for (var k = 0; k < 8; k++) {
    c = (c & 1) != 0 ? 0xEDB88320 ^ (c >> 1) : c >> 1;
  }
  return c;
});

int _crc32(List<int> bytes) {
  var c = 0xFFFFFFFF;
  for (final b in bytes) {
    c = _crcTable[(c ^ b) & 0xFF] ^ (c >> 8);
  }
  return c ^ 0xFFFFFFFF;
}
