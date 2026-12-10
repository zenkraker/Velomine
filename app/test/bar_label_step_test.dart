import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/widgets/chart_chrome.dart';

void main() {
  test('barLabelStep_ShouldBeThree_WhenCompactAndBarsAreWide', () {
    expect(barLabelStep(slot: 100, compact: true), 3);
  });

  test('barLabelStep_ShouldBeTwo_WhenMediumOrWider', () {
    expect(barLabelStep(slot: 100, compact: false), 2);
  });

  test('barLabelStep_ShouldGrow_WhenBarsAreNarrow', () {
    expect(barLabelStep(slot: 10, compact: false), 5);
  });
}
