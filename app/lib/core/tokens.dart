import 'package:flutter/animation.dart' show Cubic, Curve;
import 'package:flutter/painting.dart' show Color, Size;

/// Layout constants shared by every screen, so a gap or a corner is the same number everywhere.
/// Colours and type come from the theme; these are the numbers the theme does not carry. Spacing and radii are
/// the `space-*` and `radius-*` tokens of docs/design/tokens.json (test/design_tokens_test.dart checks them).
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
}

abstract final class AppRadius {
  static const double small = 8;
  static const double medium = 16;
  static const double large = 28;

  /// The top corners of a bottom sheet.
  static const double sheet = 28;

  /// A card that needs to stand out of the page, for an overlay or a selected state.
  static const double xlarge = 32;

  /// A pill: buttons, chips, segmented controls, the nav pill.
  static const double pill = 999;
}

/// Where the layout changes shape: a phone, a tablet, a desktop window.
abstract final class AppBreakpoint {
  /// Narrower than this is a phone: the bottom bar and one column.
  static const double compactWidth = 600;

  /// From this width the sidebar replaces the rail and pages may use two columns.
  static const double expandedWidth = 1200;
}

/// The measure and the margin of a page, the same on every screen.
abstract final class AppLayout {
  /// A list or a dashboard.
  static const double contentMax = 1160;

  /// A form or a page of prose, which reads better short.
  static const double contentNarrow = 720;

  static const double gutter = 32;
  static const double gutterMedium = 24;
  static const double gutterCompact = 16;

  /// The page margin for [width]: wide windows get more air than a phone.
  static double gutterFor(double width) => width >= AppBreakpoint.expandedWidth
      ? gutter
      : width >= AppBreakpoint.compactWidth
      ? gutterMedium
      : gutterCompact;
}

/// The page header that [PageScaffold] draws: a toolbar row with a large title that collapses into it.
abstract final class AppHeader {
  /// The pinned toolbar row: back arrow, collapsed title and the page's buttons.
  static const double toolbarHeight = 64;

  /// Room under the large title before the content starts.
  static const double bottomGap = AppSpacing.md;

  /// Line heights the large block is sized from, as multiples of the font size.
  static const double titleLineHeight = 1.4;
  static const double textLineHeight = 1.4;

  /// The most the toolbar's buttons grow with the text scale: the row is one fixed height, so a button
  /// that grew with it would not fit beside the title.
  static const double maxToolbarTextScale = 1.3;
}

abstract final class AppMotion {
  static const fast = Duration(milliseconds: 120);
  static const standard = Duration(milliseconds: 220);
  static const slow = Duration(milliseconds: 320);

  /// A surface that leaves (a sheet, a dialog, the pill) goes faster than it came: 120 ms, accelerating out.
  static const exit = Duration(milliseconds: 120);

  /// One half of the loading skeleton's pulse.
  static const pulse = Duration(seconds: 1);

  /// The supporter celebration's whole timeline, in milliseconds and as a duration.
  static const int celebrationMs = 5100;
  static const celebration = Duration(milliseconds: celebrationMs);

  /// A small overshoot that settles: things that arrive (a sheet, a pill, a chip).
  static const Curve spring = Cubic(0.34, 1.56, 0.64, 1);

  /// Fast out, slow in: things that move on the screen.
  static const Curve emphasized = Cubic(0.2, 0, 0, 1);

  /// Accelerating out: things that leave the screen, over [exit].
  static const Curve exitCurve = Cubic(0.3, 0, 1, 1);

  /// Content that changes size or place, over [slow] (`layout-transition`).
  static const Curve layoutCurve = Cubic(0.2, 0, 0, 1);
}

/// The bottom sheet that [SheetFrame] draws.
abstract final class AppSheet {
  /// The widest a sheet grows on a tablet or the web.
  static const double maxWidth = 640;

  /// The margin at the sides of the title, the fields and the pinned action.
  static const double gutter = AppSpacing.xl;
}

/// The kit's control sizes. A control drawn smaller than [tapTarget] keeps a [tapTarget] square around it.
abstract final class AppControl {
  /// The notifications and account buttons, the dialog's close: 40 px in the kit.
  static const double round = 40;

  /// The dot of a colour theme's accent beside its name in the picker: 8 px in the kit.
  static const double swatchDot = 8;

  /// A secondary button or dropdown trigger: 40 px high in the kit.
  static const double compact = 40;

