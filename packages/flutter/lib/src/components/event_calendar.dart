import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../internal/announce.dart';
import '../internal/calendar_month.dart';
import '../internal/clock.dart';
import '../internal/event_calendar_math.dart';
import '../internal/dashed_border.dart';
import '../internal/focus_ring.dart';
import '../internal/modifier_keys.dart';
import '../internal/pressable.dart';
import '../internal/theme_measures.dart';
import '../internal/time_text.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'button.dart';
import 'icon_button.dart';
import 'segmented_control.dart';
import 'skeleton.dart';
import '../internal/line_icons.dart';

/// How much of time a [RefractionEventCalendar] shows.
enum RefractionEventCalendarView {
  /// One day, by the hour.
  day,

  /// Seven days, by the hour.
  week,

  /// The weeks of a month.
  month,
}

/// The theme colour an event is filled with. The title and time are always
/// written on it, so colour is never the only sign of anything.
enum RefractionEventCalendarColor {
  /// The primary colour.
  primary,

  /// The secondary colour.
  secondary,

  /// The tertiary colour.
  tertiary,

  /// The accent colour.
  accent,

  /// The success colour.
  success,

  /// The warning colour.
  warning,

  /// The information colour.
  info,

  /// The destructive colour.
  destructive,

  /// The muted colour.
  muted,
}

/// How events that are on at the same time share a day of the week view.
enum RefractionEventCalendarOverlap {
  /// Side by side.
  columns,

  /// Each a step in from the one below, so that a narrow day keeps room for
  /// the titles. Those that start together are counted in "+N more".
  cascade,
}

/// How events are filled.
enum RefractionEventCalendarAppearance {
  /// The block is filled with the event's colour.
  solid,

  /// A light wash of the colour, its edge in the full colour and the text of
  /// the calendar.
  tint,
}

/// An event on a [RefractionEventCalendar].
///
/// [start] and [end] are read as a wall clock: their year, month, day, hour and
/// minute as they are. Give them in the time zone to be shown.
class RefractionEventCalendarEvent {
  /// Names the event. No two events have the same id.
  final String id;

  /// What the event is.
  final String title;

  /// When it starts.
  final DateTime start;

  /// When it ends; this moment is not part of it.
  final DateTime end;

  /// Whether it takes whole days. An event a day long or more is drawn so too.
  final bool allDay;

  /// The colour of its fill.
  final RefractionEventCalendarColor color;

  /// Says in words what the colour means.
  final String? category;

  /// Creates an event.
  const RefractionEventCalendarEvent({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    this.allDay = false,
    this.color = RefractionEventCalendarColor.primary,
    this.category,
  });
}

/// The time a new event was asked for.
class RefractionEventCalendarRange {
  /// When it starts.
  final DateTime start;

  /// When it ends; this moment is not part of it.
  final DateTime end;

  /// Whether whole days were chosen.
  final bool allDay;

  /// Creates a range.
  const RefractionEventCalendarRange({
    required this.start,
    required this.end,
    this.allDay = false,
  });

  @override
  bool operator ==(Object other) =>
      other is RefractionEventCalendarRange &&
      other.start == start &&
      other.end == end &&
      other.allDay == allDay;

  @override
  int get hashCode => Object.hash(start, end, allDay);

  @override
  String toString() => 'RefractionEventCalendarRange($start, $end, $allDay)';
}

const _months = CalendarMonth.defaultMonthLabels;
const _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

String _short(String name) => name.substring(0, 3);

String _viewName(RefractionEventCalendarView view) => switch (view) {
  RefractionEventCalendarView.day => 'Day',
  RefractionEventCalendarView.week => 'Week',
  RefractionEventCalendarView.month => 'Month',
};

String _previous(RefractionEventCalendarView view) => 'Previous ${view.name}';

String _next(RefractionEventCalendarView view) => 'Next ${view.name}';

String _longDate(DateTime day) =>
    '${_weekdays[day.weekday - 1]}, ${_months[day.month - 1]} ${day.day}, '
    '${day.year}';

String _shortDate(DateTime day) =>
    '${_short(_months[day.month - 1])} ${day.day}';

String _monthTitle(DateTime day) => '${_months[day.month - 1]} ${day.year}';

String _weekTitle(DateTime first, DateTime last) {
  if (first.year != last.year) {
    return '${_shortDate(first)}, ${first.year} – '
        '${_shortDate(last)}, ${last.year}';
  }
  final end = first.month == last.month ? '${last.day}' : _shortDate(last);
  return '${_shortDate(first)} – $end, ${last.year}';
}

String _time(int minutes) => formatTime(minutes, use24Hour: false);

String _more(int count) => '+$count more';

String _showMore(int count, String day) =>
    'Show $count more ${count == 1 ? 'event' : 'events'} on $day';

String _eventCount(int count) => switch (count) {
  0 => 'No events',
  1 => '1 event',
  _ => '$count events',
};

const _shortWeekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// The words and date formats of a [RefractionEventCalendar]. Dates and times
/// that are not given are written as the app's language does, on the clock the
/// person uses; the other words are in English.
class RefractionEventCalendarLabels {
  /// Names the whole calendar.
  final String calendar;

  /// The button that goes to today, and what marks today's date.
  final String today;

  /// Names the button that goes back.
  final String Function(RefractionEventCalendarView view) previous;

  /// Names the button that goes on.
  final String Function(RefractionEventCalendarView view) next;

  /// The name of each view.
  final String Function(RefractionEventCalendarView view) viewName;

  /// Marks whole days.
  final String allDay;

  /// The words for the events a month's cell has no room for.
  final String Function(int count) more;

  /// What a screen reader says for [more].
  final String Function(int count, String day) showMore;

  /// How many events a day of a month has.
  final String Function(int count) eventCount;

  /// Names the switch between the views.
  final String viewSwitch;

  /// What a screen reader says while the events are on their way.
  final String loading;

  /// The short names of the days of the week, Monday first.
  final List<String> weekdays;

  /// A day in full.
  final String Function(DateTime day) longDate;

  /// A day by its month and number.
  final String Function(DateTime day) shortDate;

  /// The title of a month.
  final String Function(DateTime day) monthTitle;

  /// The title of a week, from its first and last days.
  final String Function(DateTime first, DateTime last) weekTitle;

  /// A time of day, from minutes since midnight.
  final String Function(int minutes) time;

  /// Creates the words of a calendar.
  const RefractionEventCalendarLabels({
    this.calendar = 'Calendar',
    this.today = 'Today',
    this.previous = _previous,
    this.next = _next,
    this.viewName = _viewName,
    this.allDay = 'All day',
    this.more = _more,
    this.showMore = _showMore,
    this.eventCount = _eventCount,
    this.viewSwitch = 'Calendar view',
    this.loading = 'Loading…',
    this.weekdays = _shortWeekdays,
    this.longDate = _longDate,
    this.shortDate = _shortDate,
    this.monthTitle = _monthTitle,
    this.weekTitle = _weekTitle,
    this.time = _time,
  });

  /// These words, with the dates and times that are not given in the language
  /// and on the clock of [context].
  RefractionEventCalendarLabels _in(BuildContext context) {
    final words = Localizations.of<MaterialLocalizations>(
      context,
      MaterialLocalizations,
    );
    if (words == null) return this;
    final other = otherLanguageOf(context);
    final use24Hour = uses24HourClock(context);
    return RefractionEventCalendarLabels(
      calendar: calendar,
      today: today,
      previous: previous,
      next: next,
      viewName: viewName,
      allDay: allDay,
      more: more,
      showMore: showMore,
      eventCount: eventCount,
      viewSwitch: viewSwitch,
      loading: loading,
      weekdays: other != null && identical(weekdays, _shortWeekdays)
          ? [...other.narrowWeekdays.skip(1), other.narrowWeekdays.first]
          : weekdays,
      longDate: other != null && longDate == _longDate
          ? other.formatFullDate
          : longDate,
      shortDate: other != null && shortDate == _shortDate
          ? other.formatShortMonthDay
          : shortDate,
      monthTitle: other != null && monthTitle == _monthTitle
          ? other.formatMonthYear
          : monthTitle,
      weekTitle: other != null && weekTitle == _weekTitle
          ? (first, last) {
              final from = first.year == last.year
                  ? other.formatShortMonthDay(first)
                  : other.formatShortDate(first);
              return '$from – ${other.formatShortDate(last)}';
            }
          : weekTitle,
      time: time == _time
          ? (minutes) => formatTime(
              minutes,
              use24Hour: use24Hour,
              am: words.anteMeridiemAbbreviation,
              pm: words.postMeridiemAbbreviation,
            )
          : time,
    );
  }
}

/// The colours of one kind of event on a [RefractionEventCalendar]. What it
/// leaves out comes from the theme.
@immutable
class RefractionEventCalendarEventStyle {
  /// The fill.
  final Color? background;

  /// The fill under the pointer. Defaults to [background] under
  /// [RefractionEventCalendarStyle.eventHoverTint].
  final Color? hoverBackground;

  /// The title and the time.
  final Color? foreground;

  /// The bar at the start. Defaults to
  /// [RefractionEventCalendarStyle.eventBarColor].
  final Color? barColor;

  /// Creates the colours. Everything is optional.
  const RefractionEventCalendarEventStyle({
    this.background,
    this.hoverBackground,
    this.foreground,
    this.barColor,
  });
}

