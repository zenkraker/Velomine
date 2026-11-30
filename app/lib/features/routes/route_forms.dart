import '../../core/widgets/loading_state.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/failure.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/units.dart';
import '../../core/providers.dart';
import '../../core/tokens.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/bottom_action_bar.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/user_message_text.dart';
import '../../core/widgets/badge.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/inline_error.dart';
import '../../core/widgets/section_card.dart';
import '../../core/widgets/segmented_control.dart';
import '../rides/ride_title.dart';
import 'route_widgets.dart';
import 'routes_state.dart';
import 'routes_view_model.dart';

/// Adds a route: pick one of the member's rides, or a GPX file, look at the line, then name it.
class AddRouteScreen extends ConsumerStatefulWidget {
  const AddRouteScreen({
    super.key,
    required this.onAdded,
    this.tileUrl,
    this.attribution,
  });

  final void Function(String id) onAdded;
  final String? tileUrl;
  final String? attribution;

  @override
  ConsumerState<AddRouteScreen> createState() => _AddRouteScreenState();
}

class _AddRouteScreenState extends ConsumerState<AddRouteScreen> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  String _source = 'ride';
  String _surface = 'road';
  String _audience = 'only_me';
  String? _lastDraftName;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = ref.watch(addRouteViewModelProvider);
    final notifier = ref.read(addRouteViewModelProvider.notifier);

    listenUserMessages(
      ref,
      context,
      addRouteViewModelProvider.select((s) => s.messages),
      notifier.messageShown,
    );
    ref.listen(addRouteViewModelProvider.select((s) => s.draft?.name), (
      _,
      name,
    ) {
      if (name != null && name != _lastDraftName && _name.text.trim().isEmpty) {
        _lastDraftName = name;
        _name.text = name;
      }
    });

    final draft = s.draft;
    return PageScaffold(
      title: l10n.addRouteTitle,
      parent: l10n.navRoutes,
      subtitle: l10n.addRouteHelp,
      maxWidth: AppLayout.contentNarrow,
      bottomAction: draft == null
          ? null
          : ListenableBuilder(
              listenable: Listenable.merge([_name, _description]),
              builder: (context, _) => BottomActionBar.button(
                buttonKey: const Key('save-route'),
                label: l10n.addRouteSave,
                busy: s.action.running,
                // Nothing is entered yet: the form starts empty with the default surface.
                onPressed:
                    s.action.running ||
                        (_name.text.trim().isEmpty &&
                            _description.text.trim().isEmpty &&
                            _surface == 'road' &&
                            _audience == 'only_me')
                    ? null
                    : () async {
                        final id = await notifier.save(
                          name: _name.text.trim(),
                          surface: _surface,
                          audience: _audience,
                          description: _description.text,
                        );
                        if (id != null && context.mounted) {
                          widget.onAdded(id);
                        }
                      },
              ),
            ),
      children: [
        // The card is titled as the mock-up titles it, and holds the source control with what that source
        // offers under it.
        SectionCard(
          title: l10n.addRouteSourceTitle,
          children: [
            SegmentedControl<String>(
              buttonKey: const Key('route-source'),
              segments: [
                ButtonSegment(
                  value: 'ride',
                  label: Text(l10n.addRouteFromRide),
                ),
                ButtonSegment(
                  value: 'file',
                  label: Text(l10n.addRouteFromFile),
                ),
              ],
              selected: _source,
              onChanged: (value) => setState(() => _source = value),
            ),
            if (_source == 'file')
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  key: const Key('pick-gpx-file'),
                  onPressed: s.draftLoad.running
                      ? null
                      : () async {
                          final file = await ref.read(gpxFilePickerProvider)();
                          if (file != null) {
                            await notifier.fromFile(file);
                          }
                        },
                  icon: const Icon(Icons.file_open_outlined),
                  label: Text(l10n.addRouteChooseFile),
                ),
              ),
            if (_source == 'ride') ...[
              if (s.ridesLoad.running && s.rides.isEmpty)
                const LoadingState()
              // A load that failed is not an account without rides: say what happened and offer the retry.
              else if (s.ridesLoad.failure case final failure?)
                ErrorState(
                  message: failureText(l10n, failure),
                  actionKey: const Key('add-route-rides-error'),
                  onRetry: notifier.loadRides,
                )
              else if (s.rides.isEmpty)
                EmptyState(
                  key: const Key('no-rides-for-route'),
                  message: l10n.addRouteNoRides,
                  icon: Icons.directions_bike,
                  framed: false,
                )
              else
                for (final ride in s.rides)
                  ListTile(
                    key: Key('route-ride-${ride.id}'),
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.directions_bike),
                    // The ride's own name, as the mock-up draws the row; the day and its distance are the detail.
                    title: Text(
                      rideTitle(l10n, ride),
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      [
                        dateOnly(ride.startTime ?? ride.uploadedAt),
                        km(
                          ref.watch(unitsChoiceViewModelProvider),
                          ride.distanceM,
                        ),
                      ].join(' · '),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    // The chosen row is the raised one and carries the mock-up's badge: no radio.
                    selected: s.draftForRideId == ride.id,
                    trailing: s.draftForRideId == ride.id
                        ? AppBadge(
                            l10n.addRouteChosen,
                            key: Key('route-chosen-${ride.id}'),
                            tone: AppBadgeTone.good,
                          )
                        : null,
                    enabled: !s.draftLoad.running,
                    onTap: () => notifier.fromRide(ride.id),
                  ),
            ],
          ],
        ),
        if (draft != null) ...[
          SectionCard(
            title: l10n.addRoutePreview,
            children: [
              RoutePreview(
                latitude: draft.latitude,
                longitude: draft.longitude,
                elevation: draft.elevation,
                tileUrl: widget.tileUrl,
                attribution: widget.attribution,
              ),
              // The note belongs under the line, as the mock-up draws it. The line's distance is on the ride's row.
              Text(
                l10n.addRoutePrivacyNote,
                key: const Key('add-route-privacy-note'),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          SectionCard(
            title: l10n.addRouteDetails,
            children: [
              AppTextField(
                fieldKey: const Key('route-name'),
                controller: _name,
                label: l10n.addRouteName,
              ),
              AppTextField(
                fieldKey: const Key('route-description'),
                controller: _description,
                label: l10n.addRouteDescription,
              ),
              _SurfaceChoice(
                fieldKey: const Key('route-surface'),
                surface: _surface,
                onChanged: (value) => setState(() => _surface = value),
              ),
            ],
          ),
          SectionCard(
            title: l10n.routeAudienceTitle,
            children: [
              RouteAudienceChoice(
                audience: _audience,
                onChanged: (value) => setState(() => _audience = value),
              ),
            ],
          ),
          if (s.action.failure case final failure?)
            InlineError(
              failureText(l10n, failure),
              key: const Key('add-route-error'),
            ),
        ],
      ],
    );
  }
}

