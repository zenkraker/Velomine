import 'package:velomine_api/api.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../bikes/bike_forms.dart' show bikeKindName;

String clubRoleName(AppLocalizations l10n, String role) => switch (role) {
  'owner' => l10n.clubOwner,
  'coach' => l10n.clubCoach,
  _ => l10n.clubMemberRole,
};

/// How a club's door reads next to its name: "Open to join", "Join by request", "Join by code".
String clubPolicyLabel(AppLocalizations l10n, String policy) =>
    switch (policy) {
      'open' => l10n.clubPolicyOpenLabel,
      'code' => l10n.clubPolicyCodeLabel,
      _ => l10n.clubPolicyRequestLabel,
    };

/// The sentence under the join policy choice in the Edit club sheet.
String clubPolicyHint(AppLocalizations l10n, String policy) => switch (policy) {
  'open' => l10n.clubPolicyOpenHint,
  'code' => l10n.clubPolicyCodeHint,
  _ => l10n.clubPolicyRequestHint,
};

/// The line under a club's name: where it is based, what it mostly rides and how people get in, leaving out
/// whatever is empty ("Vancouver, BC · Road · Open to join").
String clubCaption(AppLocalizations l10n, ClubResponse club) => [
  if (club.homeBase case final base? when base.trim().isNotEmpty) base.trim(),
  if (club.primaryDiscipline case final d?) bikeKindName(l10n, d),
  clubPolicyLabel(l10n, club.joinPolicy),
].join(' · ');
