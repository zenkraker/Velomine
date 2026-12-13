import '../../../core/widgets/kit_switch.dart';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../../core/widgets/app_text.dart';

import 'package:velomine_api/api.dart';

import '../../../core/l10n.dart';
import '../../../core/widgets/section_card.dart';
import '../../calendar/club_ride_widgets.dart';

/// Where the club is found on the map, and whether nearby members may discover it.
class ClubLocationCard extends StatefulWidget {
  const ClubLocationCard({
    super.key,
    required this.club,
    required this.busy,
    required this.onSetLocation,
    required this.onSaveDiscoverable,
    required this.tileUrl,
    required this.attribution,
  });

  final ClubResponse club;
  final bool busy;
  final VoidCallback onSetLocation;
  final void Function(bool value) onSaveDiscoverable;
  final String tileUrl;
  final String attribution;

  @override
  State<ClubLocationCard> createState() => _ClubLocationCardState();
}

class _ClubLocationCardState extends State<ClubLocationCard> {
  late bool _discoverable = widget.club.isDiscoverable;

  @override
  void didUpdateWidget(ClubLocationCard old) {
    super.didUpdateWidget(old);
    // A saved club (or one that changed elsewhere) is the new starting point.
    if (old.club.isDiscoverable != widget.club.isDiscoverable) {
      _discoverable = widget.club.isDiscoverable;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final club = widget.club;
    final busy = widget.busy;
    final latitude = club.latitude;
    final longitude = club.longitude;
    return SectionCard(
      key: const Key('club-location-card'),
      title: l10n.clubLocation,
      description: l10n.clubLocationHelp,
      children: [
        // The point a club is found by, as a person reads a map, not a raw pair of coordinates.
        if (latitude != null && longitude != null)
          MeetingMap(
            key: const Key('club-location-map'),
            latitude: latitude,
            longitude: longitude,
            tileUrl: widget.tileUrl,
            attribution: widget.attribution,
          )
        else
          AppText(
            l10n.clubLocationNone,
            key: const Key('club-location-value'),
            token: TextToken.body,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        KitSwitchListTile(
          key: const Key('club-discoverable'),
          title: AppText(l10n.clubDiscoverable),
          subtitle: AppText(l10n.clubDiscoverableHelp),
          value: _discoverable,
          onChanged: busy
              ? null
              : (value) => setState(() => _discoverable = value),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton(
            key: const Key('club-discoverable-save'),
            onPressed: busy || _discoverable == club.isDiscoverable
                ? null
                : () => widget.onSaveDiscoverable(_discoverable),
            child: AppText(l10n.save),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const Key('set-club-location'),
            onPressed: busy ? null : widget.onSetLocation,
            icon: const Icon(Icons.place),
            label: AppText(
              latitude != null && longitude != null
                  ? l10n.clubLocationChange
                  : l10n.clubLocationSet,
            ),
          ),
        ),
      ],
    );
  }
}
