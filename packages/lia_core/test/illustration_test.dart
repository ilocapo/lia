import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lia_core/lia_core.dart';

void main() {
  test('every illustration has its image in the package', () {
    for (final v in LiaIllustration.values) {
      expect(
        File('assets/illustrations/${v.file}.webp').existsSync(),
        isTrue,
        reason: v.file,
      );
    }
    for (var i = 1; i <= 5; i++) {
      expect(File('assets/illustrations/guide-$i.webp').existsSync(), isTrue);
    }
  });

  test('names stored before the brand kit still find a drawing', () {
    expect(LiaIllustration.fromName('hygiene'), LiaIllustration.lingeSavon);
    expect(LiaIllustration.fromName('numerique'), LiaIllustration.ordinateur);
    expect(LiaIllustration.fromName('savoir'), LiaIllustration.livre);
    expect(LiaIllustration.fromName('mains'), LiaIllustration.lienColis);
    expect(LiaIllustration.fromName('sandales'), LiaIllustration.sandales);
    expect(LiaIllustration.fromName('t-shirt'), LiaIllustration.tShirt);
    expect(LiaIllustration.fromName('inconnu'), LiaIllustration.cahier);
    expect(LiaIllustration.fromName(null), LiaIllustration.cahier);
  });
}
