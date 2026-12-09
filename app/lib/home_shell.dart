import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/back_guard.dart';
import 'core/hooks.dart';
import 'core/l10n.dart';
import 'core/motion.dart';
import 'core/providers.dart';
import 'core/rider_mode.dart';
import 'core/theme.dart';
import 'core/theme_choice.dart';
import 'core/tokens.dart';
import 'core/widgets/floating_nav_pill.dart';
import 'core/widgets/page_scaffold.dart';
import 'features/club/club_view_model.dart';
import 'features/notifications/notifications_view_model.dart';
import 'features/profile/rider_mode_sheet.dart';
import 'features/profile/rider_mode_view_model.dart';
import 'features/recording/live_ride_banner.dart';
import 'features/plan/plan_pages.dart';
import 'l10n/generated/app_localizations.dart';
import 'features/recording/recording_providers.dart';

/// One page under a destination: where it goes, what it says and the key a test finds it by.
typedef NavPage = ({String path, String label, Key key});

/// One destination of the navigation. The same list builds the phone's pill, the rail and the sidebar, so the three
/// always show the same places in the same order.
class NavDestination {
  const NavDestination({
    required this.id,
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.path,
    this.pages = const [],
    this.also = const [],
    this.sidebarLabel,
  });

  final String id;
  final String label;
  final IconData icon;
  final IconData selectedIcon;

  /// Where the pill and the rail go.
  final String path;

  /// The pages under it in the sidebar; empty for a destination of one page.
  final List<NavPage> pages;

  /// Pages that belong to it without being listed: an event is added and read from Goals.
  final List<String> also;

  /// The sidebar names the section differently from the pill: the club by its own name.
  final String? sidebarLabel;

  /// Whether [location] is a page of this destination, listed or not, so it is the one lit.
  bool holds(String location) => owns(location) || also.contains(location);

  /// Whether [location] is the destination's own page or one of its listed pages; any other page was pushed over it.
  bool owns(String location) =>
      location == path || pages.any((page) => page.path == location);
}

/// The destinations, in the sidebar's order: Activities, Routes, Plan (Training with auto training on, Goals, My Condition,
/// and the Athletes for a coach), Progress, Workshop and the club. The phone's pill leaves the Workshop out: Profile
/// opens it. A rider with no club has no pages under the club: it is one link to the join page.
List<NavDestination> navDestinations(
  AppLocalizations l10n, {
  required List<NavPage> planPageList,
  String? clubName,
}) => [
  NavDestination(
    id: 'activities',
    label: l10n.navActivities,
    icon: Icons.directions_bike_outlined,
    selectedIcon: Icons.directions_bike,
    path: '/rides',
    pages: [
      (path: '/next', label: l10n.navNext, key: const Key('nav-next')),
      (path: '/rides', label: l10n.navRides, key: const Key('nav-logbook')),
    ],
  ),
  NavDestination(
    id: 'routes',
    label: l10n.navRoutes,
    icon: Icons.route_outlined,
    selectedIcon: Icons.route,
    path: '/routes',
  ),
  NavDestination(
    id: 'plan',
    label: l10n.navPlan,
    icon: Icons.calendar_today_outlined,
    selectedIcon: Icons.calendar_today,
    path: planPageList.first.path,
    pages: planPageList,
    also: const ['/training/setup', '/progress/events'],
  ),
  NavDestination(
    id: 'progress',
    label: l10n.navProgress,
    icon: Icons.insights_outlined,
    selectedIcon: Icons.insights,
    path: '/progress',
    pages: [
      (
        path: '/progress',
        label: l10n.navOverview,
        key: const Key('nav-overview'),
      ),
      (
        path: '/progress/fitness',
        label: l10n.fitness,
        key: const Key('nav-fitness'),
      ),
      (
        path: '/progress/power',
        label: l10n.metricPower,
        key: const Key('nav-power'),
      ),
      (
        path: '/progress/totals',
        label: l10n.navTotals,
        key: const Key('nav-totals'),
      ),
      (
        path: '/progress/wellbeing',
        label: l10n.wellbeing,
        key: const Key('nav-wellbeing'),
      ),
    ],
  ),
  NavDestination(
    id: 'workshop',
    label: l10n.navWorkshop,
    icon: Icons.build_outlined,
    selectedIcon: Icons.build,
    path: '/bikes',
  ),
  NavDestination(
    id: 'club',
    label: l10n.navClub,
    sidebarLabel: clubName,
    icon: Icons.groups_outlined,
    selectedIcon: Icons.groups,
    path: '/club',
    pages: clubName == null
        ? const []
        : [
            (
              path: '/club',
              label: l10n.clubMembers,
              key: const Key('nav-club-members'),
            ),
            (
              path: '/club/rides',
              label: l10n.navClubRides,
              key: const Key('nav-club-rides'),
            ),
            (
              path: '/privacy',
              label: l10n.navSharing,
              key: const Key('nav-sharing'),
            ),
          ],
  ),
];