/// The look of a [RefractionEventCalendar], down to the pixel. What a field
/// leaves out comes from the theme's tokens. Its buttons follow
/// `RefractionButtonStyle` and its switch `RefractionSegmentedControlStyle`.
class RefractionEventCalendarStyle
    extends RefractionComponentStyle<RefractionEventCalendarStyle> {
  /// The surface, and the hairline that keeps two events apart.
  final Color? background;

  /// The title, the numbers of the days and the name of today's weekday.
  final Color? foreground;

  /// The outline of the surface, and the line below its header.
  final Color? borderColor;

  /// The width of the outline.
  final double? borderWidth;

  /// The corners of the surface.
  final BorderRadius? borderRadius;

  /// The shadows under the surface. It has none of its own.
  final List<BoxShadow>? shadow;

  /// The lines between days and hours. Defaults to [borderColor].
  final Color? lineColor;

  /// The dashed lines between the hours.
  final Color? halfHourLineColor;

  /// The name of the period, over a small title of the theme.
  final TextStyle? titleStyle;

  /// Weekdays, hours and "+2 more", over the theme's caption.
  final TextStyle? captionStyle;

  /// The number of a day, over the theme's body text.
  final TextStyle? dayStyle;

  /// The circle around today's number.
  final Color? todayBackground;

  /// Today's number.
  final Color? todayForeground;

  /// The days of the months before and after.
  final Color? outsideBackground;

  /// The numbers of the days of the months before and after.
  final Color? outsideForeground;

  /// An empty day or time under the pointer.
  final Color? hoverBackground;

  /// The days a drag goes over.
  final Color? chosenBackground;

  /// The dashed outline of the event being drawn.
  final Color? previewColor;

  /// The fill of the event being drawn. Defaults to a tint of [previewColor].
  final Color? previewBackground;

  /// The blocks that stand for the events while they load.
  final Color? loadingColor;

  /// The line across the current time.
  final Color? nowColor;

  /// The ring around the day, time or event that has the keyboard's focus.
  final Color? focusRingColor;

  /// The height of an hour. Large text makes it higher.
  final double? hourHeight;

  /// The width of the column of hours. Large text makes it wider.
  final double? gutterWidth;

  /// The height the hours of the day and week views scroll within, unless
  /// [RefractionEventCalendar.height] says it.
  final double? gridMaxHeight;

  /// The least width of a day in a week. A narrow calendar scrolls sideways.
  final double? dayWidth;

  /// The least height of a day in a month. It has room for all its rows of
  /// events unless set; with it a week is as high as its fullest day.
  final double? dayHeight;

  /// The corners of an event.
  final BorderRadius? eventBorderRadius;

  /// The text of an event, over the theme's caption. Its color comes from
  /// [events].
  final TextStyle? eventTextStyle;

  /// The bar at the start of an event. Defaults to a tint of its text.
  final Color? eventBarColor;

  /// What lies over the fill of an event under the pointer.
  final Color? eventHoverTint;

  /// Corrections for the events of single colours.
  final Map<RefractionEventCalendarColor, RefractionEventCalendarEventStyle>
  events;

  /// Creates a style. Everything is optional.
  const RefractionEventCalendarStyle({
    this.background,
    this.foreground,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.lineColor,
    this.halfHourLineColor,
    this.titleStyle,
    this.captionStyle,
    this.dayStyle,
    this.todayBackground,
    this.todayForeground,
    this.outsideBackground,
    this.outsideForeground,
    this.hoverBackground,
    this.chosenBackground,
    this.previewColor,
    this.previewBackground,
    this.loadingColor,
    this.nowColor,
    this.focusRingColor,
    this.hourHeight,
    this.gutterWidth,
    this.gridMaxHeight,
    this.dayWidth,
    this.dayHeight,
    this.eventBorderRadius,
    this.eventTextStyle,
    this.eventBarColor,
    this.eventHoverTint,
    this.events = const {},
  });

  @override
  RefractionEventCalendarStyle merge(RefractionEventCalendarStyle? other) {
    if (other == null) return this;
    return RefractionEventCalendarStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      lineColor: lineColor ?? other.lineColor,
      halfHourLineColor: halfHourLineColor ?? other.halfHourLineColor,
      titleStyle: other.titleStyle?.merge(titleStyle) ?? titleStyle,
      captionStyle: other.captionStyle?.merge(captionStyle) ?? captionStyle,
      dayStyle: other.dayStyle?.merge(dayStyle) ?? dayStyle,
      todayBackground: todayBackground ?? other.todayBackground,
      todayForeground: todayForeground ?? other.todayForeground,
      outsideBackground: outsideBackground ?? other.outsideBackground,
      outsideForeground: outsideForeground ?? other.outsideForeground,
      hoverBackground: hoverBackground ?? other.hoverBackground,
      chosenBackground: chosenBackground ?? other.chosenBackground,
      previewColor: previewColor ?? other.previewColor,
      previewBackground: previewBackground ?? other.previewBackground,
      loadingColor: loadingColor ?? other.loadingColor,
      nowColor: nowColor ?? other.nowColor,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      hourHeight: hourHeight ?? other.hourHeight,
      gutterWidth: gutterWidth ?? other.gutterWidth,
      gridMaxHeight: gridMaxHeight ?? other.gridMaxHeight,
      dayWidth: dayWidth ?? other.dayWidth,
      dayHeight: dayHeight ?? other.dayHeight,
      eventBorderRadius: eventBorderRadius ?? other.eventBorderRadius,
      eventTextStyle:
          other.eventTextStyle?.merge(eventTextStyle) ?? eventTextStyle,
      eventBarColor: eventBarColor ?? other.eventBarColor,
      eventHoverTint: eventHoverTint ?? other.eventHoverTint,
      events: {...other.events, ...events},
    );
  }
}

/// A [RefractionEventCalendarStyle] over the tokens of the theme.
class _Look {
  final RefractionThemeData data;
  final RefractionEventCalendarStyle? style;

  const _Look(this.data, this.style);

  Color get background => style?.background ?? data.colors.background;
  Color get foreground => style?.foreground ?? data.colors.foreground;
  Color get border => style?.borderColor ?? data.colors.border;
  double get borderWidth => style?.borderWidth ?? data.lineWidth;
  BorderRadius get radius =>
      style?.borderRadius ?? BorderRadius.circular(data.radiusLg);
  BorderSide get line => BorderSide(color: style?.lineColor ?? border);
  Color get chosen => style?.chosenBackground ?? data.colors.accent;
  Color get hover =>
      style?.hoverBackground ?? data.colors.muted.withValues(alpha: 0.5);
  Color get ring => style?.focusRingColor ?? data.colors.ring;
  BorderRadius get eventRadius =>
      // Rounder than this, a bar one line high would cut off its colored edge.
      style?.eventBorderRadius ??
      BorderRadius.circular((data.radiusSm - 2).clamp(0, 8));

  TextStyle get title => data.resolvedTypography.title
      .apply(fontSizeFactor: 0.8)
      .copyWith(
        color: foreground,
        fontWeight: FontWeight.w600,
        height: 1.5,
        letterSpacing: 0,
        fontFeatures: const [FontFeature.tabularFigures()],
      )
      .merge(style?.titleStyle);

  TextStyle get caption => data.resolvedTypography.caption
      .copyWith(
        color: data.colors.mutedForeground,
        fontFeatures: const [FontFeature.tabularFigures()],
      )
      .merge(style?.captionStyle);

  TextStyle get day => data.resolvedTypography.body
      .copyWith(
        color: foreground,
        fontFeatures: const [FontFeature.tabularFigures()],
      )
      .merge(style?.dayStyle);

  /// The tight line of the web themes.
  TextStyle get event => data.resolvedTypography.caption
      .copyWith(height: 1.3)
      .merge(style?.eventTextStyle);

  /// The ring of a day or time lies inside it, where no neighbour covers it.
  BoxDecoration? cursor(bool shown) => shown
      ? BoxDecoration(
          border: Border.all(color: ring, width: data.focusRingWidth),
        )
      : null;

  ({Color background, Color hover, Color foreground, Color bar}) eventColors(
    RefractionEventCalendarColor color, {
    bool tint = false,
  }) {
    final colors = data.colors;
    final (fill, on) = switch (color) {
      RefractionEventCalendarColor.primary => (
        colors.primary,
        colors.primaryForeground,
      ),
      RefractionEventCalendarColor.secondary => (
        colors.secondary,
        colors.secondaryForeground,
      ),
      RefractionEventCalendarColor.tertiary => (
        colors.tertiary,
        colors.tertiaryForeground,
      ),
      RefractionEventCalendarColor.accent => (
        colors.accent,
        colors.accentForeground,
      ),
      RefractionEventCalendarColor.success => (
        colors.success,
        colors.successForeground,
      ),
      RefractionEventCalendarColor.warning => (
        colors.warning,
        colors.warningForeground,
      ),
      RefractionEventCalendarColor.info => (colors.info, colors.infoForeground),
      RefractionEventCalendarColor.destructive => (
        colors.destructive,
        colors.destructiveForeground,
      ),
      RefractionEventCalendarColor.muted => (colors.muted, colors.foreground),
    };
    final own = style?.events[color];
    var background = own?.background ?? fill;
    var foreground = own?.foreground ?? on;
    var bar = own?.barColor ?? style?.eventBarColor;
    if (tint) {
      // A fill as pale as the page would leave an edge nobody sees.
      final pale = switch (color) {
        RefractionEventCalendarColor.secondary ||
        RefractionEventCalendarColor.accent ||
        RefractionEventCalendarColor.muted => true,
        _ => false,
      };
      final edge = pale ? colors.mutedForeground : background;
      bar ??= edge;
      background = Color.alphaBlend(
        edge.withValues(alpha: 0.14),
        this.background,
      );
      foreground = this.foreground;
    }
    return (
      background: background,
      hover:
          own?.hoverBackground ??
          Color.alphaBlend(
            style?.eventHoverTint ?? colors.foreground.withValues(alpha: 0.08),
            background,
          ),
      foreground: foreground,
      bar: bar ?? foreground.withValues(alpha: 0.45),
    );
  }
}

