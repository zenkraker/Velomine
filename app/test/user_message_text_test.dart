import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/messages_view_model.dart';
import 'package:velomine/core/user_message.dart';
import 'package:velomine/core/user_message_text.dart';
import 'package:velomine/core/l10n.dart';

void main() {
  testWidgets('UserMessage_ShouldShowAndClear_WhenTheViewModelQueuesOne', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          builder: (_, child) => UserMessageHost(child: child!),
          home: const Scaffold(),
        ),
      ),
    );

    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold)),
    );
    container
        .read(messagesViewModelProvider.notifier)
        .add(const SavedMessage());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Saved.'), findsOneWidget);
    expect(container.read(messagesViewModelProvider), isEmpty);
  });
}