/// The frame around the signed-in screens: the same destinations at every width. On a phone they are a floating
/// pill over the page; from 600 dp a rail; from 1200 dp the sidebar with each destination's pages under it, the
/// rider's club among them. Every page names itself with its own header, and the shell hands that header the
/// notifications, the account and the way back through a [PageHeaderScope].
class HomeShell extends ConsumerWidget {
  const HomeShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  /// A route that is not one of the destinations' pages was pushed, so it offers the way back.
  bool _pushed(List<NavDestination> destinations) =>
      !destinations.any((destination) => destination.owns(location));

  static void _back(BuildContext context, {String fallback = '/rides'}) {
    final router = GoRouter.maybeOf(context);
    if (router != null && router.canPop()) {
      router.pop();
    } else {
      context.go(fallback);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(sessionViewModelProvider);
    final unread = ref.watch(
      notificationsViewModelProvider.select((state) => state.unread),
    );
    // The operator's switch hides the Training page too, whatever the member's own plan says.
    final autoTraining = autoTrainingOf(ref);
    final club = ref.watch(clubViewModelProvider).club;
    final destinations = navDestinations(
      context.l10n,
      planPageList: planPages(
        context.l10n,
        autoTraining: autoTraining,
        coach: coachOf(ref),
      ),
      clubName: club?.name,
    );
    // The Progress sub-pages are destinations of Progress, not screens pushed over it: Progress stays lit
    // and their back arrow leads to the overview.
    final sectionRoot = _sectionRootOf(location);
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= AppBreakpoint.compactWidth;
    // On a phone the Workshop is not in the pill: Profile opens it, so it is a pushed page with a way back.
    final workshopOnPhone = !wide && location.startsWith('/bikes');
    final pushed =
        sectionRoot == null && (workshopOnPhone || _pushed(destinations));
    // A pushed screen lights no destination, except the pages a destination holds without listing, such as the
    // events page under Goals, where an event is added and read.
    final selected = destinations.indexWhere(
      (destination) => destination.holds(location),
    );
    final expanded = width >= AppBreakpoint.expandedWidth;
    // The phone's pill: Rides, Routes, Progress, Plan and Club, the same five on every screen. A pushed page
    // lights none, and so does the Workshop, which only Profile opens.
    final phoneDestinations = [
      for (final id in const [
        'activities',
        'routes',
        'progress',
        'plan',
        'club',
      ])
        destinations.firstWhere((d) => d.id == id),
    ];
    final phoneSelected = workshopOnPhone
        ? -1
        : phoneDestinations.indexWhere((d) => d.holds(location));
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    // A ride in progress is one tap away from every screen but its own. No recorder (the web) means none.
    final recorder = ref.watch(recorderProvider);
    final snapshot = ref.watch(recorderSnapshotViewModelProvider);
    final live =
        recorder != null &&
        (snapshot.isRecording || snapshot.isPaused) &&
        location != '/record';
    final banner = live ? LiveRideBanner(snapshot: snapshot) : null;

    final signOut = ref.read(sessionProvider).signOut;
    // The rail carries the notifications and the account from 600 dp; below that the page header does.
    final page = PageHeaderScope(
      showOnPhone: true,
      onBack: sectionRoot != null
          ? () => context.go(sectionRoot)
          : pushed
          ? () => _back(
              context,
              fallback: workshopOnPhone ? '/profile' : '/rides',
            )
          : null,
      trailing: [
        if (!wide) ...[
          // A phone's header holds the notifications on the destinations themselves; a section's
          // sub-pages carry their own action there, and the account menu still reaches the inbox.
          if (!pushed && sectionRoot == null)
            NotificationsButton(
              unread: unread,
              selected: location == '/notifications',
            ),
          _AccountMenu(
            name: state.me?.displayName,
            isAdmin: state.isAdmin,
            signedOut: signOut,
            avatar: true,
          ),
        ],
      ],
      child: RiderModePrompt(child: child),
    );

    return BackGuard(
      location: location,
      child: Scaffold(
        body: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (expanded)
                    NavSidebar(
                      location: location,
                      destinations: destinations,
                      unread: unread,
                      name: state.me?.displayName,
                      isAdmin: state.isAdmin,
                      signedOut: signOut,
                    )
                  else
                    _CollapsedRail(
                      destinations: destinations,
                      selected: selected < 0 ? null : selected,
                      location: location,
                      unread: unread,
                      name: state.me?.displayName,
                      isAdmin: state.isAdmin,
                      signedOut: signOut,
                    ),
                  Expanded(
                    child: _WithBanner(banner: banner, child: page),
                  ),
                ],
              )
            : _PhoneFrame(
                location: location,
                keyboard: keyboard,
                destinations: phoneDestinations,
                selected: phoneSelected < 0 ? null : phoneSelected,
                banner: banner,
                child: page,
              ),
      ),
    );
  }
}

