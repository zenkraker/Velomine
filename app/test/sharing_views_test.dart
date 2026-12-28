import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/features/sharing/sharing_switches.dart';
import 'package:velomine_api/api.dart';

void main() {
  ShareViewResponse view(String who, String what, int minute) =>
      ShareViewResponse(
        viewerName: who,
        what: what,
        at: DateTime.utc(2027, 1, 4, 9, minute),
      );

  test('GroupViews_ShouldMakeOneLineOfAVisit_WhenItsRowsAreClose', () {
    final visits = groupViews([
      view('Marco', 'ride', 40),
      view('Marco', 'plan', 32),
      view('Marco', 'plan', 31),
      view('Giulia', 'summary', 30),
      view('Marco', 'summary', 29),
      view('Marco', 'summary', 5),
    ]);

    expect(
      [for (final visit in visits) (visit.viewer, visit.at.minute)],
      [('Marco', 40), ('Giulia', 30), ('Marco', 29), ('Marco', 5)],
    );
    expect(visits.first.what, {'ride', 'plan'});
  });
}
