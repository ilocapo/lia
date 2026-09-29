import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lia_core/lia_core.dart';

void main() {
  testWidgets('icons take their size from the IconTheme', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: IconTheme(
          data: IconThemeData(size: 32),
          child: Center(
            child: LiaIcon(LiaIconPaths.house, semanticLabel: 'Accueil'),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(LiaIcon)), const Size(32, 32));
    expect(find.bySemanticsLabel('Accueil'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