  /// The kit's `⋯` on Profile: 44 px.
  static const double ghost = 44;

  /// The smallest area that takes a tap.
  static const double tapTarget = 48;

  /// The phone's status pill ("Requested"): 36 high, as the kit draws it.
  static const double pillCompact = 36;

  /// A chip and a segment of a segmented control: 36 high, `px 12`: a caption's 18, its hairline 2 and 8 above and below.
  /// The most a segmented control's labels grow with the system text size.
  static const double maxSegmentTextScale = 1.5;

  static const double chipHeight = 36;
  static const double chipVerticalPadding = 8;

  /// The row of a switch, a checkbox or a radio with its label: 48 high.
  static const double toggleRowHeight = 48;

  /// The switch: a 48 x 28 track, a 20 thumb inset by 4.
  static const double switchWidth = 48;
  static const double switchHeight = 28;
  static const double switchThumb = 20;
  static const double switchInset = 4;

  /// The checkbox: a 20 square with a 16 check.
  static const double checkbox = 20;
  static const double checkboxCheck = 16;

  /// The radio: a 20 ring 2 thick, a 10 dot when chosen.
  static const double radio = 20;
  static const double radioRing = 2;
  static const double radioDot = 10;

  /// A dropdown or menu panel: 160 to 280 wide, its rows 34 high with `px 12` and `py 8`.
  static const double menuMinWidth = 160;
  static const double menuMaxWidth = 280;
  static const double menuRowHeight = 34;
}

/// The bottom action bar that [PageScaffold] pins under a full-page form.
abstract final class AppBottomBar {
  /// The smallest height of the pinned button: a comfortable tap target.
  static const double buttonHeight = 48;

  /// The size of the progress ring shown in the button while it works.
  static const double busyIndicator = 20;
}

/// The block [LoadingState] fills while a page loads for the first time.
abstract final class AppLoading {
  /// The height of the centred indicator block.
  static const double blockHeight = 160;

  /// The height of one skeleton row from [LoadingState.rows].
  static const double rowHeight = 56;

  /// The height of one skeleton card in a list of cards, such as the rides.
  static const double cardRowHeight = 96;

  /// The size of the icon before an error line.
  static const double errorIcon = 18;

  /// The box around an indicator shown inside a row, such as "Reading file".
  static const double inlineIndicator = 16;
}

/// Where a number came from: the size of [SourceNote].
abstract final class AppSourceNote {
  /// The line's height: a comfortable tap target where the note opens something.
  static const double minHeight = 24;
}

/// The Velomine mark beside its "elomine", at the sidebar's and the sign-in page's size.
abstract final class AppBrand {
  static const Size markSidebar = Size(21, 20);
  static const Size markHero = Size(31, 30);

  /// How far the word tucks under the mark, so the V locks onto it.
  static const double markOverlap = 1;
}

/// The floating navigation pill the shell draws over a phone's content.
abstract final class AppNav {
  /// The collapsed rail's width: icons with labels under them, wide enough for `nav-label` 15 on one
  /// line in both languages ("Progressi" is the longest).
  static const double railWidth = 104;

  /// The expanded rail's width: the brand, labels beside the icons, the club and the privacy note.
  static const double railExpandedWidth = 240;

  /// The gap above and below a nav row in the sidebar and the rail: half of [AppSpacing.xs].
  static const double rowInset = 2;

  /// The pill's height: 4 of padding round a 48 item.
  static const double pillHeight = itemSize + 2 * AppSpacing.xs;

  /// One item of the pill, an icon alone at 48 square; the chosen one is as wide as its label needs.
  static const double itemSize = 48;

  /// The space between the pill and the bottom safe area, and between a banner and the screen edges.
  static const double pillMargin = AppSpacing.lg;

  /// The tallest a destination of the collapsed rail is: a tap target and an indicator over its label.
  static const double railItemHeight = 64;

  /// The pill never grows wider than this, so it stays a pill on a large phone.
  static const double pillMaxWidth = 420;

  /// The room a page leaves under its content, over the bottom safe area, so the last item clears the pill.
  static const double pillClearance = pillHeight + pillMargin;

  /// The blur behind the translucent pill, where the device can afford it (see `pillBlurOf`).
  static const double pillBlur = 20;

  /// The smallest height of a sidebar destination: a tap target.
  static const double itemMinHeight = 48;

  /// The ground behind a rail destination's icon, a pill in the mock-up.
  static const double railIndicatorWidth = 56;
  static const double railIndicatorHeight = 32;

