import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:split_tracker/pace_pattern.dart';
import 'package:split_tracker/pace_review.dart';

void main() {
  test('recognizes steady, accelerating, slowing and uneven splits', () {
    expect(classifySplits(300, 301, 300), PacePattern.steady);
    expect(classifySplits(315, 300, 285), PacePattern.quickening);
    expect(classifySplits(285, 300, 315), PacePattern.slowing);
    expect(classifySplits(300, 275, 300), PacePattern.uneven);
  });

  testWidgets('validates all five 5K splits and clears outdated reviews', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: PaceReview(
          targetSeconds: 300,
          distanceMeters: 5000,
          raceName: '5K',
        ),
      ),
    );
    await tester.ensureVisible(find.text('Analyze pacing'));
    await tester.tap(find.text('Analyze pacing'));
    await tester.pump();
    expect(find.textContaining('Enter a positive time'), findsNWidgets(5));
    final fields = find.byType(TextFormField);
    for (final (index, time) in [
      '5:00',
      '5:00',
      '5:00',
      '4:45',
      '4:30',
    ].indexed) {
      await tester.enterText(fields.at(index), time);
    }
    await tester.ensureVisible(find.text('Analyze pacing'));
    await tester.tap(find.text('Analyze pacing'));
    await tester.pump();
    expect(find.textContaining('Getting faster.'), findsOneWidget);
    expect(
      find.textContaining('9 seconds per kilometer faster'),
      findsOneWidget,
    );
    await tester.ensureVisible(fields.first);
    await tester.enterText(fields.first, '0:00');
    await tester.pump();
    expect(find.text('On-device AI estimate'), findsNothing);
    expect(parseKilometer('0:00'), isNull);
    expect(parseKilometer('3:60'), isNull);
  });
}
