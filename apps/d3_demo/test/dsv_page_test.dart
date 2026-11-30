// Original code, not ported from D3: DSV playground interaction tests.
import 'package:d3_demo/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('DSV edits, inference, delimiters and presets', (tester) async {
    await tester.pumpWidget(const D3DemoApp(initialTab: 16));
    await tester.pumpAndSettle();
    expect(find.text('DSV playground'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('dsv.input')),
      'name,amount\n"Doe, Jane",42',
    );
    await tester.pump();
    expect(find.text('1 rows · 2 columns'), findsOneWidget);
    expect(find.text('number'), findsOneWidget);
    expect(find.text('Doe, Jane'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('dsv.autoType')));
    await tester.pumpAndSettle();
    expect(find.text('number'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('dsv.delimiter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pipe').last);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('dsv.input')))
          .controller!
          .text,
      'name,amount\n"Doe, Jane",42',
    );
    await tester.enterText(
      find.byKey(const ValueKey('dsv.input')),
      'name|amount\nDoe, Jane|42',
    );
    await tester.pump();
    expect(find.text('1 rows · 2 columns'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('dsv.preset')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quotes & newlines').last);
    await tester.pumpAndSettle();
    expect(find.text('3 rows · 3 columns'), findsOneWidget);
  });
}