  /// The least height of the live-ride banner, a comfortable tap target.
  static const double bannerHeight = 56;

  /// The space between the live-ride banner and the pill under it.
  static const double bannerGap = AppSpacing.sm;

  /// How opaque the glass turns where the blur cannot run: nearly solid, so the content behind never
  /// shows through unreadably.
  static const double pillOpacityNoBlur = 0.96;

  /// How far the pill slides down, in its own heights, when it hides: past the margin and safe area.
  static const double pillHiddenOffset = 2;

  /// The most the pill's labels grow with the system text size.
  static const double maxLabelScale = 1.2;

  /// How far a scroll must move, in logical pixels, before the pill hides or returns.
  static const double scrollThreshold = 4;
}

/// The fixed sizes inside the Progress cards: chart heights and the label columns of their rows.
/// The goal gauge: a half circle on a goal card.
abstract final class AppGauge {
  /// The arc's thickness, as the mock-up draws it.
  static const double thickness = 14;

  /// The height of the half circle, room for the percentage included.
  static const double height = 96;
}

abstract final class AppProgress {
  static const double fitnessChartHeight = 170;

  /// The readiness factor's effect bar: its length and thickness, and the column of the signed number.
  static const double effectBarWidth = 72;
  static const double effectBarHeight = 6;
  static const double loadChartHeight = 120;
  static const double effectWidth = 34;
  static const double scoreLabelWidth = 108;
  static const double dateWidth = 54;

  /// The column of a zone's label ("Z2") before its range and its bar.
  static const double zoneLabelWidth = 30;

  /// A ride's zone row, as its mock-up draws it: the zone's name and word, its range, its bar and its time.
  static const double zoneNameWidth = 120;
  static const double zoneRangeWidth = 92;
  static const double zoneTimeWidth = 56;

  /// The easy/moderate/hard bar of the Fitness page, as its mock-up's `zone-bar` draws it.
  static const double intensityBarHeight = 10;
}

/// The training screens: the shape strip of a session, and the date block of a week's row.
abstract final class AppTraining {
  static const double shapeHeight = 40;
  static const double sessionShapeHeight = 48;
  static const double dateWidth = 54;
  static const double stripIcon = 16;
}

/// The column widths of a figures table, such as the one under the totals chart.
abstract final class AppTable {
  /// A period's name, which reads long.
  static const double periodWidth = 140;

  /// A count of rides.
  static const double countWidth = 80;

  /// A distance, a time or a climb, right-aligned.
  static const double numberWidth = 96;
}

/// The sizes every chart draws with, so a chart looks the same on every page.
abstract final class AppChart {
  /// The height of a chart.
  static const double height = 180;

  /// The kit's map card on a ride's page is at least this tall: 280 on a phone, 420 wide.
  static const double mapMinHeightPhone = 280;
  static const double mapMinHeight = 420;

  /// A route page's map: 220 on a phone, 320 wide.
  static const double routeMapMinHeightPhone = 220;
  static const double routeMapMinHeight = 320;

  /// A bar's width as a share of its slot; the rest is the gap between bars.
  static const double barFraction = 0.52;

  /// The room left of the plot for the y-axis labels.
  static const double gutterLeft = 34;

  /// The room above a bar for its value, and under a bar for its date: a 12 px label is 16 dp tall and
  /// sits [AppSpacing.sm] under the plot, clear of the lowest value label that is centred on the plot's
  /// edge, so the strip has to hold both or the date is cut off.
  static const double valueLabelHeight = 16;
  static const double dateLabelHeight = 24;

  /// The dot on an area chart's latest point, and the width of its line.
  static const double dotRadius = 6;
  static const double lineWidth = 2;

  /// The width a date label needs, which sets how many bars may carry one.
  static const double minLabelWidth = 48;

  /// The label step on a phone, and from the tablet width up.
  static const int compactLabelStep = 3;
  static const int mediumLabelStep = 2;

  /// The colour dot before a legend's label.
  static const double legendDotSmall = 9;

  /// The thin colour bar of a legend, such as the heart-rate scale under a map.
  static const double legendBar = 6;
}

/// The sizes inside a stat card.
abstract final class AppStatCard {
  /// The height of the chip after a number.
  static const double stateHeight = 28;
}