/// The height of a line of [style] at the text size the person chose.
double _lineOf(BuildContext context, TextStyle style) =>
    MediaQuery.textScalerOf(context).scale(style.fontSize!) *
    (style.height ?? 1.25);

typedef _Entry = CalendarEntry<RefractionEventCalendarEvent>;
typedef _Piece = CalendarPiece<RefractionEventCalendarEvent>;

/// Events by day, week or month.
///
/// The calendar never reads the clock: give [now]. The view and the day shown
/// are its own unless [view] and [date] are given.
///
/// A click or tap on empty time asks for a new event there; a mouse drag, or a
/// long press and drag, covers more. When the grid has focus the arrow keys
/// move over days and times, Page Up and Page Down over months, weeks or days,
/// Home and End to the edges, and Enter or Space asks for a new event. Tab goes
/// on to the events. There the arrow keys go from one to the next in the order
/// of time, Home and End to the first and the last, and Escape comes back.
///
/// Dates and times are written as the app's language does unless [labels] has
/// other ways.
///
/// ```dart
/// RefractionEventCalendar(
///   now: DateTime(2026, 10, 14, 9, 30),
///   events: [
///     RefractionEventCalendarEvent(
///       id: 'review',
///       title: 'Design review',
///       start: DateTime(2026, 10, 14, 10),
///       end: DateTime(2026, 10, 14, 11),
///     ),
///   ],
///   onSelectEvent: (event) => open(event.id),
/// )
/// ```
class RefractionEventCalendar extends StatefulWidget {
  /// The events, in any order.
  final List<RefractionEventCalendarEvent> events;

  /// The moment it is now, for today and the line across the current time.
  final DateTime now;

  /// The view shown. Leave it out to let the calendar keep it.
  final RefractionEventCalendarView? view;

  /// The view to start with when [view] is left out.
  final RefractionEventCalendarView initialView;

  /// Told when another view is chosen.
  final ValueChanged<RefractionEventCalendarView>? onViewChanged;

  /// A day within the period shown. Leave it out to let the calendar keep it.
  final DateTime? date;

  /// The day to start with when [date] is left out; today if this is too.
  final DateTime? initialDate;

  /// Told when another period is gone to.
  final ValueChanged<DateTime>? onDateChanged;

  /// Told the time a new event is asked for. Without it an empty time does
  /// nothing.
  final ValueChanged<RefractionEventCalendarRange>? onCreate;

  /// Told which event was pressed. Without it, and without [onSelectEventAt],
  /// the events are only read.
  final ValueChanged<RefractionEventCalendarEvent>? onSelectEvent;

  /// Told which event was pressed and where it is in the window, to open
  /// something next to it. [onSelectEvent] is told as well.
  final void Function(RefractionEventCalendarEvent event, Rect area)?
  onSelectEventAt;

  /// Whether the events are on their way. Blocks stand for them where there are
  /// none yet; those there are stay.
  final bool loading;

  /// The first day of the week, as a [DateTime.weekday].
  final int weekStartsOn;

  /// The first hour of the day and week views. They start earlier for an event
  /// that would not be seen. Held within 0 to 23.
  final int dayStartHour;

  /// The hour the day and week views stop at. They stop later for an event that
  /// would not be seen. Held within an hour after the start and 24.
  final int dayEndHour;

  /// The step of the time grid, and of new events, in minutes. Held within 1
  /// to 60.
  final int slotMinutes;

  /// How many rows of events a month's cell has.
  final int maxEventsPerCell;

  /// The height the hours of the day and week views scroll within. Defaults to
  /// [RefractionEventCalendarStyle.gridMaxHeight], or else 560.
  final double? height;

  /// How events at the same time share a day of the week view. A day on its
  /// own has columns.
  final RefractionEventCalendarOverlap eventOverlap;

  /// An event that a cascade always shows, such as the one just saved.
  final String? leadEventId;

  /// How events are filled.
  final RefractionEventCalendarAppearance eventAppearance;

  /// The words and date formats.
  final RefractionEventCalendarLabels labels;

  /// The look of this one calendar, over the theme's.
  final RefractionEventCalendarStyle? style;

  /// Creates a calendar.
  const RefractionEventCalendar({
    super.key,
    required this.events,
    required this.now,
    this.view,
    this.initialView = RefractionEventCalendarView.week,
    this.onViewChanged,
    this.date,
    this.initialDate,
    this.onDateChanged,
    this.onCreate,
    this.onSelectEvent,
    this.onSelectEventAt,
    this.loading = false,
    this.weekStartsOn = DateTime.sunday,
    this.dayStartHour = 0,
    this.dayEndHour = 24,
    this.slotMinutes = 30,
    this.maxEventsPerCell = 3,
    this.height,
    this.eventOverlap = RefractionEventCalendarOverlap.columns,
    this.leadEventId,
    this.eventAppearance = RefractionEventCalendarAppearance.solid,
    this.labels = const RefractionEventCalendarLabels(),
    this.style,
  }) : assert(weekStartsOn >= 1 && weekStartsOn <= 7, 'weekStartsOn is 1 to 7'),
       assert(maxEventsPerCell > 0, 'maxEventsPerCell must be more than 0');

  @override
  State<RefractionEventCalendar> createState() =>
      _RefractionEventCalendarState();
}

/// The range being dragged out: minutes of one day, or whole days.
class _Drag {
  final bool days;
  final DateTime anchorDay;
  final int anchor;
  DateTime day;
  int minutes;

  _Drag({required this.days, required this.anchorDay, this.anchor = 0})
    : day = anchorDay,
      minutes = anchor;
}

class _RefractionEventCalendarState extends State<RefractionEventCalendar> {
  static const double _dayNumberSize = 28;
  static const double _leastBarHeight = 24;

  /// The width a day of a month needs to name the month beside its number.
  static const double _monthNameRoom = 56;

  /// How far in a step of a cascade goes.
  static const double _cascadeStep = 12;

  /// The room between a line and an event, and between two events.
  static const double _gap = 2;

  final _gridFocus = FocusNode(debugLabel: 'RefractionEventCalendar');
  final _vertical = ScrollController();
  final _horizontal = ScrollController();
  late RefractionEventCalendarView _view = widget.initialView;
  late DateTime _date = calendarDay(widget.initialDate?.toLocal() ?? _now);
  late DateTime _cursorDay = _anchor;
  late int _minutes = _now.hour * 60 + _now.minute;
  _Drag? _drag;

  /// The minutes the hours shown start and end at: those asked for, and more
  /// where an event would have no place in them. Set by every build.
  (int, int) _hours = (0, minutesPerDay);

  /// The period the time grid was last scrolled to the current time for.
  Object? _scrolledFor;

  // Sizes from the last layout, to keep the cursor in view.
  double _slotHeight = 0;
  double _columnWidth = 0;
  double _gutter = 0;

  /// The room above the first hour, which half of its label needs.
  double _headroom = 0;

  /// How many events are drawn, to number them in the order of time.
  int _places = 0;

  late _Look _look;
  late RefractionEventCalendarLabels _labels;

  RefractionEventCalendarView get _shownView => widget.view ?? _view;
  DateTime get _anchor =>
      widget.date == null ? _date : calendarDay(widget.date!.toLocal());

  // A moment may come as UTC; its day and time are those of where it is read.
  DateTime get _now => widget.now.toLocal();
  int get _start => _hours.$1;
  int get _end => _hours.$2;
  int get _slot => widget.slotMinutes.clamp(1, 60);
  int get _lastSlot => _start + (_end - _start - 1) ~/ _slot * _slot;

  /// The start of the slot [minutes] falls in, within the hours shown.
  int _snap(int minutes) =>
      (((minutes - _start) / _slot).floor() * _slot + _start).clamp(
        _start,
        _lastSlot,
      );

  int get _cursorMinutes => _snap(_minutes);

  List<DateTime> get _days => switch (_shownView) {
    RefractionEventCalendarView.day => [_anchor],
    RefractionEventCalendarView.week => [
      for (var i = 0; i < 7; i++)
        addDays(startOfWeek(_anchor, widget.weekStartsOn), i),
    ],
    RefractionEventCalendarView.month => monthWeeks(
      _anchor,
      widget.weekStartsOn,
    ).expand((week) => week).toList(),
  };

  /// The cursor, brought into the days shown.
  DateTime get _cursor {
    final days = _days;
    return days.contains(_cursorDay) ? _cursorDay : _anchor;
  }

  @override
  void initState() {
    super.initState();
    _gridFocus.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(RefractionEventCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.loading && !oldWidget.loading) {
      announce(context, widget.labels.loading);
    }
  }

  @override
  void dispose() {
    _gridFocus.dispose();
    _vertical.dispose();
    _horizontal.dispose();
    super.dispose();
  }

  void _onFocus() => setState(() {});

  /// That time of [day], where the reader is.
  DateTime _moment(DateTime day, int minutes) =>
      DateTime(day.year, day.month, day.day, 0, minutes);

  void _setView(RefractionEventCalendarView view) {
    if (view == _shownView) return;
    setState(() => _view = view);
    widget.onViewChanged?.call(view);
  }

