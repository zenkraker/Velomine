import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n.dart';
import '../../core/tokens.dart';
import 'bulk/bulk_upload_view_model.dart';
import 'rides_view_model.dart';
import 'upload_menu.dart';

/// What the ways to bring activities in do right now, for the page that offers them: choosing files (null while a
/// chooser or a bulk run is busy), sending a Strava archive (null while one is being sent) and whether a file is going up.
typedef UploadHandlers = ({
  VoidCallback? browse,
  VoidCallback? strava,
  bool uploading,
  bool importing,
});

/// The handlers of the Upload popover and of every other button that brings activities in. [onOpenImport] follows an
/// archive's import once it has been sent.
UploadHandlers uploadHandlers(
  BuildContext context,
  WidgetRef ref, {
  required void Function(String id) onOpenImport,
}) {
  final notifier = ref.read(ridesViewModelProvider.notifier);
  final (uploading, importing) = ref.watch(
    ridesViewModelProvider.select((s) => (s.upload.running, s.import.running)),
  );
  final bulk = ref.read(bulkUploadViewModelProvider.notifier);
  final bulkSupported = ref.watch(dropSourceProvider).supported;
  final bulkBusy = ref.watch(bulkUploadViewModelProvider.select((s) => s.busy));
  return (
    browse: bulkSupported
        ? (bulkBusy ? null : bulk.chooseFiles)
        : (uploading ? null : notifier.upload),
    strava: importing
        ? null
        : () async {
            final id = await notifier.startImport();
            if (id != null && context.mounted) onOpenImport(id);
          },
    uploading: uploading,
    importing: importing,
  );
}

/// The one way in for activities on every page that offers it (Home and its Activities): the Upload popover, with
/// the files (or a dropped folder) and the Strava archive.
class UploadAction extends ConsumerWidget {
  const UploadAction({super.key, required this.onOpenImport});

  final void Function(String id) onOpenImport;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final handlers = uploadHandlers(context, ref, onOpenImport: onOpenImport);
    return UploadMenu(
      compact: MediaQuery.sizeOf(context).width < AppBreakpoint.compactWidth,
      uploading: handlers.uploading,
      onBrowse: handlers.browse,
      onStrava: handlers.strava,
      stravaLabel: handlers.importing ? context.l10n.importStarting : null,
    );
  }
}
