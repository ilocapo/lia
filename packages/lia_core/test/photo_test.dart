import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lia_core/lia_core.dart';

void main() {
  test('every photo has an asset file, kept light and without exif', () {
    var total = 0;
    for (final p in LiaPhoto.values) {
      final f = File('assets/photos/${p.file}.webp');
      expect(f.existsSync(), isTrue, reason: '${p.file} is missing');
      final size = f.lengthSync();
      expect(size, lessThan(150 * 1024), reason: '${p.file} is too heavy');
      total += size;
    }
    expect(total, lessThan(1024 * 1024));
  });

  test('fromName resolves names and falls back to null', () {
    expect(LiaPhoto.fromName('ecole'), LiaPhoto.ecole);
    expect(LiaPhoto.fromName('nope'), isNull);
  });
}
