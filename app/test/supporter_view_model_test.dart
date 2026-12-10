import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/failure.dart';
import 'package:velomine/core/providers.dart';
import 'package:velomine/core/saved_mark_view_model.dart';
import 'package:velomine/features/supporter/supporter_view_model.dart';

import 'package:velomine_api/api.dart';

import 'real_server.dart';

/// The supporter ViewModel, without BuildContext, against the real server.
void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  setUp(() async => rider = await server.add('rider@example.com', name: 'Ada'));

  /// The member activated a licence before, from another device.
  Future<void> holdsALicence() async {
    final licence = await server.supporterKey('Ada');
    await SupporterApi(await server.as(rider))
        .activateSupporter(ActivateSupporterRequest(key: licence.key));
  }

  /// Signs in and waits for the first status load the ViewModel starts.
  Future<ProviderContainer> signedIn() async {
    final session = server.session(tokenStore: await server.signedIn(rider));
    await session.restore();
    final container = ProviderContainer(
      overrides: [sessionProvider.overrideWith((ref) => session)],
    );
    addTearDown(container.dispose);
    // A listener keeps the kept-alive ViewModel alive, then its first load runs.
    container.listen(supporterViewModelProvider, (_, _) {});
    while (container.read(supporterViewModelProvider).load.result == null) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    return container;
  }

  test('SupporterViewModel_ShouldHoldNoLicence_WhenTheMemberHasNone', () async {
    final container = await signedIn();
    final state = container.read(supporterViewModelProvider);
    expect(state.riderLicence, isNull);
    expect(state.badgeShown, isFalse);
    expect(state.becomeSupporter, isTrue);
  });

  test(
    'SupporterViewModel_ShouldHoldTheLicence_WhenActivationSucceeds',
    () async {
      final licence = await server.supporterKey('Ada');
      final container = await signedIn();
      final activated = await container
          .read(supporterViewModelProvider.notifier)
          .activate(licence.key);
      final state = container.read(supporterViewModelProvider);
      expect(activated, isTrue);
      expect(state.riderLicence?.holder, 'Ada');
      expect(state.riderLicence?.serial, licence.serial);
      expect(state.badgeShown, isTrue);
      expect(state.becomeSupporter, isFalse);
    },
  );

  test(
    'SupporterViewModel_ShouldCarryTheFailure_WhenTheKeyIsRefused',
    () async {
      final container = await signedIn();
      final activated = await container
          .read(supporterViewModelProvider.notifier)
          .activate('not-a-key');
      final state = container.read(supporterViewModelProvider);
      expect(activated, isFalse);
      expect(state.activate.failure?.kind, FailureKind.rejected);
      expect(state.riderLicence, isNull);
    },
  );

  test(
    'SupporterViewModel_ShouldHideAndShowAgain_WhenTheBadgeIsSwitched',
    () async {
      await holdsALicence();
      final container = await signedIn();
      final notifier = container.read(supporterViewModelProvider.notifier);
      expect(container.read(supporterViewModelProvider).badgeShown, isTrue);

      await notifier.setHidden(true);
      expect(container.read(supporterViewModelProvider).badgeShown, isFalse);
      final status = await SupporterApi(await server.as(rider))
          .getSupporterStatus();
      expect(status!.rider!.hidden, isTrue);

      await notifier.setHidden(false);
      expect(container.read(supporterViewModelProvider).badgeShown, isTrue);
    },
  );

  test('SupporterViewModel_ShouldShowSavedMark_WhenBadgeIsHiddenAndHideItWhenSaveFails', () async {
    await holdsALicence();
    final container = await signedIn();
    final notifier = container.read(supporterViewModelProvider.notifier);
    final mark = container.read(savedMarkViewModelProvider.notifier);
    expect(container.read(savedMarkViewModelProvider), isFalse);

    await notifier.setHidden(true);
    expect(container.read(savedMarkViewModelProvider), isTrue);
    await Future<void>.delayed(const Duration(seconds: 3));
    expect(container.read(savedMarkViewModelProvider), isFalse);

    server.client.failing.add('/api/v1/supporter/hidden');
    mark.show();
    await notifier.setHidden(false);
    expect(container.read(savedMarkViewModelProvider), isFalse);
  });

  test(
    'SupporterViewModel_ShouldReportFailure_WhenTheServerCannotBeReached',
    () async {
      final container = await signedIn();
      server.client.unreachable = true;
      final notifier = container.read(supporterViewModelProvider.notifier);
      await notifier.load();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(
        container.read(supporterViewModelProvider).load.failure?.kind,
        FailureKind.rejected,
      );
    },
  );
}
