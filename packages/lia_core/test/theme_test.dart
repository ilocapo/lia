import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lia_core/lia_core.dart';

void main() {
  test('light and dark tokens match the design table', () {
    expect(LiaColors.light.paper, const Color(0xFFF4F4F0));
    expect(LiaColors.dark.paper, const Color(0xFF111412));
    expect(LiaColors.light.sun, LiaColors.dark.sun);
    expect(LiaTheme.light().extension<LiaColors>(), LiaColors.light);
    expect(LiaTheme.dark().extension<LiaColors>(), LiaColors.dark);
  });

  test('text size levels follow the prototype zoom', () {
    expect(TextSizeLevel.values.map((l) => l.factor), [1, 1.1, 1.22]);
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
    expect(scaled, closeTo(16.5, 0.001));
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