  void _setDate(DateTime day) {
    if (day == _anchor) return;
    setState(() => _date = day);
    widget.onDateChanged?.call(_moment(day, 0));
  }

  DateTime _step(DateTime day, int direction) => switch (_shownView) {
    RefractionEventCalendarView.day => addDays(day, direction),
    RefractionEventCalendarView.week => addDays(day, 7 * direction),
    RefractionEventCalendarView.month => addMonths(day, direction),
  };

  void _goToToday() {
    final today = calendarDay(_now);
    setState(() => _cursorDay = today);
    _setDate(today);
  }

  void _createSlots(DateTime day, int a, int b) => widget.onCreate?.call(
    RefractionEventCalendarRange(
      start: _moment(day, math.min(a, b)),
      end: _moment(day, math.min(math.max(a, b) + _slot, _end)),
    ),
  );

  void _createDays(DateTime a, DateTime b) => widget.onCreate?.call(
    RefractionEventCalendarRange(
      start: _moment(a.isAfter(b) ? b : a, 0),
      end: _moment(addDays(a.isAfter(b) ? a : b, 1), 0),
      allDay: true,
    ),
  );

  /// Puts the cursor where the reader pressed.
  void _place(DateTime day, [int? minutes]) {
    _gridFocus.requestFocus();
    setState(() {
      _cursorDay = day;
      if (minutes != null) _minutes = minutes;
    });
  }

