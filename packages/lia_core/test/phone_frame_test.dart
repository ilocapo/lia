import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lia_core/lia_core.dart';

Future<Size> _childSize(WidgetTester tester, Size window) async {
  tester.view.physicalSize = window;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  late Size seen;
  await tester.pumpWidget(
    MaterialApp(
      theme: LiaTheme.light(),
      home: LiaPhoneFrame(
        child: Builder(
          builder: (context) {
            seen = MediaQuery.sizeOf(context);
            return const SizedBox.expand(key: Key('page'));
          },
        ),
      ),
    ),
  );
  return seen;
}

void main() {
  testWidgets('on a phone the app fills the screen, unchanged', (tester) async {
    final seen = await _childSize(tester, const Size(390, 800));
    expect(seen, const Size(390, 800));
    expect(tester.getSize(find.byKey(const Key('page'))), const Size(390, 800));
  });

  testWidgets('on a computer the app is a centred phone-width column', (
    tester,
  ) async {
    final seen = await _childSize(tester, const Size(1400, 900));
    expect(seen, const Size(480, 900));
    final rect = tester.getRect(find.byKey(const Key('page')));
    expect(rect.width, 480);
    expect(rect.center.dx, 700);
  });
}
