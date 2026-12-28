import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/widgets/chart_chrome.dart';

void main() {
  test('barLabelStep_ShouldFollowTheWindowAndTheBarWidth_WhenAsked', () {
    expect(barLabelStep(slot: 100, compact: true), 3);
    expect(barLabelStep(slot: 100, compact: false), 2);
    // Narrow bars leave room for fewer labels.
    expect(barLabelStep(slot: 10, compact: false), 5);
  });
}
