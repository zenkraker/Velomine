import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine/core/theme.dart';
import 'package:velomine/core/widgets/velomine_logo.dart';

void main() {
  Future<void> pumpLogo(WidgetTester tester, ThemeData theme) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: const Scaffold(body: VelomineLogo()),
      ),
    );
    await tester.pumpAndSettle(); // the theme fades from one to the other
  }

  String markAsset(WidgetTester tester) =>
      (tester.widget<SvgPicture>(find.byType(SvgPicture)).bytesLoader
              as SvgAssetLoader)
          .assetName;

  testWidgets('VelomineLogo_ShouldReadAsVelomine_WhenAScreenReaderReachesIt', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpLogo(tester, nightTheme());
    expect(find.bySemanticsLabel('Velomine'), findsOneWidget);
    expect(find.bySemanticsLabel('elomine'), findsNothing);
    semantics.dispose();
  });

  testWidgets('VelomineLogo_ShouldUseTheMarkForTheGround_WhenTheThemeChanges', (
    tester,
  ) async {
    await pumpLogo(tester, nightTheme());
    expect(markAsset(tester), 'assets/brand/velomine-mark-dark.svg');
    await pumpLogo(tester, dayTheme());
    expect(markAsset(tester), 'assets/brand/velomine-mark-light.svg');
  });
}
