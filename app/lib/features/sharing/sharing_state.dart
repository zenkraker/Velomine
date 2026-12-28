import 'package:velomine_api/api.dart';

import '../../core/command.dart';
import 'sharing_data.dart';

/// What the member shares with their club, and who has looked.
class SharingState {
  const SharingState({
    this.rides = 'none',
    this.analytics = 'none',
    this.routes = 'none',
    this.wellbeing = 'none',
    this.views = const [],
    this.loaded = false,
    this.load = const CommandState.idle(),
    this.save = const CommandState.idle(),
  });

  final String rides;
  final String analytics;
  final String routes;
  final String wellbeing;
  final List<ShareViewResponse> views;
  final bool loaded;
  final CommandState<SharingBundle> load;
  final VoidCommand save;
  SharingState copyWith({
    String? rides,
    String? analytics,
    String? routes,
    String? wellbeing,
    List<ShareViewResponse>? views,
    bool? loaded,
    CommandState<SharingBundle>? load,
    VoidCommand? save,
  }) => SharingState(
    rides: rides ?? this.rides,
    analytics: analytics ?? this.analytics,
    routes: routes ?? this.routes,
    wellbeing: wellbeing ?? this.wellbeing,
    views: views ?? this.views,
    loaded: loaded ?? this.loaded,
    load: load ?? this.load,
    save: save ?? this.save,
  );
}
