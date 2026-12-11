import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

void main() {
  const sampleRate = 22050;
  const sounds = <String, List<(double, double)>>{
    'star': [(880, .07), (1320, .11)],
    'coin': [(990, .06), (1480, .10)],
    'diamond': [(660, .07), (990, .07), (1320, .12)],
    'heart': [(520, .12), (760, .14)],
    'fire': [(180, .12), (120, .18)],
    'win': [(523, .10), (659, .10), (784, .10), (1047, .24)],
    'game_over': [(392, .14), (330, .14), (262, .28)],
  };

  final directory = Directory('assets/audio')..createSync(recursive: true);
  for (final sound in sounds.entries) {
    final sampleCount = sound.value.fold<int>(
      0,
      (total, note) => total + (sampleRate * note.$2).round(),
    );
    final bytes = Uint8List(44 + sampleCount * 2);
    final header = ByteData.sublistView(bytes);
    _writeAscii(bytes, 0, 'RIFF');
    header.setUint32(4, bytes.length - 8, Endian.little);
    _writeAscii(bytes, 8, 'WAVE');
    _writeAscii(bytes, 12, 'fmt ');
    header
      ..setUint32(16, 16, Endian.little)
      ..setUint16(20, 1, Endian.little)
      ..setUint16(22, 1, Endian.little)
      ..setUint32(24, sampleRate, Endian.little)
      ..setUint32(28, sampleRate * 2, Endian.little)
      ..setUint16(32, 2, Endian.little)
      ..setUint16(34, 16, Endian.little);
    _writeAscii(bytes, 36, 'data');
    header.setUint32(40, sampleCount * 2, Endian.little);

    var offset = 44;
    for (final note in sound.value) {
      final noteSamples = (sampleRate * note.$2).round();
      for (var sample = 0; sample < noteSamples; sample++) {
        final envelope =
            math.min(1.0, sample / 180) *
            math.max(0.0, 1 - sample / noteSamples);
        final value =
            (12000 *
                    envelope *
                    math.sin(2 * math.pi * note.$1 * sample / sampleRate))
                .round();
        header.setInt16(offset, value, Endian.little);
        offset += 2;
      }
    }
    File('${directory.path}/${sound.key}.wav').writeAsBytesSync(bytes);
  }
}

void _writeAscii(Uint8List bytes, int offset, String value) {
  for (var i = 0; i < value.length; i++) {
    bytes[offset + i] = value.codeUnitAt(i);
  }
}