/// A phone's page with the floating pill over it. The page scrolls under the pill; the pill hides while
/// the page scrolls down and returns when it scrolls up, and never hides under reduced motion.
class _PhoneFrame extends StatefulWidget {
  const _PhoneFrame({
    required this.location,
    required this.keyboard,
    required this.destinations,
    required this.selected,
    required this.banner,
    required this.child,
  });

  final String location;
  final bool keyboard;
  final List<NavDestination> destinations;
  final int? selected;

  /// The live-ride banner while a ride is in progress, else null.
  final Widget? banner;
  final Widget child;

  @override
  State<_PhoneFrame> createState() => _PhoneFrameState();
}

class _PhoneFrameState extends State<_PhoneFrame> {
  bool _hidden = false;

  @override
  void didUpdateWidget(_PhoneFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A new screen starts with the pill in view.
    if (oldWidget.location != widget.location) _hidden = false;
  }

  bool _onScroll(ScrollNotification n) {
    // Only the page's own list: a carousel or a map inside it must not move the pill.
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    if (n is ScrollUpdateNotification && n.dragDetails != null) {
      final delta = n.scrollDelta ?? 0;
      final atTop = n.metrics.pixels <= n.metrics.minScrollExtent;
      if (atTop || delta < -AppNav.scrollThreshold) {
        _set(false);
      } else if (delta > AppNav.scrollThreshold) {
        _set(true);
      }
    }
    return false;
  }

  void _set(bool hidden) {
    if (_hidden != hidden) setState(() => _hidden = hidden);
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    // The keyboard replaces the pill; the page then resizes and needs no room for it.
    final showPill = !widget.keyboard;
    final hidden = _hidden && !reduceMotion(context);
    // The banner keeps its place when the pill hides on scroll (it drops to the pill's slot), and the
    // page always leaves room for both, so the list never jumps under a finger.
    final bannerRoom = widget.banner == null
        ? 0.0
        : AppNav.bannerHeight + AppNav.bannerGap;
    final room = (showPill ? AppNav.pillClearance : 0.0) + bannerRoom;
    final safeBottom = media.padding.bottom;
    final pillSlot = showPill && !hidden
        ? AppNav.pillHeight + AppNav.bannerGap
        : 0.0;
    return Stack(
      children: [
        Positioned.fill(
          child: MediaQuery(
            // Pages read the bottom padding to clear what floats over them.
            data: media.copyWith(
              padding: media.padding.copyWith(
                bottom: media.padding.bottom + room,
              ),
              viewPadding: media.viewPadding.copyWith(
                bottom: media.viewPadding.bottom + room,
              ),
            ),
            child: NotificationListener<ScrollNotification>(
              onNotification: _onScroll,
              child: widget.child,
            ),
          ),
        ),
        AnimatedPositioned(
          duration: motionDuration(context, AppMotion.standard),
          curve: motionCurve(context, AppMotion.emphasized),
          left: AppNav.pillMargin,
          right: AppNav.pillMargin,
          bottom: safeBottom + AppNav.pillMargin + pillSlot,
          child: _BannerSwitcher(
            maxWidth: AppNav.pillMaxWidth,
            child: widget.banner,
          ),
        ),
        if (showPill)
          FloatingNavPill(
            visible: !hidden,
            selected: widget.selected,
            onSelected: (i) => context.go(widget.destinations[i].path),
            items: [
              for (final destination in widget.destinations)
                (
                  key: Key('tab-${destination.id}'),
                  icon: Icon(destination.icon),
                  selectedIcon: Icon(destination.selectedIcon),
                  label: destination.label,
                ),
            ],
          ),
      ],
    );
  }
}

