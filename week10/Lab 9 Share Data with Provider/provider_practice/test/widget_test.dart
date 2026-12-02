import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider_practice/main.dart' as app;

void main() {
  testWidgets('adds three items, deletes the middle item and returns to empty',
      (tester) async {
    app.main();
    await tester.pumpAndSettle();
    expect(find.text('My Items (0)'), findsOneWidget);
    for (final name in ['Notebook', 'Pencil', 'Sketchbook']) {
      await tester.tap(find.byTooltip('Add item'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), name);
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
    }
    expect(find.text('My Items (3)'), findsOneWidget);
    var remaining = 3;
    for (final name in ['Pencil', 'Notebook', 'Sketchbook']) {
      await tester.tap(find.byTooltip('Delete $name'));
      await tester.pumpAndSettle();
      expect(find.text(name), findsNothing);
      expect(find.text('My Items (${--remaining})'), findsOneWidget);
    }
    expect(find.text('No items yet. Tap + to add one.'), findsOneWidget);
  });
}