/// The small badge beside a name or a title, as the mock-up's `vm-badge` draws it.
abstract final class AppBadgeSize {
  /// One line of the caption size (18) between 4 above and below, as the kit's badge draws it: 26.
  static const double height = 26;

  /// The room either side of the label: 8 px (`px 8`).
  static const double sidePadding = AppSpacing.sm;
}

/// The club page's cards.
abstract final class AppClub {
  /// The small icon before a status line.
  static const double inlineIcon = 18;

  /// The map of the location picker, which sits in the page's scroll view.
  static const double pickerMapHeight = 420;
}

/// The live recording card, while the activity follows a route.
abstract final class AppRecording {
  /// The route map at the top of the card, which the rider looks at while riding.
  static const double routeMapHeight = 220;

  /// The route's glow and its line, as every map draws a route.
  static const double routeGlowWidth = 14;
  static const double routeWidth = 4;

  /// The rider's position on the route.
  static const double riderDot = 14;
  static const double riderRing = 3;
}

/// The auth screens: one narrow column under the wordmark, centred on the page.
abstract final class AppAuth {
  /// The measure of the column, narrower than a page of prose.
  static const double width = 440;

  /// How much of the canvas lies over the backdrop photo, so the column stays readable: the kit draws 65 % on Night
  /// and 70 % on Day.
  static const double shadeNight = 0.65;
  static const double shadeDay = 0.7;
}

/// The initials avatar that stands for a member in a row or a list.
abstract final class AppAvatar {
  /// The circle's size, as the mock-up's `vm-avatar` draws it.
  static const double size = 40;
}

/// The grid of named numbers on a list card (`.vm-facts` in the mock-ups): as many columns as fit at
/// least [minColumn] wide, a caption over a body-weight number.
abstract final class AppFacts {
  static const double minColumn = 110;
}

/// The glyph sizes the screens draw outside a button: a row's leading icon, a banner's, an empty drop area's.
/// The route search's map and its pins.
abstract final class AppRouteSearch {
  /// The map beside the list, from 900 dp, and over it under that.
  static const double mapHeightSide = 560;
  static const double mapHeightStacked = 340;

  /// A route's start pin, the chosen one, and the ring that sets it off the tiles.
  static const double pin = 16;
  static const double pinSelected = 20;
  static const double pinRing = 3;

  /// The chosen route's line and the glow round it.
  static const double line = 4;
  static const double lineGlow = 3;
}

abstract final class AppIconSize {
  static const double small = 16;

  /// A chevron or a map control's glyph, a step under [medium].
  static const double compact = 18;
  static const double medium = 20;

  /// The section switcher's chevron, and the start or finish dot on a ride's map.
  static const double nav = 22;

  /// The navigation pill's icons, the notice icon of the auth page, Material's own default.
  static const double standard = 24;
  static const double large = 40;

  /// The place pin the location picker drops on its map.
  static const double marker = 44;
  static const double xlarge = 48;

  /// The bare icon of the kit's plain empty card.
  static const double plain = 32;
}

/// Line widths (`stroke-*` in docs/design/tokens.json): a hairline, a progress ring, a chart's lines and dots,
/// a route on a map.
abstract final class AppStroke {
  /// A divider, a chart's gridline, a touch guide.
  static const double hairline = 1;

  /// A dashed reference line (the average, the FTP), a chart's zero line and the rim of a small dot.
  static const double reference = 1.5;

  /// A busy indicator's ring, a chart's line, the rim of a dot.
  static const double line = 2;

  /// The rim round a chart's latest point, and a map dot's second ring.
  static const double heavy = 3;

  /// A ride's route on a map, and the selected lap over it.
  static const double route = 4;
  static const double routeBold = 6;
}

/// `opacity-disabled` in docs/design/tokens.json: how faint a control draws when it cannot be used.
abstract final class AppOpacity {
  static const double disabled = 0.4;
}

/// `shadow-float` (`0 12px 32px`), the one shadow of everything that floats; its colour is in the theme.
abstract final class AppShadow {
  static const double blur = 32;
  static const double offsetY = 12;
  static const double nightAlpha = 0.45;
  static const double dayAlpha = 0.12;
}

/// The failure list of a bulk upload scrolls inside a box this tall.
abstract final class AppBulkUpload {
  static const double failuresMaxHeight = 220;
}

/// `color-none` in docs/design/tokens.json: no colour at all, for a ground or a border that must not draw.
abstract final class AppColor {
  static const none = Color.fromARGB(0, 0, 0, 0);
}