/// Fades and grows the live-ride banner in and out, and stops animating under reduced motion.
class _BannerSwitcher extends StatelessWidget {
  const _BannerSwitcher({required this.child, this.maxWidth});

  final Widget? child;
  final double? maxWidth;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: motionDuration(context, AppMotion.standard),
    switchInCurve: motionCurve(context, AppMotion.emphasized),
    transitionBuilder: (child, animation) => FadeTransition(
      opacity: animation,
      child: SizeTransition(sizeFactor: animation, child: child),
    ),
    child: child == null
        ? const SizedBox.shrink(key: ValueKey('no-banner'))
        : Center(
            key: const ValueKey('banner'),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: maxWidth ?? double.infinity,
              ),
              child: child,
            ),
          ),
  );
}

/// A wide window's content with the live-ride banner along its foot.
class _WithBanner extends StatelessWidget {
  const _WithBanner({required this.banner, required this.child});

  final Widget? banner;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(child: child),
      _BannerSwitcher(
        maxWidth: AppLayout.contentMax,
        child: banner == null
            ? null
            : Padding(
                padding: const EdgeInsets.all(AppNav.pillMargin),
                child: banner,
              ),
      ),
    ],
  );
}

/// Asks "How do you ride?" once, for an account that has not chosen: on the first sign-in, and never again once
/// the account holds a mode. It draws nothing itself: the question is a sheet over the page.
class RiderModePrompt extends ConsumerStatefulWidget {
  const RiderModePrompt({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<RiderModePrompt> createState() => _RiderModePromptState();
}

class _RiderModePromptState extends ConsumerState<RiderModePrompt> {
  bool _opening = false;

  Future<void> _ask() async {
    if (!mounted) return;
    // Handled as soon as it opens, so the question appears at most once in this session.
    ref.read(riderModeViewModelProvider.notifier).promptShown();
    await showRiderModeSheet(context, firstTime: true);
    _opening = false;
  }

  @override
  Widget build(BuildContext context) {
    final asking =
        ref.watch(riderModeSituationProvider).prompt &&
        !ref.watch(riderModeViewModelProvider).promptHandled;
    if (asking && !_opening) {
      _opening = true;
      // After this frame: a sheet cannot open while the shell is building.
      WidgetsBinding.instance.addPostFrameCallback((_) => _ask());
    }
    return widget.child;
  }
}

/// The notifications button with its unread count, the same in the page header and the rail.
class NotificationsButton extends StatelessWidget {
  const NotificationsButton({
    super.key,
    required this.unread,
    this.selected = false,
  });

  final int unread;
  final bool selected;

  @override
  Widget build(BuildContext context) => IconButton(
    key: const Key('open-notifications'),
    tooltip: unread == 0
        ? context.l10n.notifications
        : context.l10n.notificationsUnread(unread),
    isSelected: selected,
    icon: Badge(
      isLabelVisible: unread > 0,
      label: Text('$unread'),
      child: const Icon(Icons.notifications_none),
    ),
    onPressed: () => context.push('/notifications'),
  );
}

/// The rail from 600 to 1199 dp: the destinations as icons with their labels under them, and the
/// notifications and the account at the foot. A rider without a club sees "Club", which is the page that
/// offers the start and join choices. It draws no line: a tonal surface sets it apart from the page.
class _CollapsedRail extends StatelessWidget {
  const _CollapsedRail({
    required this.destinations,
    required this.selected,
    required this.location,
    required this.unread,
    required this.name,
    required this.isAdmin,
    required this.signedOut,
  });

  final List<NavDestination> destinations;
  final int? selected;
  final String location;
  final int unread;
  final String? name;
  final bool isAdmin;
  final VoidCallback signedOut;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      key: const Key('nav-rail'),
      width: AppNav.railWidth,
      color: scheme.surfaceContainer,
      child: SafeArea(
        right: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSpacing.lg),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                children: [
                  for (final (i, destination) in destinations.indexed)
                    _RailDestination(
                      key: Key('rail-${destination.id}'),
                      icon: Icon(
                        i == selected
                            ? destination.selectedIcon
                            : destination.icon,
                      ),
                      label: destination.label,
                      selected: i == selected,
                      onTap: () => context.go(destination.path),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Column(
                spacing: AppSpacing.xs,
                children: [
                  NotificationsButton(
                    unread: unread,
                    selected: location == '/notifications',
                  ),
                  _AccountMenu(
                    name: name,
                    isAdmin: isAdmin,
                    signedOut: signedOut,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The Progress pages that belong to the Progress destination rather than being pushed over it. Their
/// back leads to the overview and the destination stays lit.
const _sectionRoots = <String, String>{
  '/progress/fitness': '/progress',
  '/progress/power': '/progress',
  '/progress/totals': '/progress',
  '/progress/wellbeing': '/progress',
};

String? _sectionRootOf(String location) => _sectionRoots[location];

/// The navigation from 1200 dp: the wordmark, the destinations with their pages under the sections, the
/// rider's club last, and the privacy note, profile and account at the foot. A section opens by itself when a
/// page inside it opens, and stays open once the member has opened it.
class NavSidebar extends StatefulWidget {
  const NavSidebar({
    super.key,
    required this.location,
    required this.destinations,
    required this.unread,
    required this.name,
    required this.isAdmin,
    required this.signedOut,
  });

  /// The route on screen: the page it names sits on the soft accent ground.
  final String location;

  /// The destinations: one with pages is a section, one without is a link. A rider with no club has a plain
  /// link to the join page where the club's section would be.
  final List<NavDestination> destinations;
  final int unread;
  final String? name;
  final bool isAdmin;
  final VoidCallback signedOut;

  @override
  State<NavSidebar> createState() => _NavSidebarState();
}

class _NavSidebarState extends State<NavSidebar> {
  /// The sections showing their pages; the rest are folded away.
  final _open = <String>{};

  Iterable<String> _sectionsHolding(String location) => [
    for (final destination in widget.destinations)
      if (destination.pages.any((page) => page.path == location))
        destination.id,
  ];

  @override
  void initState() {
    super.initState();
    _open.addAll(_sectionsHolding(widget.location));
  }

  @override
  void didUpdateWidget(NavSidebar oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The page's own section opens; the sections the member opened stay open.
    if (oldWidget.location != widget.location) {
      _open.addAll(_sectionsHolding(widget.location));
    }
  }

  void _toggle(String id) => setState(() {
    if (!_open.remove(id)) _open.add(id);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      key: const Key('nav-sidebar'),
      width: AppNav.railExpandedWidth,
      color: scheme.surfaceContainer,
      child: SafeArea(
        right: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.xl,
                AppSpacing.xl,
                AppSpacing.lg,
              ),
              child: Text(
                'Velomine',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: VelomineText.of(context).brand,
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                children: [
                  for (final destination in widget.destinations)
                    if (destination.pages.isEmpty)
                      _SidebarLink(
                        key: Key('rail-${destination.id}'),
                        label: destination.label,
                        icon: destination.icon,
                        // Without a club the club entry opens the join page.
                        selected:
                            destination.holds(widget.location) ||
                            (destination.id == 'club' &&
                                widget.location == '/join'),
                        onTap: () => context.go(
                          destination.id == 'club' ? '/join' : destination.path,
                        ),
                      )
                    else ...[
                      _SidebarSection(
                        key: Key('rail-${destination.id}'),
                        label: destination.sidebarLabel ?? destination.label,
                        icon: destination.icon,
                        open: _open.contains(destination.id),
                        selected: destination.pages.any(
                          (page) => page.path == widget.location,
                        ),
                        onTap: () => _toggle(destination.id),
                      ),
                      if (_open.contains(destination.id))
                        for (final page in destination.pages)
                          _SidebarLink(
                            key: page.key,
                            label: page.label,
                            indented: true,
                            selected: page.path == widget.location,
                            onTap: () => context.go(page.path),
                          ),
                    ],
                ],
              ),
            ),
            const _PrivacyNote(),
            _SidebarLink(
              key: const Key('sidebar-profile'),
              label: l10n.profileTitle,
              icon: Icons.person_outline,
              selected: widget.location == '/profile',
              onTap: () => context.push('/profile'),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  const ThemeChoiceButton(),
                  NotificationsButton(
                    unread: widget.unread,
                    selected: widget.location == '/notifications',
                  ),
                  const Spacer(),
                  _AccountMenu(
                    name: widget.name,
                    isAdmin: widget.isAdmin,
                    signedOut: widget.signedOut,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A section of the sidebar: its icon, its name and a chevron that folds its pages away.
class _SidebarSection extends StatelessWidget {
  const _SidebarSection({
    super.key,
    required this.label,
    required this.icon,
    required this.open,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool open;

  /// A page inside the section is the one on screen.
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      expanded: open,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppNav.itemMinHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              spacing: AppSpacing.sm,
              children: [
                Icon(
                  icon,
                  size: AppIconSize.medium,
                  color: selected
                      ? VelomineColors.of(context).accentStrong
                      : scheme.onSurfaceVariant,
                ),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VelomineText.of(context).navLabel,
                  ),
                ),
                AnimatedRotation(
                  turns: open ? 0.5 : 0,
                  duration: motionDuration(context, AppMotion.standard),
                  child: Icon(
                    Icons.expand_more,
                    size: AppIconSize.compact,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One page of the sidebar: indented under its section's icon, or a destination of its own.
class _SidebarLink extends StatelessWidget {
  const _SidebarLink({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.indented = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  /// Under a section's icon, a page starts where the section's name does.
  final bool indented;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Semantics(
        selected: selected,
        button: true,
        excludeSemantics: true,
        label: label,
        onTap: onTap,
        child: Material(
          color: selected ? scheme.primaryContainer : Colors.transparent,
          shape: const StadiumBorder(),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppNav.itemMinHeight,
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  indented ? AppSpacing.xxl : AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.sm,
                ),
                child: Row(
                  spacing: AppSpacing.sm,
                  children: [
                    if (icon case final icon?)
                      Icon(
                        icon,
                        size: AppIconSize.medium,
                        color: scheme.onSurfaceVariant,
                      ),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VelomineText.of(context).navLabel.copyWith(
                          color: selected ? scheme.onPrimaryContainer : null,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The promise under the navigation: a member's data is private until they share it. It points at
/// the privacy screen, which is where they check that.
class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: InkWell(
        key: const Key('sidebar-privacy'),
        borderRadius: BorderRadius.circular(AppRadius.medium),
        onTap: () => context.push('/privacy'),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.sm,
            children: [
              Icon(
                Icons.shield_outlined,
                size: AppIconSize.compact,
                color: scheme.onSurfaceVariant,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      l10n.privacyCardTitle,
                      style: text.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      l10n.privacyCardBody,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One destination of the collapsed rail: the icon in a pill with the label under it.
class _RailDestination extends StatelessWidget {
  const _RailDestination({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Widget icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Semantics(
        selected: selected,
        button: true,
        excludeSemantics: true,
        label: label,
        onTap: onTap,
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppNav.pillHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: AppSpacing.xs,
              children: [
                Container(
                  width: AppNav.railIndicatorWidth,
                  height: AppNav.railIndicatorHeight,
                  alignment: Alignment.center,
                  decoration: ShapeDecoration(
                    color: selected
                        ? scheme.primaryContainer
                        : Colors.transparent,
                    shape: const StadiumBorder(),
                  ),
                  child: IconTheme.merge(
                    data: IconThemeData(
                      color: selected
                          ? scheme.onPrimaryContainer
                          : scheme.onSurfaceVariant,
                    ),
                    child: icon,
                  ),
                ),
                MediaQuery.withClampedTextScaling(
                  maxScaleFactor: AppNav.maxLabelScale,
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: VelomineText.of(context).navLabel.copyWith(
                      color: selected
                          ? scheme.onPrimaryContainer
                          : scheme.onSurface,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Profile, admin and signing out, behind the account icon instead of three buttons in the title bar.
class _AccountMenu extends ConsumerWidget {
  const _AccountMenu({
    required this.name,
    required this.isAdmin,
    required this.signedOut,
    this.avatar = false,
  });

  final String? name;
  final bool isAdmin;
  final VoidCallback signedOut;

  /// A phone shows the member's initial in a circle instead of a generic outline, and carries the
  /// theme inside the menu because the title bar has no room for its own button.
  final bool avatar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final initial = name?.trim();
    return PopupMenuButton<String>(
      key: const Key('account-menu'),
      tooltip: l10n.accountMenu,
      icon: avatar
          ? CircleAvatar(
              radius: AppRadius.medium,
              backgroundColor: scheme.primaryContainer,
              foregroundColor: scheme.onPrimaryContainer,
              child: initial == null || initial.isEmpty
                  ? Icon(
                      Icons.person_outline,
                      size: AppIconSize.medium,
                      color: scheme.onPrimaryContainer,
                    )
                  : Text(
                      initial.characters.first.toUpperCase(),
                      style: text.labelLarge?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            )
          : const Icon(Icons.account_circle_outlined),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      onSelected: (choice) {
        if (choice.startsWith('theme-')) {
          final mode = ThemeMode.values.firstWhere(
            (m) => m.name == choice.substring('theme-'.length),
          );
          ref.read(themeChoiceViewModelProvider.notifier).choose(mode);
          return;
        }
        switch (choice) {
          case 'profile':
            context.push('/profile');
          case 'admin':
            context.push('/admin');
          case 'feedback':
            ref.read(linkOpenerProvider)(feedbackUrl);
          default:
            signedOut();
        }
      },
      itemBuilder: (context) => [
        if (name != null) ...[
          PopupMenuItem(
            enabled: false,
            child: Text(
              name!,
              style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const PopupMenuDivider(),
        ],
        PopupMenuItem(
          key: const Key('account-profile'),
          value: 'profile',
          child: Text(l10n.profileTitle),
        ),
        if (isAdmin)
          PopupMenuItem(
            key: const Key('account-admin'),
            value: 'admin',
            child: Text(l10n.navAdmin),
          ),
        if (avatar) ...[
          const PopupMenuDivider(),
          ..._themeChoices(
            context,
            ref.watch(themeChoiceViewModelProvider).value ?? ThemeMode.system,
          ),
        ],
        const PopupMenuDivider(),
        PopupMenuItem(
          key: const Key('account-feedback'),
          value: 'feedback',
          child: Text(l10n.sendFeedback),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          key: const Key('account-sign-out'),
          value: 'sign-out',
          child: Text(l10n.signOut),
        ),
      ],
    );
  }
}

/// The project's feedback form on the public site: it reaches whoever builds Velomine, whichever server the member
/// uses, and is anonymous, so the app sends nothing with it.
final feedbackUrl = Uri.parse('https://velomine.eu/feedback/');

/// The three themes, the current one check-marked. They are ordinary menu entries: choosing one
/// sets the theme and closes the menu, the same way the toolbar's own button does.
List<PopupMenuEntry<String>> _themeChoices(
  BuildContext context,
  ThemeMode mode,
) => [
  for (final m in [ThemeMode.light, ThemeMode.dark, ThemeMode.system])
    PopupMenuItem<String>(
      key: Key('theme-${m.name}'),
      value: 'theme-${m.name}',
      child: ListTile(
        leading: Icon(ThemeChoiceButton.iconOf(m)),
        title: Text(ThemeChoiceButton.nameOf(context, m)),
        trailing: m == mode ? const Icon(Icons.check) : null,
        contentPadding: EdgeInsets.zero,
      ),
    ),
];
