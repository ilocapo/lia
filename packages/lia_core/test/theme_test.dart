import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lia_core/lia_core.dart';

void main() {
  test('light and dark tokens match the design table', () {
    expect(LiaColors.light.paper, const Color(0xFFFFFFFF)); // fond blanc
    expect(LiaColors.dark.paper, const Color(0xFF17140F)); // nuit sombre
    expect(LiaColors.light.sun, const Color(0xFFF5B02E)); // mangue
    expect(LiaColors.light.ink, const Color(0xFF1F1B16)); // brun nuit
    expect(LiaColors.light.sun, LiaColors.dark.sun);
    expect(LiaTheme.light().extension<LiaColors>(), LiaColors.light);
    expect(LiaTheme.dark().extension<LiaColors>(), LiaColors.dark);
  });

  test('text size levels follow the prototype zoom', () {
    // Brand book: 17 px, 20 px and 26 px body text.
    expect(TextSizeLevel.values.map((l) => (l.factor * 17).round()), [
      17,
      20,
      26,
    ]);
  });

  testWidgets('the in-app text size multiplies the system size', (
    tester,
  ) async {
    late double scaled;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
        child: LiaTextScale(
          level: TextSizeLevel.large,
          child: Builder(
            builder: (context) {
              scaled = MediaQuery.textScalerOf(context).scale(10);
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    expect(scaled, closeTo(10 * 1.5 * 20 / 17, 0.001));
  });

  testWidgets('the knot and the thread render', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: LiaTheme.light(),
        home: const Column(
          children: [
            Knot(width: 40),
            ThreadProgress(have: 12, want: 30, semanticsLabel: '12 sur 30'),
          ],
        ),
      ),
    );
    expect(find.byType(Knot), findsOneWidget);
    expect(find.bySemanticsLabel('12 sur 30'), findsOneWidget);
  });
}
