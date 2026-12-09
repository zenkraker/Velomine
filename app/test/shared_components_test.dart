import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine/core/confirm.dart';
import 'package:velomine/core/placeholder_block.dart';
import 'package:velomine/core/theme.dart';
import 'package:velomine/core/tokens.dart';
import 'package:velomine/core/widgets/bottom_action_bar.dart';
import 'package:velomine/core/widgets/chip_ground.dart';
import 'package:velomine/core/widgets/empty_state.dart';
import 'package:velomine/core/widgets/error_state.dart';
import 'package:velomine/core/widgets/filter_menu.dart';
import 'package:velomine/core/widgets/kit_icon_button.dart';
import 'package:velomine/core/widgets/page_menu.dart';
import 'package:velomine/core/widgets/page_scaffold.dart';
import 'package:velomine/core/widgets/segmented_control.dart';
import 'package:velomine/l10n/generated/app_localizations.dart';

import 'fake_server.dart';

Widget host(Widget child, {ThemeData? theme}) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: theme ?? nightTheme(),
  home: Scaffold(body: child),
);

void main() {
  for (final (name, width) in [('phone', 390.0), ('wide', 1300.0)]) {
    testWidgets(
      'PageScaffold_ShouldOrderTheHeaderActionMenuBellProfile_When${name}Window',
      (tester) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            theme: nightTheme(),
            home: PageHeaderScope(
              showOnPhone: true,
              trailing: const [
                SizedBox(key: Key('bell'), width: 48, height: 48),
                SizedBox(key: Key('profile'), width: 48, height: 48),
              ],
              child: Scaffold(
                body: PageScaffold(
                  title: 'Logbook',
                  primaryAction: const SizedBox(
                    key: Key('action'),
                    width: 48,
                    height: 48,
                  ),
                  menu: const SizedBox(key: Key('menu'), width: 48, height: 48),
                  children: const [SizedBox(height: 80)],
                ),
              ),
            ),
          ),
        );

        final xs = [
          for (final k in ['action', 'menu', 'bell', 'profile'])
            tester.getTopLeft(find.byKey(Key(k))).dx,
        ];
        expect(xs, orderedEquals([...xs]..sort()));
        expect(xs.toSet(), hasLength(4));
      },
    );
  }

  testWidgets('OutlinedButton_ShouldHaveHairlineOutline_WhenSecondary', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(OutlinedButton(onPressed: () {}, child: const Text('Cancel'))),
    );
    final style = Theme.of(tester.element(find.byType(OutlinedButton)))
        .outlinedButtonTheme
        .style!;
    final scheme = nightTheme().colorScheme;
    expect(style.side!.resolve({}), BorderSide(color: scheme.outlineVariant));
    expect(style.backgroundColor!.resolve({}), Colors.transparent);
    expect(
      style.backgroundColor!.resolve({WidgetState.hovered}),
      VelomineColors.night.cardRaised,
    );
    expect(tester.getSize(find.byType(OutlinedButton)).height, 48);
  });

  testWidgets('ChoiceChip_ShouldHaveHairlineAndMutedText_WhenNotSelected', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        ChoiceChip(
          label: const Text('All'),
          selected: false,
          onSelected: (_) {},
        ),
      ),
    );
    final chip = Theme.of(tester.element(find.byType(ChoiceChip))).chipTheme;
    expect(
      chip.side,
      BorderSide(color: nightTheme().colorScheme.outlineVariant),
    );
  });

  testWidgets('SegmentedControl_ShouldSitOnTheRaisedGround_WhenDrawn', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        SegmentedControl<int>(
          segments: const [
            ButtonSegment(value: 1, label: Text('One')),
            ButtonSegment(value: 2, label: Text('Two')),
          ],
          selected: 1,
          onChanged: (_) {},
        ),
      ),
    );
    final box = tester.widgetList<DecoratedBox>(
      find.descendant(
        of: find.byType(SegmentedControl<int>),
        matching: find.byType(DecoratedBox),
      ),
    );
    expect(
      box.any(
        (b) =>
            b.decoration is BoxDecoration &&
            (b.decoration as BoxDecoration).color ==
                VelomineColors.night.cardRaised,
      ),
      isTrue,
    );
  });

  testWidgets('FilterMenu_ShouldOpenARaisedRoundedPanel_WhenTapped', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        FilterMenu<String>(
          buttonKey: const Key('f'),
          keyPrefix: 'f-',
          name: 'Source',
          options: const [('a', 'All'), ('b', 'Mine')],
          selected: 'a',
          onSelected: (_) {},
        ),
      ),
    );
    expect(find.text('Source:'), findsOneWidget);
    await tester.tap(find.byKey(const Key('f')));
    await tester.pumpAndSettle();
    final panel = tester.widget<Material>(
      find
          .ancestor(
            of: find.byKey(const Key('f-b')),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(panel.color, VelomineColors.night.cardRaised);
    expect(
      (panel.shape as RoundedRectangleBorder).borderRadius,
      BorderRadius.circular(AppRadius.medium),
    );
    expect(tester.getSize(find.byKey(const Key('f-b'))).height, 48);
  });

  testWidgets('PageMenu_ShouldUseTheRaisedPanel_WhenOpened', (tester) async {
    await tester.pumpWidget(
      host(
        PageMenu(
          buttonKey: const Key('m'),
          entries: [
            PageMenuEntry(
              key: const Key('e'),
              label: 'Edit',
              onSelected: () {},
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('m')));
    await tester.pumpAndSettle();
    final panel = tester.widget<Material>(
      find
          .ancestor(
            of: find.byKey(const Key('e')),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(panel.color, VelomineColors.night.cardRaised);
    // `dropdown-panel`: 170 wide at least, even for a short label.
    expect(
      tester.getSize(find.byKey(const Key('e'))).width,
      greaterThanOrEqualTo(170 - 2 * AppSpacing.xs),
    );
  });

  testWidgets(
    'BottomActionBar_ShouldShowAccentAt60PercentWithSpinner_WhenBusy',
    (tester) async {
      await tester.pumpWidget(
        host(
          BottomActionBar.button(
            buttonKey: const Key('b'),
            label: 'Save',
            onPressed: () {},
            busy: true,
          ),
        ),
      );
      final style = tester
          .widget<FilledButton>(
            find.descendant(
              of: find.byKey(const Key('b')),
              matching: find.byType(FilledButton),
            ),
          )
          .style!;
      expect(
        style.backgroundColor!.resolve({WidgetState.disabled}),
        VelomineColors.night.accent.withValues(alpha: 0.6),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Save'), findsNothing);
    },
  );

  testWidgets('AlertDialog_ShouldBeNoWiderThan400_WhenShownOnAWideWindow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1300, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      host(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => const AlertDialog(
                title: Text('Delete?'),
                content: Text('This cannot be undone.'),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final panel = find
        .descendant(of: find.byType(Dialog), matching: find.byType(Material))
        .first;
    expect(tester.getSize(panel).width, lessThanOrEqualTo(400));
  });

  testWidgets('ErrorState_ShouldOfferAnAccentRetry_WhenItCanRetry', (
    tester,
  ) async {
    var tapped = false;
    await tester.pumpWidget(
      host(ErrorState(message: 'Offline', onRetry: () => tapped = true)),
    );
    await tester.tap(find.byType(FilledButton));
    expect(tapped, isTrue);
    expect(find.byIcon(Icons.refresh), findsOneWidget);
  });

  testWidgets('EmptyState_ShouldHoldTheIconInARoundChip_WhenGivenAnIcon', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(const EmptyState(message: 'Nothing', icon: Icons.route)),
    );
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Container &&
            w.decoration is BoxDecoration &&
            (w.decoration as BoxDecoration).shape == BoxShape.circle,
      ),
      findsOneWidget,
    );
    expect(find.byType(Card), findsOneWidget);
  });

  testWidgets('PlaceholderBlock_ShouldPulse_WhenMotionIsAllowed', (
    tester,
  ) async {
    await tester.pumpWidget(host(const PlaceholderBlock(height: 20)));
    double opacity() => tester
        .widget<FadeTransition>(find.byType(FadeTransition).last)
        .opacity
        .value;
    final first = opacity();
    await tester.pump(const Duration(milliseconds: 500));
    expect(opacity(), lessThan(first));
  });

  testWidgets('PlaceholderBlock_ShouldHoldStill_WhenMotionIsReduced', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(host(const PlaceholderBlock(height: 20)));
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });

  for (final path in ['/profile', '/rides', '/notifications']) {
    testWidgets(
      'HomeShell_ShouldEndThePhoneHeaderWithBellAndAccount_When${path.substring(1)}IsOpen',
      (tester) async {
        final server = FakeServer();
        server.signInBrowser(server.add('rider@example.com'));
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await startApp(tester, server.session(useCookies: true));
        await goTo(tester, path);

        final bell = tester.getTopLeft(
          find.byKey(const Key('open-notifications')),
        );
        final account = tester.getTopLeft(
          find.byKey(const Key('account-menu')),
        );
        expect(bell.dx, lessThan(account.dx));
        expect(bell.dy, account.dy);
        final more = find.byIcon(Icons.more_horiz);
        if (more.evaluate().isNotEmpty) {
          expect(tester.getTopLeft(more.first).dx, lessThan(bell.dx));
        }
      },
    );
  }

  testWidgets('HomeShell_ShouldHighlightTheBell_WhenNotificationsAreOpen', (
    tester,
  ) async {
    final server = FakeServer();
    server.signInBrowser(server.add('rider@example.com'));
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server.session(useCookies: true));
    await goTo(tester, '/notifications');
    final bell = tester.widget<KitIconButton>(
      find.byKey(const Key('open-notifications')),
    );
    expect(bell.selected, isTrue);
    await goTo(tester, '/rides');
    expect(
      tester
          .widget<KitIconButton>(find.byKey(const Key('open-notifications')))
          .selected,
      isFalse,
    );
  });

  testWidgets(
    'KitIconButton_ShouldKeepA48TapAreaAroundADrawn40Circle_WhenRound',
    (tester) async {
      await tester.pumpWidget(
        host(
          Center(
            child: KitIconButton(
              key: const Key('k'),
              tooltip: 'Close',
              icon: Icons.close,
              onPressed: () {},
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byKey(const Key('k'))), const Size(48, 48));
      expect(AppControl.round, 40);
    },
  );

  testWidgets('Dialog_ShouldClose_WhenTheCloseButtonIsPressed', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      host(
        Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
      ),
    );
    final result = confirmAction(
      context,
      title: 'Title',
      body: 'Body',
      action: 'Go',
      key: const Key('go'),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byKey(const Key('dialog-close'))),
      const Size(48, 48),
    );
    await tester.tap(find.byKey(const Key('dialog-close')));
    await tester.pumpAndSettle();
    expect(await result, isFalse);
  });

  testWidgets('ErrorState_ShouldShowAHeadingAboveTheMessage_WhenItFailed', (
    tester,
  ) async {
    await tester.pumpWidget(host(const ErrorState(message: 'No luck')));
    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text('No luck'), findsOneWidget);
  });

  testWidgets('ChipGround_ShouldKeepAnUnselectedChipClear_WhenOnACard', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        ChipGround(
          child: ChoiceChip(
            key: const Key('c'),
            label: const Text('1'),
            selected: false,
            onSelected: (_) {},
          ),
        ),
      ),
    );
    final theme = Theme.of(tester.element(find.byKey(const Key('c'))));
    expect(theme.canvasColor, Colors.transparent);
  });

  testWidgets('Controls_ShouldDrawTheKitHeights_WhenShown', (tester) async {
    await tester.pumpWidget(
      host(
        Column(
          children: [
            OutlinedButton(
              key: const Key('o'),
              onPressed: () {},
              child: const Text('Adjust'),
            ),
            FilterMenu<String>(
              buttonKey: const Key('f'),
              keyPrefix: 'f-',
              name: 'Sort',
              options: const [('a', 'A')],
              selected: 'a',
              onSelected: (_) {},
            ),
            ChipGround(
              child: ChoiceChip(
                key: const Key('c'),
                label: const Text('1'),
                selected: false,
                onSelected: (_) {},
              ),
            ),
            SegmentedControl<int>(
              buttonKey: const Key('s'),
              segments: const [
                ButtonSegment(value: 1, label: Text('One')),
                ButtonSegment(value: 2, label: Text('Two')),
              ],
              selected: 1,
              onChanged: (_) {},
            ),
          ],
        ),
      ),
    );
    double drawn(Finder f) => tester
        .getSize(find.descendant(of: f, matching: find.byType(Material)).first)
        .height;
    expect(drawn(find.byKey(const Key('o'))), 40);
    expect(drawn(find.byKey(const Key('f'))), 40);
    expect(drawn(find.byKey(const Key('c'))), 26);
    // The chip keeps a 48 dp tap area around its 26 drawn.
    expect(tester.getSize(find.byType(ChipGround)).height, 48);
    // Flutter's SegmentedButton never draws a segment under 40 high; with the track's 4 either side the control is 48.
    expect(tester.getSize(find.byType(SegmentedControl<int>)).height, 48);
  });

  testWidgets(
    'SegmentedControl_ShouldRoundTheChosenSegment_WhenItIsInTheMiddle',
    (tester) async {
      await tester.pumpWidget(
        host(
          Center(
            child: SegmentedControl<int>(
              segments: const [
                ButtonSegment(value: 1, label: Text('One')),
                ButtonSegment(value: 2, label: Text('Two')),
                ButtonSegment(value: 3, label: Text('Three')),
              ],
              selected: 2,
              onChanged: (_) {},
            ),
          ),
        ),
      );
      final box = tester.widget<DecoratedBox>(
        find.byKey(const Key('segment-indicator')),
      );
      expect(
        (box.decoration as BoxDecoration).borderRadius,
        BorderRadius.circular(AppRadius.pill),
      );
      // The pill sits over the middle of three equal segments.
      final control = tester.getRect(find.byType(SegmentedButton<int>));
      final indicator = tester.getRect(
        find.byKey(const Key('segment-indicator')),
      );
      expect(indicator.center.dx, closeTo(control.center.dx, 0.5));
      expect(indicator.width, closeTo(control.width / 3, 0.5));
    },
  );

  testWidgets('TextField_ShouldDrawAHairlineEdge_WhenItIsNotFocused', (
    tester,
  ) async {
    for (final theme in [nightTheme(), dayTheme()]) {
      await tester.pumpWidget(
        host(const TextField(decoration: InputDecoration()), theme: theme),
      );
      // The theme change is animated.
      await tester.pumpAndSettle();
      final border =
          tester
              .widget<InputDecorator>(find.byType(InputDecorator))
              .decoration
              .enabledBorder ??
          theme.inputDecorationTheme.enabledBorder;
      expect(border!.borderSide.width, AppStroke.hairline);
      expect(border.borderSide.color, theme.colorScheme.outlineVariant);
    }
  });

  testWidgets('ChipGround_ShouldTakeATapAbove_WhenTheChipIs26High', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      host(
        Center(
          child: ChipGround(
            child: ChoiceChip(
              key: const Key('c'),
              label: const Text('1'),
              selected: false,
              onSelected: (_) => taps++,
            ),
          ),
        ),
      ),
    );
    final top = tester.getRect(find.byKey(const Key('c'))).topCenter;
    await tester.tapAt(top - const Offset(0, 6));
    expect(taps, 1);
  });
}
