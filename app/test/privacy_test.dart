import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/saved_mark_view_model.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

/// Whether the app-level "Saved." mark is showing.
bool savedMarkVisible(WidgetTester tester) =>
    containerOf(tester).read(savedMarkViewModelProvider);

/// Leaves whatever field has the focus, the way a rider taps away from it.
Future<void> leaveField(WidgetTester tester) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await settle(tester);
}

/// Goes back from the privacy screen with a field still focused, the way the back action pops the route.
Future<void> popPrivacy(WidgetTester tester) async {
  Navigator.of(tester.element(find.byKey(const Key('privacy-trim-start'))))
      .pop();
  await settle(tester);
}

const trimError = 'Choose 0 to 5000 metres for each end (0 to 3.1 miles).';
const radiusError =
    'Choose a radius from 200 to 1609 metres (0.1 to 1.0 miles).';

void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  setUp(() async => rider = await server.add('rider@example.com'));

  Future<PrivacyApi> privacyApi() async => PrivacyApi(await server.as(rider));

  Future<PrivacyResponse> privacy(WidgetTester tester) =>
      tester.given(() async => (await (await privacyApi()).getPrivacy())!);

  Iterable<String> saves() =>
      server.client.requests.where((r) => r == 'PUT /api/v1/privacy/settings');

  /// Rider's saved place "Home", 500 m round where the phone says they are.
  Future<String> home(WidgetTester tester) => tester.given(
    () async => (await (await privacyApi()).createPrivacyZone(
      CreatePrivacyZoneRequest(
        name: 'Home',
        latitude: 46.0,
        longitude: 11.0,
        radiusM: 500,
      ),
    ))!.id,
  );

  Future<void> openPrivacy(
    WidgetTester tester, {
    Size size = const Size(1000, 2400),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(
      tester,
      server,
      as: rider,
      locationService: FakeLocationService((latitude: 46.0, longitude: 11.0)),
    );
    await openAccount(tester, 'profile');
    await settle(tester);
    await tester.ensureVisible(find.byKey(const Key('profile-ride-privacy')));
    await tapAndSettle(tester, find.byKey(const Key('profile-ride-privacy')));
  }

  testWidgets('PrivacyScreen_ShouldNotOverflow_WhenWidthIs390And1300', (
    tester,
  ) async {
    final id = await home(tester);
    await openPrivacy(tester, size: const Size(390, 2400));

    await atWidths(tester, [390, 1300], (_) async {
      expect(find.byKey(Key('privacy-zone-$id')), findsOneWidget);
      // The place says what the radius is, in the mock-up's words.
      expect(find.text('Radius 500 m'), findsOneWidget);
    });
  });

  testWidgets(
    'PrivacyScreen_ShouldSaveTheTrimAndShowTheMark_WhenTheMemberLeavesTheField',
    (tester) async {
      await openPrivacy(tester);

      await tester.enterText(
        find.byKey(const Key('privacy-trim-start')),
        '500',
      );
      await leaveField(tester);

      expect((await privacy(tester)).trimStartM, 500);
      expect(find.text('Saved.'), findsOneWidget);

      // The mark goes on its own once the two seconds have passed.
      await tester.pump(const Duration(seconds: 3));
      expect(savedMarkVisible(tester), isFalse);
    },
  );

  testWidgets('PrivacyScreen_ShouldSaveOnDone_WhenTheMemberPressesDone', (
    tester,
  ) async {
    await openPrivacy(tester);

    await tester.enterText(find.byKey(const Key('privacy-trim-end')), '300');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);

    expect((await privacy(tester)).trimEndM, 300);
    expect(savedMarkVisible(tester), isTrue);
  });

  testWidgets(
    'PrivacyScreen_ShouldSendNothing_WhenTheFieldIsLeftUnchangedEitherWay',
    (tester) async {
      await openPrivacy(tester);

      await tester.tap(find.byKey(const Key('privacy-trim-start')));
      await leaveField(tester);
      expect(savedMarkVisible(tester), isFalse);
      // Nor when the screen closes with the field still focused.
      await tester.tap(find.byKey(const Key('privacy-trim-start')));
      await popPrivacy(tester);

      expect(saves(), isEmpty);
    },
  );

  testWidgets(
    'PrivacyScreen_ShouldNotResendTheRoundedTrim_WhenUnitsAreImperial',
    (tester) async {
      rider = await tester.given(
        () => server.add('rider@example.com', units: 'imperial'),
      );
      // 500 m is shown as 0.3 mi; leaving that field must not write 483 m instead.
      await tester.given(
        () async => (await privacyApi()).updatePrivacy(
          UpdatePrivacyRequest(trimStartM: 500, trimEndM: 0),
        ),
      );
      await openPrivacy(tester);

      await tester.tap(find.byKey(const Key('privacy-trim-start')));
      await leaveField(tester);

      expect(saves(), isEmpty);
      expect((await privacy(tester)).trimStartM, 500);
    },
  );

  testWidgets('PrivacyScreen_ShouldHideTheMark_WhenTheSaveFails', (
    tester,
  ) async {
    await openPrivacy(tester);
    server.client.failing.add('/api/v1/privacy/settings');

    await tester.enterText(find.byKey(const Key('privacy-trim-start')), '500');
    await leaveField(tester);

    expect(savedMarkVisible(tester), isFalse);
    expect((await privacy(tester)).trimStartM, 0);
    // What the member typed stays in the field so they can fix it.
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('privacy-trim-start')))
          .controller!
          .text,
      '500',
    );
  });

  testWidgets('PrivacyScreen_ShouldSaveTheTrim_WhenLeftWhileStillTyping', (
    tester,
  ) async {
    await openPrivacy(tester);

    // The field still has the focus when the member goes back: the typed trim is saved on the way out.
    await tester.enterText(find.byKey(const Key('privacy-trim-start')), '500');
    await popPrivacy(tester);

    expect((await privacy(tester)).trimStartM, 500);
    expect(saves(), hasLength(1));
  });

  testWidgets(
    'PrivacyScreen_ShouldRefuseAFiveKilometreTrim_WhenLeftWhileStillTyping',
    (tester) async {
      await openPrivacy(tester);

      await tester.enterText(
        find.byKey(const Key('privacy-trim-start')),
        '6000',
      );
      await popPrivacy(tester);

      // Over five kilometres is never sent, even when the member leaves the screen before the field.
      expect(saves(), isEmpty);
      expect((await privacy(tester)).trimStartM, 0);
    },
  );

  testWidgets(
    'PrivacyScreen_ShouldSendOnce_WhenFocusLeftBeforeTheScreenCloses',
    (tester) async {
      await openPrivacy(tester);

      await tester.enterText(
        find.byKey(const Key('privacy-trim-start')),
        '500',
      );
      await leaveField(tester);
      await popPrivacy(tester);

      // The field was saved when it was left; leaving the screen does not send it again.
      expect(saves(), hasLength(1));
      expect((await privacy(tester)).trimStartM, 500);
    },
  );

  testWidgets(
    'PrivacyScreen_ShouldRemoveAZoneOnlyOnceConfirmed_WhenTheMemberDeletesIt',
    (tester) async {
      final id = await home(tester);
      await openPrivacy(tester);
      Future<void> askToDelete() async {
        await tester.ensureVisible(find.byKey(Key('privacy-zone-actions-$id')));
        await tapAndSettle(tester, find.byKey(Key('privacy-zone-actions-$id')));
        await tapAndSettle(tester, find.byKey(Key('privacy-zone-delete-$id')));
      }

      // It asks first, and cancelling keeps the place.
      await askToDelete();
      expect(find.byType(AlertDialog), findsOneWidget);
      await tapAndSettle(tester, find.text('Cancel'));
      expect((await privacy(tester)).zones, hasLength(1));

      await askToDelete();
      await tapAndSettle(
        tester,
        find.byKey(const Key('confirm-privacy-zone-delete')),
      );

      expect((await privacy(tester)).zones, isEmpty);
    },
  );

  testWidgets('PrivacyScreen_ShouldRefuseAFiveKilometreTrim_WhenLeft', (
    tester,
  ) async {
    await openPrivacy(tester);

    await tester.enterText(find.byKey(const Key('privacy-trim-start')), '6000');
    await leaveField(tester);

    // Over five kilometres is refused before the server is asked: nothing is sent and no mark shows.
    expect(find.text(trimError), findsOneWidget);
    expect(saves(), isEmpty);
    expect(savedMarkVisible(tester), isFalse);
  });

  testWidgets('PrivacyScreen_ShouldSaveEachTrimOnItsOwn_WhenLeft', (
    tester,
  ) async {
    await openPrivacy(tester);

    await tester.enterText(find.byKey(const Key('privacy-trim-start')), '500');
    await leaveField(tester);
    await tester.enterText(find.byKey(const Key('privacy-trim-end')), '300');
    await leaveField(tester);

    // Each save sends the trim that was edited and the other one as the account holds it.
    final saved = await privacy(tester);
    expect((saved.trimStartM, saved.trimEndM), (500, 300));
    expect(saves(), hasLength(2));
  });

  testWidgets('PrivacyScreen_ShouldClearTheError_WhenTheTrimIsFixed', (
    tester,
  ) async {
    await openPrivacy(tester);

    await tester.enterText(find.byKey(const Key('privacy-trim-start')), '6000');
    await leaveField(tester);
    expect(find.text(trimError), findsOneWidget);

    await tester.enterText(find.byKey(const Key('privacy-trim-start')), '500');
    await leaveField(tester);

    expect(find.text(trimError), findsNothing);
    expect((await privacy(tester)).trimStartM, 500);
  });

  testWidgets(
    'PrivacyZoneDialog_ShouldTurnMilesIntoSafeMetres_WhenUnitsAreImperial',
    (tester) async {
      rider = await tester.given(
        () => server.add('rider@example.com', units: 'imperial'),
      );
      await openPrivacy(tester);
      await tester.ensureVisible(find.byKey(const Key('privacy-add-zone')));
      await tapAndSettle(tester, find.byKey(const Key('privacy-add-zone')));
      await tapAndSettle(tester, find.byKey(const Key('location-use')));
      await tester.enterText(
        find.byKey(const Key('privacy-zone-name')),
        'Home',
      );

      Future<void> typeRadius(String value) async {
        await tester.enterText(
          find.byKey(const Key('privacy-zone-radius')),
          value,
        );
        await tapAndSettle(tester, find.byKey(const Key('privacy-zone-save')));
      }

      // 0.12 mi is 193 m, under the legal 200 m floor, so it is refused and nothing is saved.
      await typeRadius('0.12');
      expect(find.text(radiusError), findsOneWidget);
      expect((await privacy(tester)).zones, isEmpty);

      // 2 mi is 3219 m, over the 1609 m ceiling, so it is refused too.
      await typeRadius('2');
      expect(find.text(radiusError), findsOneWidget);
      expect((await privacy(tester)).zones, isEmpty);

      // 0.2 mi is 322 m: inside the range, and stored in metres.
      await typeRadius('0.2');
      expect((await privacy(tester)).zones.single.radiusM, 322);
      // The saved place has its own Save button, so it shows no mark.
      expect(savedMarkVisible(tester), isFalse);
    },
  );

  testWidgets(
    'PrivacyZoneDialog_ShouldKeepSaveInactive_UntilANameOrRadiusIsChanged',
    (tester) async {
      await openPrivacy(tester);

      bool saveEnabled() =>
          tester
              .widget<FilledButton>(find.byKey(const Key('privacy-zone-save')))
              .onPressed !=
          null;

      await tester.ensureVisible(find.byKey(const Key('privacy-add-zone')));
      await tapAndSettle(tester, find.byKey(const Key('privacy-add-zone')));
      await tapAndSettle(tester, find.byKey(const Key('location-use')));

      expect(saveEnabled(), isFalse);

      await tester.enterText(
        find.byKey(const Key('privacy-zone-name')),
        'Home',
      );
      await tester.pumpAndSettle();
      expect(saveEnabled(), isTrue);

      await tester.enterText(find.byKey(const Key('privacy-zone-name')), '');
      await tester.pumpAndSettle();
      expect(saveEnabled(), isFalse);

      await tester.enterText(
        find.byKey(const Key('privacy-zone-radius')),
        '600',
      );
      await tester.pumpAndSettle();
      expect(saveEnabled(), isTrue);

      await tester.enterText(
        find.byKey(const Key('privacy-zone-radius')),
        '500',
      );
      await tester.pumpAndSettle();
      expect(saveEnabled(), isFalse);
    },
  );
}