  void _createAtCursor() {
    if (_shownView == RefractionEventCalendarView.month) {
      _createDays(_cursor, _cursor);
    } else {
      _createSlots(_cursor, _cursorMinutes, _cursorMinutes);
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape && _drag != null) {
      setState(() => _drag = null);
      return KeyEventResult.handled;
    }
    if (!node.hasPrimaryFocus || shortcutModifierHeld()) {
      return KeyEventResult.ignored;
    }
    if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.space) {
      if (event is KeyDownEvent) _createAtCursor();
      return KeyEventResult.handled;
    }
    final view = _shownView;
    final month = view == RefractionEventCalendarView.month;
    final forward = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    final weekStart = startOfWeek(_cursor, widget.weekStartsOn);
    var day = _cursor;
    var minutes = _cursorMinutes;
    if (key == LogicalKeyboardKey.arrowLeft) {
      day = addDays(day, -forward);
    } else if (key == LogicalKeyboardKey.arrowRight) {
      day = addDays(day, forward);
    } else if (key == LogicalKeyboardKey.pageUp) {
      day = _step(day, -1);
    } else if (key == LogicalKeyboardKey.pageDown) {
      day = _step(day, 1);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      if (month) {
        day = addDays(day, -7);
      } else {
        minutes = math.max(_start, minutes - _slot);
      }
    } else if (key == LogicalKeyboardKey.arrowDown) {
      if (month) {
        day = addDays(day, 7);
      } else {
        minutes = math.min(_lastSlot, minutes + _slot);
      }
    } else if (key == LogicalKeyboardKey.home) {
      if (view == RefractionEventCalendarView.day) {
        minutes = _start;
      } else {
        day = weekStart;
      }
    } else if (key == LogicalKeyboardKey.end) {
      if (view == RefractionEventCalendarView.day) {
        minutes = _lastSlot;
      } else {
        day = addDays(weekStart, 6);
      }
    } else {
      return KeyEventResult.ignored;
    }
    // Whether the period must change, asked before the cursor moves.
    final leaves =
        !_days.contains(day) ||
        month && (day.month != _anchor.month || day.year != _anchor.year);
    setState(() {
      _cursorDay = day;
      _minutes = minutes;
    });
    if (leaves) _setDate(day);
    if (!month) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showCursor());
    }
    return KeyEventResult.handled;
  }

  /// The keys of the event at [place], a piece of which lies on [day].
  KeyEventResult _onEventKey(KeyEvent event, int place, DateTime day) {
    if (event is KeyUpEvent || shortcutModifierHeld()) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      _place(day);
      return KeyEventResult.handled;
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final to = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowDown => place + 1,
      LogicalKeyboardKey.arrowUp => place - 1,
      LogicalKeyboardKey.arrowRight => rtl ? place - 1 : place + 1,
      LogicalKeyboardKey.arrowLeft => rtl ? place + 1 : place - 1,
      LogicalKeyboardKey.home => 0,
      LogicalKeyboardKey.end => _places - 1,
      _ => null,
    };
    if (to == null) return KeyEventResult.ignored;
    for (final node in _gridFocus.descendants) {
      final block = node.context?.findAncestorWidgetOfExactType<_EventBlock>();
      if (block?.place != to.clamp(0, _places - 1)) continue;
      node.requestFocus();
      for (final policy in [
        ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      ]) {
        Scrollable.ensureVisible(node.context!, alignmentPolicy: policy);
      }
      break;
    }
    return KeyEventResult.handled;
  }

  static void _reveal(ScrollController controller, double from, double to) {
    if (!controller.hasClients) return;
    final position = controller.position;
    final offset = from < position.pixels
        ? from
        : to > position.pixels + position.viewportDimension
        ? to - position.viewportDimension
        : position.pixels;
    controller.jumpTo(offset.clamp(0, position.maxScrollExtent));
  }

  void _showCursor() {
    if (!mounted) return;
    final top = (_cursorMinutes - _start) / _slot * _slotHeight;
    _reveal(_vertical, top, top + _headroom + _slotHeight);
    final left = _gutter + _days.indexOf(_cursor) * _columnWidth;
    _reveal(_horizontal, left, left + _columnWidth);
  }

  void _scrollToNow() {
    final minutes = _now.hour * 60 + _now.minute;
    if (!mounted ||
        !_vertical.hasClients ||
        !_days.contains(calendarDay(_now))) {
      return;
    }
    final position = _vertical.position;
    final line = _headroom + (minutes - _start) / _slot * _slotHeight;
    _vertical.jumpTo(
      (line - position.viewportDimension / 3).clamp(
        0,
        position.maxScrollExtent,
      ),
    );
  }

  /// What a screen reader says for an event, and the time written on it.
  ({String time, String label}) _describe(RefractionEventCalendarEvent event) {
    final entry = _entry(event);
    final (start, end) = (event.start.toLocal(), event.end.toLocal());
    final first = calendarDay(start);
    final oneDay = entry.firstDay == entry.lastDay;
    final last = addDays(first, entry.lastDay - entry.firstDay);
    String clock(DateTime moment) =>
        _labels.time(moment.hour * 60 + moment.minute);
    final time = event.allDay
        ? oneDay
              ? _labels.allDay
              : '${_labels.allDay}, ${_labels.shortDate(first)} – '
                    '${_labels.shortDate(last)}'
        : oneDay
        ? '${clock(start)} – ${clock(end)}'
        : '${_labels.shortDate(first)}, ${clock(start)} – '
              '${_labels.shortDate(calendarDay(end))}, '
              '${clock(end)}';
    return (
      time: time,
      label: [
        event.title,
        time,
        if (oneDay) _labels.longDate(first),
        ?event.category,
      ].join(', '),
    );
  }

  static _Entry _entry(RefractionEventCalendarEvent event) => CalendarEntry(
    value: event,
    id: event.id,
    start: wallMinutes(event.start.toLocal()),
    end: wallMinutes(event.end.toLocal()),
    markedAllDay: event.allDay,
  );

  /// Shows [day] alone, where all its events have their place.
  void _openDay(DateTime day) {
    setState(() => _cursorDay = day);
    _setDate(day);
    _setView(RefractionEventCalendarView.day);
  }

  static bool _roomForMore(_Piece piece) => piece.to - piece.from >= 45;

  /// The height of [piece] above the first event of a cascade that lies over it.
  static double? _shows(
    _Piece piece,
    List<_Piece> pieces,
    bool cascade,
    double Function(int minutes) y,
  ) {
    if (!cascade) return null;
    int? over;
    for (final other in pieces) {
      if (other.from > piece.from &&
          other.from < piece.to &&
          (over == null || other.from < over)) {
        over = other.from;
      }
    }
    return over == null ? null : y(over) - y(piece.from);
  }

  Widget _event(
    _Piece piece,
    DateTime day, {
    required _EventLayout layout,
    String? lead,
    bool roomBelow = false,
    double? shows,
  }) {
    final event = piece.entry.value;
    final text = _describe(event);
    final place = _places++;
    return Focus(
      key: ValueKey(event.id),
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: (_, key) => _onEventKey(key, place, day),
      child: _EventBlock(
        look: _look,
        place: place,
        event: event,
        label: text.label,
        lead: lead,
        meta: [
          if (layout == _EventLayout.timed) text.time,
          ?event.category,
        ].join(' · '),
        layout: layout,
        tint: widget.eventAppearance == RefractionEventCalendarAppearance.tint,
        roomBelow: roomBelow,
        shows: shows,
        continuesBefore: piece.continuesBefore,
        continuesAfter: piece.continuesAfter,
        onPressed:
            widget.onSelectEvent == null && widget.onSelectEventAt == null
            ? null
            : (area) {
                widget.onSelectEvent?.call(event);
                widget.onSelectEventAt?.call(event, area);
              },
      ),
    );
  }

  Widget _header(BuildContext context, List<DateTime> days) {
    final theme = context.refractionTheme;
    final view = _shownView;
    final title = switch (view) {
      RefractionEventCalendarView.day => _labels.longDate(_anchor),
      RefractionEventCalendarView.week => _labels.weekTitle(
        days.first,
        days.last,
      ),
      RefractionEventCalendarView.month => _labels.monthTitle(_anchor),
    };
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacingMd,
        vertical: theme.spacingSm,
      ),
      child: _HeaderFlow(
        gap: theme.spacingSm,
        leastTitle: MediaQuery.textScalerOf(context).scale(_leastTitleWidth),
        textDirection: Directionality.of(context),
        children: [
          // Wraps, for large text on a narrow screen.
          Wrap(
            spacing: theme.spacingXs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // The button would otherwise take the whole line.
              IntrinsicWidth(
                child: RefractionButton(
                  variant: RefractionButtonVariant.outline,
                  onPressed: _goToToday,
                  child: Text(_labels.today),
                ),
              ),
              RefractionIconButton(
                icon: const RefractionIcon(
                  RefractionIcons.chevronLeft,
                  mirrorsInRtl: true,
                ),
                label: _labels.previous(view),
                showTooltip: false,
                onPressed: () => _setDate(_step(_anchor, -1)),
              ),
              RefractionIconButton(
                icon: const RefractionIcon(
                  RefractionIcons.chevronRight,
                  mirrorsInRtl: true,
                ),
                label: _labels.next(view),
                showTooltip: false,
                onPressed: () => _setDate(_step(_anchor, 1)),
              ),
            ],
          ),
          Semantics(
            header: true,
            liveRegion: true,
            child: Text(title, style: _look.title),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: RefractionSegmentedControl<RefractionEventCalendarView>(
              semanticLabel: _labels.viewSwitch,
              value: view,
              onChanged: _setView,
              items: [
                for (final option in RefractionEventCalendarView.values)
                  RefractionSegmentedControlItem(
                    value: option,
                    label: _labels.viewName(option),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dayNumber(
    BuildContext context,
    DateTime day, {
    String? text,
    bool outside = false,
    bool muted = false,
  }) {
    final colors = _look.data.colors;
    final style = _look.style;
    final today = day == calendarDay(_now);
    final size = MediaQuery.textScalerOf(context).scale(_dayNumberSize);
    return Container(
      height: size,
      constraints: BoxConstraints(minWidth: size),
      padding: EdgeInsets.symmetric(horizontal: text == null ? 4 : 8),
      decoration: ShapeDecoration(
        color: today ? style?.todayBackground ?? colors.primary : null,
        shape: const StadiumBorder(),
      ),
      child: Center(
        widthFactor: 1,
        child: Text(
          text ?? '${day.day}',
          maxLines: 1,
          style: today
              ? _look.day.copyWith(
                  fontWeight: FontWeight.w600,
                  color: style?.todayForeground ?? colors.primaryForeground,
                )
              : _look.day.copyWith(
                  fontWeight: text == null ? null : FontWeight.w500,
                  color: outside
                      ? style?.outsideForeground ?? colors.mutedForeground
                      : muted
                      ? colors.mutedForeground
                      : null,
                ),
        ),
      ),
    );
  }

  String _dayLabel(DateTime day) => day == calendarDay(_now)
      ? '${_labels.longDate(day)}, ${_labels.today}'
      : _labels.longDate(day);

  bool get _showsCursor =>
      _gridFocus.hasPrimaryFocus &&
      FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

  /// Whether blocks stand for the events of [days], which has none yet.
  bool _waits(List<_Entry> entries, List<DateTime> days) {
    final (first, last) = (dayNumber(days.first), dayNumber(days.last));
    return widget.loading &&
        !entries.any((e) => e.firstDay <= last && e.lastDay >= first);
  }

  Widget get _placeholder => IgnorePointer(
    child: RefractionSkeleton(
      shape: SkeletonShape.rounded,
      style: RefractionSkeletonStyle(
        color: _look.style?.loadingColor,
        borderRadius: _look.eventRadius,
      ),
    ),
  );

  /// Empty time: a press goes there, and asks for a new event where that can be
  /// done. [at] says what lies where; without minutes it is a whole day.
  Widget _emptyTime({
    required (DateTime, int?) Function(Offset position) at,
    required Widget child,
  }) => _DragArea(
    drags: widget.onCreate != null,
    onTap: (position) {
      final (day, minutes) = at(position);
      _place(day, minutes);
      if (minutes == null) {
        _createDays(day, day);
      } else {
        _createSlots(day, minutes, minutes);
      }
    },
    onStart: (position) {
      final (day, minutes) = at(position);
      _place(day, minutes);
      setState(
        () => _drag = _Drag(
          days: minutes == null,
          anchorDay: day,
          anchor: minutes ?? 0,
        ),
      );
    },
    onUpdate: (position) {
      final drag = _drag;
      if (drag == null) return;
      final (day, minutes) = at(position);
      setState(() {
        if (minutes == null) {
          drag.day = day;
        } else {
          drag.minutes = minutes;
        }
      });
    },
    onEnd: _finishDrag,
    onCancel: () => setState(() => _drag = null),
    child: child,
  );

  /// Whether [day] is one of the whole days a drag goes over.
  bool _dragged(DateTime day) => switch (_drag) {
    _Drag(days: true, :final anchorDay, day: final to) =>
      !day.isBefore(anchorDay.isBefore(to) ? anchorDay : to) &&
          !day.isAfter(anchorDay.isBefore(to) ? to : anchorDay),
    _ => false,
  };

  Widget _monthGrid(BuildContext context, List<_Entry> entries, double width) {
    final colors = _look.data.colors;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final weeks = monthWeeks(_anchor, widget.weekStartsOn);
    final waits = _waits(entries, _days);
    final row = _barHeight(context);
    final number = MediaQuery.textScalerOf(context).scale(_dayNumberSize);
    final column = width / 7;
    final line = _look.line;
    const inset = 4.0;

    List<_Piece> piecesOf(DateTime day) => dayPieces(entries, dayNumber(day));
    int blocksOf(int index) => math.min(
      widget.maxEventsPerCell,
      placeholderBlocks(index, dayStart: _start, dayEnd: _end).length,
    );
    int rowsOf(int index, DateTime day) => waits
        ? blocksOf(index)
        : math.min(widget.maxEventsPerCell, piecesOf(day).length);
    double heightOf(int rows) =>
        line.width + 2 * inset + number + rows * (_gap + row);

    final least = _look.style?.dayHeight;
    final heights = [
      for (final (i, week) in weeks.indexed)
        least == null
            ? heightOf(widget.maxEventsPerCell)
            : [
                least,
                for (final (j, day) in week.indexed)
                  heightOf(rowsOf(i * 7 + j, day)),
              ].reduce(math.max),
    ];

    DateTime at(Offset position) {
      final x = (position.dx / column).floor().clamp(0, 6);
      var y = 0;
      var bottom = heights.first;
      while (position.dy >= bottom && y < weeks.length - 1) {
        bottom += heights[++y];
      }
      return weeks[y][rtl ? 6 - x : x];
    }

    Widget cell(int index, DateTime day) {
      final pieces = piecesOf(day);
      final shown = visibleInCell(pieces.length, widget.maxEventsPerCell);
      final outside = day.month != _anchor.month;
      final cursor = _showsCursor && _cursor == day;
      // The calendar's own edge is where the first line would be.
      final start = index % 7 == 0 ? 0.0 : line.width;
      // A narrow day has no room for the month: the title names it.
      final narrow =
          column - start - 2 * inset <
          MediaQuery.textScalerOf(context).scale(_monthNameRoom);
      return SizedBox(
        width: column,
        height: heights[index ~/ 7],
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: _dragged(day)
                ? _look.chosen
                : outside
                ? _look.style?.outsideBackground ??
                      colors.muted.withValues(alpha: 0.4)
                : null,
            border: BorderDirectional(
              top: line,
              start: start == 0 ? BorderSide.none : line,
            ),
          ),
          child: Stack(
            children: [
              PositionedDirectional(
                start: start,
                end: 0,
                top: line.width,
                bottom: 0,
                child: Semantics(
                  container: true,
                  button: widget.onCreate != null,
                  selected: cursor,
                  // How many there are is not known before they are here.
                  label: waits
                      ? _dayLabel(day)
                      : '${_dayLabel(day)}, '
                            '${_labels.eventCount(pieces.length)}',
                  onTap: widget.onCreate == null
                      ? null
                      : () => _createDays(day, day),
                  child: _EmptyTime(
                    hover: widget.onCreate == null ? null : _look.hover,
                    ring: _look.cursor(cursor),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  start + inset,
                  line.width + inset,
                  inset,
                  inset,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: _gap,
                  children: [
                    // The cell's own name says the date.
                    IgnorePointer(
                      child: ExcludeSemantics(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: _dayNumber(
                            context,
                            day,
                            text: day.day != 1
                                ? null
                                : narrow
                                ? '${day.day}'
                                : _labels.shortDate(day),
                            outside: outside,
                          ),
                        ),
                      ),
                    ),
                    if (waits)
                      for (var i = 0; i < blocksOf(index); i++)
                        SizedBox(height: row, child: _placeholder),
                    for (final piece in pieces.take(shown))
                      SizedBox(
                        height: row,
                        child: _event(
                          piece,
                          day,
                          layout: _EventLayout.chip,
                          lead: piece.entry.allDay || piece.continuesBefore
                              ? null
                              : _labels.time(piece.entry.start % minutesPerDay),
                        ),
                      ),
                    if (shown < pieces.length)
                      SizedBox(
                        height: row,
                        child: _More(
                          look: _look,
                          text: _labels.more(pieces.length - shown),
                          label: _labels.showMore(
                            pieces.length - shown,
                            _labels.longDate(day),
                          ),
                          onPressed: () => _openDay(day),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    final grid = _emptyTime(
      at: (position) => (at(position), null),
      child: Column(
        children: [
          for (final (i, week) in weeks.indexed)
            Semantics(
              role: SemanticsRole.row,
              explicitChildNodes: true,
              child: Row(
                children: [
                  for (final (j, day) in week.indexed)
                    Semantics(
                      role: SemanticsRole.cell,
                      explicitChildNodes: true,
                      child: cell(i * 7 + j, day),
                    ),
                ],
              ),
            ),
        ],
      ),
    );

    return Semantics(
      role: SemanticsRole.table,
      explicitChildNodes: true,
      child: Column(
        children: [
          Semantics(
            role: SemanticsRole.row,
            explicitChildNodes: true,
            child: Row(
              children: [
                for (final day in weeks.first)
                  Semantics(
                    role: SemanticsRole.columnHeader,
                    child: SizedBox(
                      width: column,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          _labels.weekdays[day.weekday - 1],
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.clip,
                          style: _look.caption.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          grid,
        ],
      ),
    );
  }

  /// The height of a bar over whole days, and of an event in a month.
  double _barHeight(BuildContext context) => math.max(
    MediaQuery.textScalerOf(context).scale(_leastBarHeight),
    _lineOf(context, _look.event) + 2 * _EventBlock.inset,
  );

  void _finishDrag() {
    final drag = _drag;
    if (drag == null) return;
    setState(() => _drag = null);
    if (drag.days) {
      _createDays(drag.anchorDay, drag.day);
    } else {
      _createSlots(drag.anchorDay, drag.anchor, drag.minutes);
    }
  }

  Widget _timeGrid(BuildContext context, List<_Entry> entries, double width) {
    final colors = _look.data.colors;
    final caption = _look.caption;
    final scaler = MediaQuery.textScalerOf(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final days = _days;
    final gutter = _gutter = math.max(
      _look.style?.gutterWidth ?? 72.0,
      scaler.scale(caption.fontSize!) * 5 + 8,
    );
    final column = _columnWidth = math.max(
      days.length == 1 ? width - gutter : _look.style?.dayWidth ?? 72.0,
      (width - gutter) / days.length,
    );
    final hourHeight = math.max(
      _look.style?.hourHeight ?? 64.0,
      scaler.scale(caption.fontSize!) * 3,
    );
    _headroom = _lineOf(context, caption) / 2 + 2;
    final slotHeight = _slotHeight = hourHeight * _slot / 60;
    final slots = [for (var m = _start; m < _end; m += _slot) m];
    final total = (_end - _start) / 60 * hourHeight;
    final border = _look.line;
    final drag = _drag;

    final period = (days.first, days.length, _start);
    if (_scrolledFor != period) {
      _scrolledFor = period;
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToNow());
    }

    final waits = _waits(entries, days);
    final bars = allDayPieces(entries, dayNumber(days.first), days.length);
    final barHeight = _barHeight(context);
    final rows = bars.fold(1, (most, bar) => math.max(most, bar.row + 1));

    int dayIndexAt(double dx) =>
        (rtl ? days.length - 1 - (dx / column).floor() : (dx / column).floor())
            .clamp(0, days.length - 1);

    final allDayDays = SizedBox(
      width: column * days.length,
      height: rows * (barHeight + 2 * _gap) + _gap,
      child: Stack(
        children: [
          for (final (i, day) in days.indexed)
            PositionedDirectional(
              start: i * column,
              width: column,
              top: 0,
              bottom: 0,
              child: Semantics(
                container: true,
                button: widget.onCreate != null,
                label: '${_labels.allDay}, ${_dayLabel(day)}',
                onTap: widget.onCreate == null
                    ? null
                    : () => _createDays(day, day),
                child: Container(
                  decoration: BoxDecoration(
                    color: _dragged(day) ? _look.chosen : null,
                    border: BorderDirectional(start: border),
                  ),
                  child: _EmptyTime(
                    hover: widget.onCreate == null ? null : _look.hover,
                  ),
                ),
              ),
            ),
          for (final bar in bars)
            PositionedDirectional(
              start: bar.firstIndex * column + border.width + _gap,
              width:
                  (bar.lastIndex - bar.firstIndex + 1) * column -
                  border.width -
                  2 * _gap,
              top: bar.row * (barHeight + 2 * _gap) + _gap,
              height: barHeight,
              child: _event(
                bar,
                days[bar.firstIndex],
                layout: _EventLayout.bar,
              ),
            ),
        ],
      ),
    );
    final allDayArea = _emptyTime(
      at: (position) => (days[dayIndexAt(position.dx)], null),
      child: allDayDays,
    );

    int minutesAt(Offset position) =>
        _snap(_start + (position.dy / slotHeight * _slot).floor());

    final cascade =
        widget.eventOverlap == RefractionEventCalendarOverlap.cascade &&
        days.length > 1;

    Widget dayColumn(int index, DateTime day) {
      final pieces = timedPieces(
        entries,
        dayNumber(day),
        dayStart: _start,
        dayEnd: _end,
        cascade: cascade,
        lead: widget.leadEventId,
      );
      final cursor = _showsCursor && _cursor == day;
      final now = _now.hour * 60 + _now.minute;
      final cells = _emptyTime(
        at: (position) => (day, minutesAt(position)),
        child: Column(
          children: [
            for (final minutes in slots)
              Semantics(
                container: true,
                button: widget.onCreate != null,
                selected: cursor && _cursorMinutes == minutes,
                label: '${_dayLabel(day)}, ${_labels.time(minutes)}',
                onTap: widget.onCreate == null
                    ? null
                    : () => _createSlots(day, minutes, minutes),
                child: CustomPaint(
                  painter: minutes % 60 == 0
                      ? null
                      : _DashedLinePainter(
                          _look.style?.halfHourLineColor ??
                              colors.border.withValues(alpha: 0.5),
                        ),
                  child: Container(
                    width: column,
                    // A last slot may reach past the hours shown.
                    height: math.min(
                      slotHeight,
                      total - (minutes - _start) / 60 * hourHeight,
                    ),
                    padding: minutes % 60 == 0
                        ? null
                        : EdgeInsets.only(top: border.width),
                    decoration: BoxDecoration(
                      border: BorderDirectional(
                        start: border,
                        top: minutes % 60 == 0 ? border : BorderSide.none,
                      ),
                    ),
                    child: _EmptyTime(
                      hover: widget.onCreate == null ? null : _look.hover,
                      ring: _look.cursor(cursor && _cursorMinutes == minutes),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );

      // Just below the line of a time.
      double y(int minutes) =>
          (minutes - _start) / 60 * hourHeight + border.width;
      final lane = column - border.width;
      final preview = _look.style?.previewColor ?? colors.primary;
      final nowColor = _look.style?.nowColor ?? colors.destructiveText;
      return SizedBox(
        width: column,
        height: total,
        child: Stack(
          // The dot of the line across the current time stands out.
          clipBehavior: Clip.none,
          children: [
            cells,
            if (waits)
              for (final (from, to) in placeholderBlocks(
                index,
                dayStart: _start,
                dayEnd: _end,
              ))
                PositionedDirectional(
                  start: border.width + _gap,
                  end: _gap,
                  top: y(from),
                  height: math.max(0, y(to) - y(from) - _gap),
                  child: _placeholder,
                ),
            for (final piece in pieces)
              PositionedDirectional(
                start:
                    border.width +
                    (cascade
                        ? piece.level * _cascadeStep
                        : piece.row * lane / piece.columns) +
                    _gap,
                width: math.max(
                  0,
                  (cascade
                          ? lane - piece.level * _cascadeStep
                          : piece.span * lane / piece.columns) -
                      2 * _gap,
                ),
                top: y(piece.from),
                height: math.max(0, y(piece.to) - y(piece.from) - _gap),
                child: _event(
                  piece,
                  day,
                  layout: _EventLayout.timed,
                  roomBelow: piece.folded > 0 && _roomForMore(piece),
                  shows: _shows(piece, pieces, cascade, y),
                ),
              ),
            // After all of them, so that no event of a cascade covers one.
            for (final piece in pieces)
              if (piece.folded > 0)
                PositionedDirectional(
                  end: 2 * _gap,
                  // A short block has no room for it: it goes right below.
                  top: _roomForMore(piece)
                      ? y(piece.to) - _More.height - 2 * _gap
                      : y(piece.to),
                  height: _More.height,
                  child: _More(
                    look: _look,
                    pill: true,
                    text: _labels.more(piece.folded),
                    label: _labels.showMore(
                      piece.folded,
                      _labels.longDate(day),
                    ),
                    onPressed: () => _openDay(day),
                  ),
                ),
            if (drag != null && !drag.days && drag.anchorDay == day)
              PositionedDirectional(
                start: border.width + _gap,
                end: _gap,
                top: y(math.min(drag.anchor, drag.minutes)),
                height:
                    y(
                      math.min(
                        math.max(drag.anchor, drag.minutes) + _slot,
                        _end,
                      ),
                    ) -
                    y(math.min(drag.anchor, drag.minutes)),
                child: IgnorePointer(
                  child: CustomPaint(
                    key: const ValueKey('preview'),
                    foregroundPainter: DashedBorderPainter(
                      color: preview,
                      width: 2,
                      borderRadius: _look.eventRadius,
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color:
                            _look.style?.previewBackground ??
                            preview.withValues(alpha: 0.1),
                        borderRadius: _look.eventRadius,
                      ),
                    ),
                  ),
                ),
              ),
            if (day == calendarDay(_now) && now >= _start && now < _end) ...[
              Positioned(
                left: 0,
                right: 0,
                top: y(now) - 1,
                height: 2,
                child: IgnorePointer(
                  child: ColoredBox(
                    key: const ValueKey('now'),
                    color: nowColor,
                  ),
                ),
              ),
              PositionedDirectional(
                start: -4,
                top: y(now) - 5,
                width: 10,
                height: 10,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: nowColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }

    Widget weekday(DateTime day) => Text(
      _labels.weekdays[day.weekday - 1],
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: day == calendarDay(_now)
          ? caption.copyWith(
              fontWeight: FontWeight.w600,
              color: _look.day.color,
            )
          : caption,
    );

    final head = DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: _look.border)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(width: gutter),
              for (final day in days)
                SizedBox(
                  width: column,
                  child: Semantics(
                    container: true,
                    label: _dayLabel(day),
                    child: ExcludeSemantics(
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        // A day on its own is named at the start of its
                        // events, not in the middle of nothing.
                        child: Flex(
                          direction: days.length == 1
                              ? Axis.horizontal
                              : Axis.vertical,
                          spacing: days.length == 1 ? 6 : 2,
                          children: [
                            if (days.length == 1)
                              Flexible(child: weekday(day))
                            else
                              weekday(day),
                            _dayNumber(context, day, muted: true),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          Row(
            children: [
              SizedBox(
                width: gutter,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: Text(
                    _labels.allDay,
                    textAlign: TextAlign.end,
                    style: caption,
                  ),
                ),
              ),
              allDayArea,
            ],
          ),
        ],
      ),
    );

    final hours = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Each slot's name says its time.
        ExcludeSemantics(
          child: SizedBox(
            width: gutter,
            height: total,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                for (final minutes in slots)
                  if (minutes % 60 == 0)
                    PositionedDirectional(
                      end: 8,
                      top: (minutes - _start) / 60 * hourHeight,
                      // Level with its line.
                      child: FractionalTranslation(
                        translation: const Offset(0, -0.5),
                        child: Text(
                          _labels.time(minutes),
                          maxLines: 1,
                          style: caption,
                        ),
                      ),
                    ),
              ],
            ),
          ),
        ),
        for (final (i, day) in days.indexed) dayColumn(i, day),
      ],
    );
    final body = Column(
      children: [
        Row(
          children: [
            SizedBox(width: gutter, height: _headroom),
            for (final _ in days)
              Container(
                width: column,
                height: _headroom,
                decoration: BoxDecoration(
                  border: BorderDirectional(start: border),
                ),
              ),
          ],
        ),
        hours,
      ],
    );

    return SingleChildScrollView(
      controller: _horizontal,
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: gutter + column * days.length,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: widget.height ?? _look.style?.gridMaxHeight ?? 560,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              head,
              Flexible(
                child: SingleChildScrollView(
                  controller: _vertical,
                  child: body,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final look = _look = _Look(
      context.refractionTheme,
      RefractionComponentStyle.resolve(context, widget.style),
    );
    _labels = widget.labels._in(context);
    final entries = [for (final event in widget.events) _entry(event)]
      ..sort(compareEntries);
    final days = _days;
    final first = widget.dayStartHour.clamp(0, 23);
    final (from, to) = (
      first * 60,
      widget.dayEndHour.clamp(first + 1, 24) * 60,
    );
    _hours = _shownView == RefractionEventCalendarView.month
        ? (from, to)
        : widenHours(
            entries,
            dayNumber(days.first),
            days.length,
            dayStart: from,
            dayEnd: to,
          );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: _labels.calendar,
      // The hours take the focus, and the name of the calendar is told with it.
      focusable: true,
      focused: _gridFocus.hasPrimaryFocus,
      child: Container(
        clipBehavior: Clip.antiAlias,
        // The line takes room, as a border does on a page.
        padding: EdgeInsets.all(look.borderWidth),
        decoration: BoxDecoration(
          color: look.background,
          borderRadius: look.radius,
          boxShadow: look.style?.shadow,
        ),
        // A line of no width is still drawn, one device pixel thin.
        foregroundDecoration: look.borderWidth > 0
            ? BoxDecoration(
                border: Border.all(color: look.border, width: look.borderWidth),
                borderRadius: look.radius,
              )
            : null,
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(context, days),
              ColoredBox(color: look.border, child: const SizedBox(height: 1)),
              Focus(
                focusNode: _gridFocus,
                includeSemantics: false,
                onKeyEvent: _onKey,
                child: Semantics(
                  container: widget.loading,
                  explicitChildNodes: widget.loading,
                  liveRegion: widget.loading ? needsLiveRegion(context) : null,
                  label: widget.loading ? _labels.loading : null,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      _places = 0;
                      return _shownView == RefractionEventCalendarView.month
                          ? _monthGrid(context, entries, constraints.maxWidth)
                          : _timeGrid(context, entries, constraints.maxWidth);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Turns presses on empty time into positions: a tap, a mouse drag, or a long
/// press and drag, which leaves a finger's swipe to scroll.
class _DragArea extends StatelessWidget {
  /// Whether more than a tap does something.
  final bool drags;
  final ValueChanged<Offset> onTap;
  final ValueChanged<Offset> onStart;
  final ValueChanged<Offset> onUpdate;
  final VoidCallback onEnd;
  final VoidCallback onCancel;
  final Widget child;

  const _DragArea({
    required this.drags,
    required this.onTap,
    required this.onStart,
    required this.onUpdate,
    required this.onEnd,
    required this.onCancel,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => Listener(
    // A drag that is taken away still reports an end; this comes first.
    onPointerCancel: (_) => onCancel(),
    child: GestureDetector(
      excludeFromSemantics: true,
      supportedDevices: const {PointerDeviceKind.mouse},
      dragStartBehavior: DragStartBehavior.down,
      onPanStart: drags ? (details) => onStart(details.localPosition) : null,
      onPanUpdate: drags ? (details) => onUpdate(details.localPosition) : null,
      onPanEnd: drags ? (_) => onEnd() : null,
      child: GestureDetector(
        excludeFromSemantics: true,
        behavior: HitTestBehavior.opaque,
        onTapUp: (details) => onTap(details.localPosition),
        onLongPressStart: drags
            ? (details) => onStart(details.localPosition)
            : null,
        onLongPressMoveUpdate: drags
            ? (details) => onUpdate(details.localPosition)
            : null,
        onLongPressEnd: drags ? (_) => onEnd() : null,
        child: child,
      ),
    ),
  );
}

/// An empty day or time: lights up under the mouse where it can be pressed, and
/// shows where the keyboard is.
class _EmptyTime extends StatefulWidget {
  /// The fill under the mouse. Without it there is nothing to press.
  final Color? hover;
  final BoxDecoration? ring;

  const _EmptyTime({required this.hover, this.ring});

  @override
  State<_EmptyTime> createState() => _EmptyTimeState();
}

class _EmptyTimeState extends State<_EmptyTime> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final hover = widget.hover;
    final box = Container(
      color: _hovered ? hover : null,
      foregroundDecoration: widget.ring,
      child: const SizedBox.expand(),
    );
    return hover == null
        ? box
        : MouseRegion(
            cursor: SystemMouseCursors.click,
            onEnter: (_) => setState(() => _hovered = true),
            onExit: (_) => setState(() => _hovered = false),
            child: box,
          );
  }
}

/// The dashed line on top of a slot that starts between two hours.
class _DashedLinePainter extends CustomPainter {
  final Color color;

  const _DashedLinePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var x = 0.0; x < size.width; x += 6) {
      canvas.drawRect(
        Rect.fromLTWH(x, 0, math.min(3, size.width - x), 1),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter old) => old.color != color;
}

enum _EventLayout {
  /// Among the hours, as high as it is long.
  timed,

  /// A bar over the whole days of a week.
  bar,

  /// A line in a day of a month.
  chip,
}

class _EventBlock extends StatelessWidget {
  /// The room above and below the text, and around the bar.
  static const double inset = 3;

  /// The room between the words of one line.
  static const double _gap = 6;

  final _Look look;

  /// Where it stands in the order of time, from 0.
  final int place;
  final RefractionEventCalendarEvent event;
  final String label;
  final String? lead;
  final String meta;

  final _EventLayout layout;
  final bool tint;

  /// Whether it leaves room below its words for a "+N more" on it.
  final bool roomBelow;

  /// How much of its height shows, when another event lies over the rest.
  final double? shows;
  final bool continuesBefore;
  final bool continuesAfter;

  /// Told of a press, and where the block is in the window. Without it the
  /// block is only read.
  final ValueChanged<Rect>? onPressed;

  const _EventBlock({
    required this.look,
    required this.place,
    required this.event,
    required this.label,
    required this.lead,
    required this.meta,
    required this.layout,
    required this.tint,
    required this.roomBelow,
    required this.shows,
    required this.continuesBefore,
    required this.continuesAfter,
    required this.onPressed,
  });

  static Rect _area(BuildContext context) {
    final box = context.findRenderObject()! as RenderBox;
    return MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
  }

  /// Square where the event goes on.
  BorderRadius _corners(TextDirection direction) {
    final radius = look.eventRadius;
    final rtl = direction == TextDirection.rtl;
    final timed = layout == _EventLayout.timed;
    final top = timed && continuesBefore;
    final bottom = timed && continuesAfter;
    final left = !timed && (rtl ? continuesAfter : continuesBefore);
    final right = !timed && (rtl ? continuesBefore : continuesAfter);
    return BorderRadius.only(
      topLeft: top || left ? Radius.zero : radius.topLeft,
      topRight: top || right ? Radius.zero : radius.topRight,
      bottomLeft: bottom || left ? Radius.zero : radius.bottomLeft,
      bottomRight: bottom || right ? Radius.zero : radius.bottomRight,
    );
  }

  Widget _text(
    String words,
    TextStyle style, {
    int lines = 1,
    TextOverflow overflow = TextOverflow.ellipsis,
  }) => Text(
    words,
    maxLines: lines,
    softWrap: lines > 1,
    overflow: overflow,
    style: style,
  );

  /// The title in one line, and [meta] in what room it leaves.
  Widget _line(TextStyle style, {required bool showsMeta}) => LayoutBuilder(
    builder: (context, constraints) => Row(
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: constraints.maxWidth),
          child: _text(event.title, _titleOf(style)),
        ),
        if (showsMeta && meta.isNotEmpty)
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: _gap),
              child: _text(meta, style),
            ),
          ),
      ],
    ),
  );

  static TextStyle _titleOf(TextStyle style) =>
      style.copyWith(fontWeight: FontWeight.w500);

  /// Keeps the words of a covered block above what lies over it.
  Widget _covered(Widget words) {
    final shows = this.shows;
    if (shows == null) return words;
    return LayoutBuilder(
      builder: (context, constraints) => Align(
        alignment: AlignmentDirectional.topStart,
        child: SizedBox(
          width: constraints.maxWidth,
          // The room above the text and the hairline are not for words.
          height: math.max(
            0,
            math.min(constraints.maxHeight, shows - inset - 1),
          ),
          child: words,
        ),
      ),
    );
  }

  /// Title over time; a short event has room for one line only.
  Widget _timed(BuildContext context, TextStyle style) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = 2.0;
      final scale = MediaQuery.textScalerOf(context).scale;
      final width = constraints.maxWidth;
      final line = _lineOf(context, style);
      // Whole lines only: a covered block with no room for one has none.
      if (shows != null && constraints.maxHeight < line) {
        return const SizedBox.shrink();
      }
      final lines = (constraints.maxHeight + gap) / (line + gap);
      if (lines < 2) {
        return OverflowBox(
          alignment: AlignmentDirectional.centerStart,
          minHeight: 0,
          maxHeight: double.infinity,
          child: _line(style, showsMeta: width > scale(88)),
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: gap,
        children: [
          _text(event.title, _titleOf(style), lines: lines >= 3 ? 2 : 1),
          // A day too narrow for a time has the title alone.
          if (meta.isNotEmpty && width >= scale(56))
            _text(meta, style, lines: lines >= 4 ? 2 : 1),
        ],
      );
    },
  );

  Widget _bar(BuildContext context, TextStyle style) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = MediaQuery.textScalerOf(context).scale;
      final width = constraints.maxWidth;
      // An arrow and the gap beside it; a narrow bar has no room.
      final mark = scale(18) + _gap;
      var marks =
          (continuesBefore ? mark : 0.0) + (continuesAfter ? mark : 0.0);
      final showMarks = width >= marks * 1.5;
      if (!showMarks) marks = 0;
      return Row(
        spacing: _gap,
        children: [
          if (showMarks && continuesBefore) Text('‹', style: style),
          // The time is whole where it can be: cut, "9:00 AM" reads as either
          // half of the day. A narrow day leaves it out for the title's sake.
          if (lead != null && width >= scale(96))
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: (width - marks) * 0.75),
              child: _text(lead!, style, overflow: TextOverflow.clip),
            ),
          Expanded(
            child: _line(
              style,
              // Only a wide day of a month has room for a category.
              showsMeta: layout == _EventLayout.bar || width >= scale(208),
            ),
          ),
          if (showMarks && continuesAfter) Text('›', style: style),
        ],
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final colors = look.eventColors(event.color, tint: tint);
    final style = look.event.copyWith(color: colors.foreground);
    final corners = _corners(Directionality.of(context));
    final onPressed = this.onPressed;
    Widget block(BuildContext context, bool hovered, bool focused) => Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: hovered ? colors.hover : colors.background,
            borderRadius: corners,
            // A hairline that keeps two events apart.
            boxShadow: [BoxShadow(color: look.background, spreadRadius: 1)],
          ),
          foregroundDecoration: focusRing(
            shown: focused,
            color: look.ring,
            width: look.data.focusRingWidth,
            borderRadius: corners,
            gap: 1,
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              PositionedDirectional(
                start: tint ? 0 : inset,
                top: tint ? 0 : inset,
                bottom: tint ? 0 : inset,
                width: tint ? inset + 1 : inset,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: colors.bar,
                    shape: tint
                        ? const RoundedRectangleBorder()
                        : const StadiumBorder(),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  10,
                  inset,
                  6,
                  roomBelow ? _More.room : inset,
                ),
                child: layout == _EventLayout.timed
                    ? _covered(_timed(context, style))
                    : _bar(context, style),
              ),
            ],
          ),
        ),
      ),
    );
    return onPressed == null
        // Takes the press, so that it does not ask for a new event below.
        ? GestureDetector(
            excludeFromSemantics: true,
            onTap: () {},
            // It can still be reached and read.
            child: Pressable(onPressed: null, busy: true, builder: block),
          )
        : Pressable(onPressed: () => onPressed(_area(context)), builder: block);
  }
}

class _More extends StatelessWidget {
  final _Look look;
  final String text;
  final String label;
  final VoidCallback onPressed;

  /// A small outlined button over an event, not a line of a month's cell.
  final bool pill;

  static const double height = 24;

  /// What an event keeps free below its words for it.
  static const double room = height + 2;

  const _More({
    required this.look,
    required this.text,
    required this.label,
    required this.onPressed,
    this.pill = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = look.data.colors;
    return Pressable(
      onPressed: onPressed,
      builder: (context, hovered, focused) => Semantics(
        label: label,
        child: ExcludeSemantics(
          child: Container(
            alignment: AlignmentDirectional.centerStart,
            // Level with the titles above it.
            padding: pill
                ? const EdgeInsets.symmetric(horizontal: 6)
                : const EdgeInsetsDirectional.only(start: 10, end: 6),
            decoration: BoxDecoration(
              color: hovered
                  ? colors.accent
                  : pill
                  ? look.background
                  : null,
              borderRadius: pill
                  ? BorderRadius.circular(height / 2)
                  : look.eventRadius,
              border: focused
                  ? Border.all(
                      color: look.ring,
                      width: look.data.focusRingWidth,
                      strokeAlign: BorderSide.strokeAlignOutside,
                    )
                  : pill
                  ? Border.all(color: look.border)
                  : null,
            ),
            child: Text(
              text,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: look.caption.copyWith(
                fontWeight: FontWeight.w500,
                color: hovered
                    ? colors.accentForeground
                    : pill
                    ? look.foreground
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The least width the title of the period stands in beside the buttons.
const _leastTitleWidth = 144.0;

/// The header: the buttons, the title and the view switch, which go onto
/// further lines as they do in a web page. The title takes what its line has
/// left, so that a long one wraps beside the buttons and the switch stands at
/// the end.
class _HeaderFlow extends MultiChildRenderObjectWidget {
  const _HeaderFlow({
    required this.gap,
    required this.leastTitle,
    required this.textDirection,
    required super.children,
  });

  final double gap;
  final double leastTitle;
  final TextDirection textDirection;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHeaderFlow(gap, leastTitle, textDirection);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderHeaderFlow renderObject,
  ) {
    renderObject
      ..gap = gap
      ..leastTitle = leastTitle
      ..textDirection = textDirection
      ..markNeedsLayout();
  }
}

class _HeaderData extends ContainerBoxParentData<RenderBox> {}

class _RenderHeaderFlow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _HeaderData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _HeaderData> {
  _RenderHeaderFlow(this.gap, this.leastTitle, this.textDirection);

  double gap;
  double leastTitle;
  TextDirection textDirection;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _HeaderData) child.parentData = _HeaderData();
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final buttons = firstChild!;
    final title = childAfter(buttons)!;
    final views = childAfter(title)!;
    final loose = BoxConstraints(maxWidth: width);
    buttons.layout(loose, parentUsesSize: true);
    views.layout(loose, parentUsesSize: true);

    final least = math.min(leastTitle, width);
    final besideButtons = buttons.size.width + gap + least <= width;
    final start = besideButtons ? buttons.size.width + gap : 0.0;
    final besideTitle = start + least + gap + views.size.width <= width;
    final room = width - start - (besideTitle ? gap + views.size.width : 0);
    title.layout(BoxConstraints.tightFor(width: room), parentUsesSize: true);

    final lines = <List<RenderBox>>[
      if (besideButtons)
        [buttons, title]
      else ...[
        [buttons],
        [title],
      ],
    ];
    if (besideTitle) {
      lines.last.add(views);
    } else {
      lines.add([views]);
    }

    var top = 0.0;
    for (final line in lines) {
      final height = line.fold(
        0.0,
        (most, child) => math.max(most, child.size.height),
      );
      var x = 0.0;
      for (final child in line) {
        (child.parentData! as _HeaderData).offset = Offset(
          textDirection == TextDirection.rtl ? width - x - child.size.width : x,
          top + (height - child.size.height) / 2,
        );
        x += child.size.width + gap;
      }
      top += height + gap;
    }
    size = constraints.constrain(Size(width, top - gap));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
