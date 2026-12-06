// Oyunun ses efektlerini sıfırdan sentezler ve assets/sounds/ altına
// 16-bit mono PCM WAV olarak yazar. Hiçbir dış ses kaynağı kullanılmaz.
//
// Çalıştırma:  dart run tool/gen_sounds.dart
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

const rate = 44100;

void main() {
  final dir = Directory('assets/sounds')..createSync(recursive: true);

  // Yumuşak "pop": hızla yükselen bir sinüs, kısa ve sönümlü.
  write(
      dir,
      'place.wav',
      synth(0.09, (t) {
        final f = 520 + 900 * t / 0.09;
        return sin(2 * pi * f * t) * env(t, 0.004, 0.09, 30);
      }));

  // Zincir adımları: pentatonik gamda yükselen, çan benzeri tonlar.
  const notes = [659.25, 783.99, 880.0, 1046.5, 1318.5]; // E5 G5 A5 C6 E6
  for (var i = 0; i < notes.length; i++) {
    final f = notes[i];
    write(
        dir,
        'merge${i + 1}.wav',
        synth(0.32, (t) {
          final body = sin(2 * pi * f * t) +
              0.35 * sin(2 * pi * f * 2 * t) * exp(-t * 18) +
              0.15 * sin(2 * pi * f * 3.01 * t) * exp(-t * 25);
          return 0.75 * body * env(t, 0.003, 0.32, 9);
        }));
  }

  // Cep: iki notalı minik "tık".
  write(
      dir,
      'hold.wav',
      synth(0.12, (t) {
        final f = t < 0.05 ? 880.0 : 1174.66;
        final local = t < 0.05 ? t : t - 0.05;
        return 0.6 * sin(2 * pi * f * t) * env(local, 0.002, 0.07, 45);
      }));

  // Buton dokunuşu: çok kısa, yumuşak.
  write(
      dir,
      'tap.wav',
      synth(0.06, (t) {
        return 0.5 * sin(2 * pi * 740 * t) * env(t, 0.002, 0.06, 60);
      }));

  // Oyun sonu: inen, nazik bir akor (A minör → F majör hissi).
  write(
      dir,
      'gameover.wav',
      synth(1.4, (t) {
        const first = [440.0, 523.25, 659.25];
        const second = [349.23, 440.0, 523.25];
        final chord = t < 0.45 ? first : second;
        final local = t < 0.45 ? t : t - 0.45;
        final len = t < 0.45 ? 0.45 : 0.95;
        var s = 0.0;
        for (final f in chord) {
          s += sin(2 * pi * f * t) + 0.2 * sin(2 * pi * f * 2 * t);
        }
        return 0.28 * s * env(local, 0.02, len, t < 0.45 ? 5 : 3.2);
      }));

  // Yeni rekor: hızlı yükselen arpej.
  write(
      dir,
      'record.wav',
      synth(0.9, (t) {
        const arp = [523.25, 659.25, 783.99, 1046.5];
        final step = min((t / 0.11).floor(), arp.length - 1);
        final local = t - step * 0.11;
        final f = arp[step];
        final len = step == arp.length - 1 ? 0.57 : 0.11;
        return 0.55 *
            (sin(2 * pi * f * t) + 0.3 * sin(2 * pi * f * 2 * t)) *
            env(local, 0.003, len, step == arp.length - 1 ? 6 : 14);
      }));

  // Geri al: inen, yumuşak iki nota ("geri sar" hissi).
  write(dir, 'undo.wav', synth(0.26, (t) {
    final f = 990 - 520 * min(1.0, t / 0.2);
    return 0.6 *
        (sin(2 * pi * f * t) + 0.25 * sin(2 * pi * f * 2 * t)) *
        env(t, 0.004, 0.26, 10);
  }));

  // Kurtarma: üç parlak "pıt" ve hafif yükselen kuyruk.
  write(dir, 'rescue.wav', synth(0.7, (t) {
    const pops = [0.0, 0.09, 0.18];
    const freqs = [1046.5, 1318.5, 1568.0];
    var s = 0.0;
    for (var i = 0; i < pops.length; i++) {
      final local = t - pops[i];
      if (local < 0) continue;
      s += sin(2 * pi * freqs[i] * t) * env(local, 0.002, 0.5, 11);
    }
    final shimmer = sin(2 * pi * (1800 + 900 * t) * t) * env(t, 0.05, 0.7, 6);
    return 0.45 * s + 0.12 * shimmer;
  }));

  stdout.writeln('Sesler ${dir.path} klasörüne yazıldı.');
}

/// Kısa atak, üstel sönüm ve sonda tıkırtısız kapanış.
double env(double t, double attack, double length, double decay) {
  if (t < 0 || t > length) return 0;
  final a = t < attack ? t / attack : 1.0;
  final release = min(1.0, (length - t) / 0.01);
  return a * exp(-t * decay) * release;
}

Float64List synth(double seconds, double Function(double t) f) {
  final n = (seconds * rate).round();
  final out = Float64List(n);
  for (var i = 0; i < n; i++) {
    out[i] = f(i / rate);
  }
  return out;
}

void write(Directory dir, String name, Float64List samples) {
  var peak = 0.0;
  for (final s in samples) {
    peak = max(peak, s.abs());
  }
  final gain = peak > 0 ? 0.85 / peak : 1.0;
  final data = ByteData(44 + samples.length * 2);
  void str(int o, String s) {
    for (var i = 0; i < s.length; i++) {
      data.setUint8(o + i, s.codeUnitAt(i));
    }
  }

  str(0, 'RIFF');
  data.setUint32(4, 36 + samples.length * 2, Endian.little);
  str(8, 'WAVE');
  str(12, 'fmt ');
  data.setUint32(16, 16, Endian.little);
  data.setUint16(20, 1, Endian.little); // PCM
  data.setUint16(22, 1, Endian.little); // mono
  data.setUint32(24, rate, Endian.little);
  data.setUint32(28, rate * 2, Endian.little);
  data.setUint16(32, 2, Endian.little);
  data.setUint16(34, 16, Endian.little);
  str(36, 'data');
  data.setUint32(40, samples.length * 2, Endian.little);
  for (var i = 0; i < samples.length; i++) {
    final v = (samples[i] * gain * 32767).round().clamp(-32768, 32767);
    data.setInt16(44 + i * 2, v, Endian.little);
  }
  File('${dir.path}/$name').writeAsBytesSync(data.buffer.asUint8List());
}
