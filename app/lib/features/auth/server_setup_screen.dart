import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../core/widgets/app_text.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:velomine_api/api.dart';

import '../../core/l10n.dart';
import 'auth_page.dart';
import '../../core/server_config.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/timing.dart';

part 'server_setup_screen.g.dart';

enum SetupProblem { invalidAddress, unreachable, saveFailed }

class ServerSetupState {
  const ServerSetupState({this.busy = false, this.problem});

  final bool busy;
  final SetupProblem? problem;

  ServerSetupState copyWith({
    bool? busy,
    SetupProblem? problem,
    bool clearProblem = false,
  }) => ServerSetupState(
    busy: busy ?? this.busy,
    problem: clearProblem ? null : (problem ?? this.problem),
  );
}

/// Asks the server who it is. Tests replace it with a fixed answer.
final serverInfoCheckProvider =
    Provider<Future<ServerInfoResponse?> Function(String url)>(
      (ref) => _lookUp,
    );

Future<ServerInfoResponse?> _lookUp(String url) =>
    ServerApi(ApiClient(basePath: url)).getServerInfo();

/// Checks the typed address and saves it. The root then leaves this screen on
/// its own, because it watches the saved address.
@riverpod
class ServerSetupViewModel extends _$ServerSetupViewModel {
  /// A phone on the wrong network otherwise sits on "Checking…" until the
  /// system gives up, which can be minutes.
  static const _checkTimeout = AppTiming.serverCheckTimeout;

  @override
  ServerSetupState build() => const ServerSetupState();

  Future<void> save(String input) async {
    if (state.busy) return;
    final normalized = normalizeServerUrl(input);
    if (normalized == null) {
      state = state.copyWith(problem: SetupProblem.invalidAddress);
      return;
    }

    state = state.copyWith(busy: true, clearProblem: true);
    ServerInfoResponse? info;
    try {
      info = await ref
          .read(serverInfoCheckProvider)(normalized)
          .timeout(_checkTimeout);
    } on Object {
      info = null;
    }
    if (!ref.mounted) return;
    if (info == null) {
      state = state.copyWith(busy: false, problem: SetupProblem.unreachable);
      return;
    }

    try {
      await ref.read(serverConfigViewModelProvider.notifier).save(normalized);
    } on Object {
      if (!ref.mounted) return;
      state = state.copyWith(busy: false, problem: SetupProblem.saveFailed);
      return;
    }
    if (!ref.mounted) return;
    state = state.copyWith(busy: false, clearProblem: true);
  }
}

/// Whether the typed address is heading for plain http, which the server does not encrypt.
bool isInsecureAddress(String input) =>
    input.trim().toLowerCase().startsWith('http:');

/// The first screen on a phone: which Velomine server does this member belong to?
class ServerSetupScreen extends ConsumerStatefulWidget {
  const ServerSetupScreen({super.key, this.initialUrl = ''});

  final String initialUrl;

  @override
  ConsumerState<ServerSetupScreen> createState() => _ServerSetupScreenState();
}

class _ServerSetupScreenState extends ConsumerState<ServerSetupScreen> {
  late final _url = TextEditingController(text: widget.initialUrl);

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  Future<void> _save() =>
      ref.read(serverSetupViewModelProvider.notifier).save(_url.text);

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(serverSetupViewModelProvider);
    final l10n = context.l10n;
    // A wrong address is the field's problem; a server that cannot be reached or saved is the form's.
    final error = switch (s.problem) {
      SetupProblem.unreachable => l10n.setupUnreachable,
      SetupProblem.saveFailed => l10n.setupSaveFailed,
      SetupProblem.invalidAddress || null => null,
    };
    return AuthPage(
      title: l10n.setupTitle,
      caption: l10n.setupCaption,
      help: l10n.setupHelp,
      primaryLabel: l10n.setupConnect,
      primaryKey: const Key('server-save'),
      onPrimary: _save,
      primaryBusy: s.busy,
      primaryBusyLabel: l10n.authBusyChecking,
      children: [
        AppTextField(
          fieldKey: const Key('server-url'),
          controller: _url,
          label: l10n.setupServerAddress,
          hint: l10n.setupServerHint,
          helper: l10n.setupHttpsHint,
          errorText: s.problem == SetupProblem.invalidAddress
              ? l10n.setupInvalidAddress
              : null,
          keyboardType: TextInputType.url,
          autocorrect: false,
          enableSuggestions: false,
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() {}),
          onDone: (_) {
            if (!s.busy) _save();
          },
        ),
        // Said as soon as the address is written as http, before the rest of it is typed.
        if (isInsecureAddress(_url.text)) ...[
          AppText(
            l10n.setupInsecure,
            key: const Key('server-insecure'),
            token: TextToken.caption,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ],
        if (error != null) ...[
          AuthFailure(keyName: 'server-error', message: error),
        ],
      ],
    );
  }
}