/// Changes a route's name, description and surface. The line is not editable.
class EditRouteScreen extends ConsumerStatefulWidget {
  const EditRouteScreen({super.key, required this.id, required this.onSaved});

  final String id;
  final VoidCallback onSaved;

  @override
  ConsumerState<EditRouteScreen> createState() => _EditRouteScreenState();
}

class _EditRouteScreenState extends ConsumerState<EditRouteScreen> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  String _surface = 'road';
  bool _filled = false;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = ref.watch(routeEditViewModelProvider(widget.id));
    final notifier = ref.read(routeEditViewModelProvider(widget.id).notifier);
    final detail = s.detail;

    listenUserMessages(
      ref,
      context,
      routeEditViewModelProvider(widget.id).select((s) => s.messages),
      notifier.messageShown,
    );

    if (detail == null) {
      return PageScaffold(
        title: l10n.editRouteTitle,
        parent: l10n.navRoutes,
        maxWidth: AppLayout.contentNarrow,
        children: [
          if (s.load.running)
            const LoadingState()
          else
            EmptyState(message: l10n.failureMissing, icon: Icons.route),
        ],
      );
    }
    if (!_filled) {
      _filled = true;
      _name.text = detail.name;
      _description.text = detail.description ?? '';
      _surface = detail.surface;
    }

    return PageScaffold(
      title: l10n.editRouteTitle,
      parent: l10n.navRoutes,
      maxWidth: AppLayout.contentNarrow,
      bottomAction: ListenableBuilder(
        listenable: Listenable.merge([_name, _description]),
        builder: (context, _) {
          final changed =
              _name.text.trim() != detail.name.trim() ||
              _description.text.trim() != (detail.description ?? '').trim() ||
              _surface != detail.surface;
          return BottomActionBar.button(
            buttonKey: const Key('save-route-edit'),
            label: l10n.save,
            busy: s.action.running,
            onPressed: s.action.running || !changed
                ? null
                : () async {
                    final ok = await notifier.save(
                      name: _name.text.trim(),
                      surface: _surface,
                      description: _description.text,
                    );
                    if (ok && context.mounted) widget.onSaved();
                  },
          );
        },
      ),
      children: [
        // The page title already names the screen, so the card names what it holds, as the add page does.
        SectionCard(
          title: l10n.addRouteDetails,
          children: [
            AppTextField(
              fieldKey: const Key('edit-route-name'),
              controller: _name,
              label: l10n.addRouteName,
            ),
            AppTextField(
              fieldKey: const Key('edit-route-description'),
              controller: _description,
              label: l10n.addRouteDescription,
            ),
            _SurfaceChoice(
              fieldKey: const Key('edit-route-surface'),
              surface: _surface,
              onChanged: (value) => setState(() => _surface = value),
            ),
          ],
        ),
        if (s.action.failure case final failure?)
          InlineError(
            failureText(l10n, failure),
            key: const Key('edit-route-error'),
          ),
      ],
    );
  }
}

/// The surface, as a segmented control under its label.
class _SurfaceChoice extends StatelessWidget {
  const _SurfaceChoice({
    required this.fieldKey,
    required this.surface,
    required this.onChanged,
  });

  final Key fieldKey;
  final String surface;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Text(
          l10n.addRouteSurface,
          style: text.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        SegmentedControl<String>(
          buttonKey: fieldKey,
          segments: [
            for (final id in routeSurfaceIds)
              ButtonSegment(value: id, label: Text(routeSurfaceName(l10n, id))),
          ],
          selected: surface,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
