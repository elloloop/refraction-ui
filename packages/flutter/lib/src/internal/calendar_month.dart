import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../components/button.dart';
import '../components/calendar.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'clock.dart';
import 'focus_ring.dart';
import 'pressable.dart';
import 'roving_grid.dart';
import 'theme_measures.dart';
import 'line_icons.dart';

/// The days that a month's grid shows: six weeks from the last [weekStartsOn],
/// a weekday of [DateTime], on or before its first day.
List<DateTime> daysAround(
  DateTime month, {
  int weekStartsOn = DateTime.sunday,
}) {
  final before = (DateTime(month.year, month.month).weekday - weekStartsOn) % 7;
  return [
    // By number, not by hours: a day of a clock change is not 24 hours long.
    for (var i = 0; i < 42; i++)
      DateTime(month.year, month.month, 1 - before + i),
  ];
}

/// [date] without its time.
DateTime dayOf(DateTime date) => DateTime(date.year, date.month, date.day);

/// Whether [date] falls outside the days from [min] to [max].
bool isOutOfRange(DateTime date, DateTime? min, DateTime? max) {
  final day = dayOf(date);
  return (min != null && day.isBefore(dayOf(min))) ||
      (max != null && day.isAfter(dayOf(max)));
}

/// The line of the names of the weekdays, and the room above and below them.
const _weekdayLine = 16.0;
const _weekdayPadding = 6.0;

/// A month: its name between two arrows, the weekdays and the days.
///
/// The days are one stop for the Tab key. The arrow keys move between them and
/// on into the months before and after, Home and End within the week, or the
/// month with Control or Command, Page Up and Page Down by a month, or a year
/// with Shift. Tab comes back to the day of this month that had the focus or
/// was pressed last.
class CalendarMonth extends StatefulWidget {
  /// Any day in the month that is shown.
  final DateTime month;
  final ValueChanged<DateTime> onMonthChanged;

  /// What a day is: selected, today, outside the month and so on.
  final RefractionCalendarDayState Function(DateTime date) stateOf;

  /// What a press on a day does. Without it the days are only shown.
  final ValueChanged<DateTime>? onDayPressed;

  /// The single days that [stateOf] says are disabled, which the arrow keys
  /// skip.
  final List<DateTime> disabledDates;
  final bool showOutsideDays;

  final Widget Function(BuildContext, DateTime, RefractionCalendarDayState)?
  dayBuilder;
  final List<Widget> Function(BuildContext, DateTime)? markersBuilder;

  /// The first day of a week, [DateTime.monday] to [DateTime.sunday].
  final int weekStartsOn;

  /// From Sunday to Saturday, whichever day a week starts on. By default those
  /// of the app's language.
  final List<String>? weekdayLabels;

  /// By default the language's own way to write a month and its year.
  final List<String>? monthLabels;

  /// A resolved style.
  final RefractionCalendarStyle? style;

  /// What a screen reader calls the two arrows. By default the words of the
  /// app's language.
  final String? previousMonthLabel;
  final String? nextMonthLabel;

  const CalendarMonth({
    super.key,
    required this.month,
    required this.onMonthChanged,
    required this.stateOf,
    required this.onDayPressed,
    this.disabledDates = const [],
    this.showOutsideDays = true,
    this.dayBuilder,
    this.markersBuilder,
    this.weekStartsOn = DateTime.sunday,
    this.weekdayLabels,
    this.monthLabels,
    this.style,
    this.previousMonthLabel,
    this.nextMonthLabel,
  });

  /// The width of seven days and the room between them.
  static double widthOf(
    RefractionThemeData data,
    RefractionCalendarStyle? style,
  ) => 7 * daySizeOf(data, style) + 6 * dayGapOf(data, style);

  /// The height of the names and of the six weeks below them.
  static double heightOf(
    RefractionThemeData data,
    RefractionCalendarStyle? style,
  ) =>
      7 * daySizeOf(data, style) +
      5 * dayGapOf(data, style) +
      data.spacingXs +
      _weekdayLine +
      2 * _weekdayPadding;

  /// The width and height of a day.
  static double daySizeOf(
    RefractionThemeData data,
    RefractionCalendarStyle? style,
  ) => style?.daySize ?? data.rowHeight;

  /// The room between two days.
  static double dayGapOf(
    RefractionThemeData data,
    RefractionCalendarStyle? style,
  ) => style?.dayGap ?? data.spacingXs / 2;

  static const defaultWeekdayLabels = [
    'Su',
    'Mo',
    'Tu',
    'We',
    'Th',
    'Fr',
    'Sa',
  ];

  /// The full names a screen reader says over the columns, in English.
  static const _weekdayNames = [
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ];

  static const defaultMonthLabels = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  State<CalendarMonth> createState() => CalendarMonthState();
}

class CalendarMonthState extends State<CalendarMonth> {
  RovingGridFocus _focus = RovingGridFocus();
  late List<DateTime> _days = _daysShown();

  /// The day in another month that a key went to, until that month is shown.
  DateTime? _next;

  /// The day that had the focus or was pressed last.
  DateTime? _last;

  /// The cell whose focus ring shows, which is painted over its neighbours.
  int? _ringed;

  /// A day can tell of its ring in the middle of a build, when it is turned
  /// off with the focus on it.
  void _ring(int index, bool shown) {
    void change() {
      if (!mounted || (!shown && _ringed != index)) return;
      setState(() => _ringed = shown ? index : null);
    }

    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) => change());
    } else {
      change();
    }
  }

  List<DateTime> _daysShown() =>
      daysAround(widget.month, weekStartsOn: widget.weekStartsOn);

  @override
  void initState() {
    super.initState();
    _focus.resize(_days.length);
    _aim();
  }

  /// Moves the keyboard's focus to the day that the Tab key goes to.
  void focusDay() => _focus.focus(_focus.current);

  @override
  void didUpdateWidget(CalendarMonth oldWidget) {
    super.didUpdateWidget(oldWidget);
    var moved =
        widget.month.year != oldWidget.month.year ||
        widget.month.month != oldWidget.month.month;
    final hadFocus = _focus[_focus.current].hasFocus;
    if (!moved && widget.weekStartsOn != oldWidget.weekStartsOn) {
      // The same days in other places: the focus stays on its day.
      _next = _days[_focus.current];
      moved = true;
    }
    if (moved) {
      _days = _daysShown();
      // The days of another month are other cells, which take the focus anew.
      // The old ones keep theirs until they are gone.
      final before = _focus;
      WidgetsBinding.instance.addPostFrameCallback((_) => before.dispose());
      _focus = RovingGridFocus()..resize(_days.length);
      _ringed = null;
    }
    // The person is in the grid: the Tab key comes back to where they are.
    if (moved || !hadFocus) _aim();
    if (moved && hadFocus) {
      final next = _next == null ? -1 : _days.indexOf(_next!);
      _focus.focus(next < 0 ? _focus.current : next);
    }
    _next = null;
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  /// Lets the Tab key go to the day that had the focus last, to the selected
  /// day, to today, or to the first one of the month, and beside the month only
  /// where it has none to choose.
  void _aim() {
    final pressable = [
      for (var i = 0; i < _days.length; i++)
        if (_canPress(i)) i,
    ];
    final inMonth = [
      for (final i in pressable)
        if (!widget.stateOf(_days[i]).isOutsideMonth) i,
    ];
    final open = inMonth.isEmpty ? pressable : inMonth;
    int? first(bool Function(RefractionCalendarDayState state) test) =>
        open.where((i) => test(widget.stateOf(_days[i]))).firstOrNull;
    _focus.current =
        inMonth.where((i) => _days[i] == _last).firstOrNull ??
        first((state) => state.isSelected) ??
        first((state) => state.isToday) ??
        open.firstOrNull ??
        0;
  }

  bool _canPress(int index) {
    if (widget.onDayPressed == null) return false;
    final state = widget.stateOf(_days[index]);
    return !state.isDisabled &&
        (widget.showOutsideDays || !state.isOutsideMonth);
  }

  /// The day that [key] goes to: [from] where no other can be chosen, or null
  /// if it is not a key of the calendar.
  DateTime? _dayFor(LogicalKeyboardKey key, DateTime from) {
    final keyboard = HardwareKeyboard.instance;
    final toEdge = keyboard.isControlPressed || keyboard.isMetaPressed;
    final isEdge =
        key == LogicalKeyboardKey.home || key == LogicalKeyboardKey.end;
    if (keyboard.isAltPressed || (toEdge && !isEdge)) return null;
    final months = keyboard.isShiftPressed ? 12 : 1;
    final forward = Directionality.of(context) == TextDirection.ltr ? 1 : -1;
    final column = (from.weekday - widget.weekStartsOn) % 7;
    DateTime day(int step) => DateTime(from.year, from.month, from.day + step);
    // As far as there may be disabled days in the way.
    List<DateTime> days(int step) => [
      for (var i = 1; i <= widget.disabledDates.length + 1; i++) day(step * i),
    ];

    // The best one first.
    final wanted = switch (key) {
      LogicalKeyboardKey.arrowLeft => days(-forward),
      LogicalKeyboardKey.arrowRight => days(forward),
      LogicalKeyboardKey.arrowUp => days(-7),
      LogicalKeyboardKey.arrowDown => days(7),
      LogicalKeyboardKey.home =>
        toEdge
            ? _daysNear(from, day: 1)
            : [for (var i = -column; i < 0; i++) day(i)],
      LogicalKeyboardKey.end =>
        toEdge
            ? _daysNear(from, day: 31)
            : [for (var i = 6 - column; i > 0; i--) day(i)],
      LogicalKeyboardKey.pageUp => _daysNear(from, months: -months),
      LogicalKeyboardKey.pageDown => _daysNear(from, months: months),
      _ => null,
    };
    if (wanted == null) return null;
    return wanted.where((day) => !widget.stateOf(day).isDisabled).firstOrNull ??
        from;
  }

  /// The days of the month that is [months] after the one of [from], the
  /// nearest to [day] first.
  List<DateTime> _daysNear(DateTime from, {int months = 0, int? day}) {
    final month = from.month + months;
    final last = DateTime(from.year, month + 1, 0).day;
    final middle = math.min(day ?? from.day, last);
    return [
      for (var off = 0; off < last; off++)
        for (final number in {middle - off, middle + off})
          if (number >= 1 && number <= last) DateTime(from.year, month, number),
    ];
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final from = _days[_focus.current];
    final to = _dayFor(event.logicalKey, from);
    if (to == null) return KeyEventResult.ignored;
    if (to == from) return KeyEventResult.handled;
    if (to.year == widget.month.year && to.month == widget.month.month) {
      _focus.focus(_days.indexOf(to));
    } else {
      _next = to;
      widget.onMonthChanged(DateTime(to.year, to.month));
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final look = widget.style;
    final size = CalendarMonth.daySizeOf(data, look);
    final gap = CalendarMonth.dayGapOf(data, look);
    final type = data.resolvedTypography;
    final words = Localizations.of<MaterialLocalizations>(
      context,
      MaterialLocalizations,
    );
    final other = otherLanguageOf(context);
    // Flutter has one letter for a weekday, and two are easier to tell apart.
    final weekdays =
        widget.weekdayLabels ??
        other?.narrowWeekdays ??
        CalendarMonth.defaultWeekdayLabels;
    final months =
        widget.monthLabels ??
        (other == null ? CalendarMonth.defaultMonthLabels : null);
    final foreground = look?.foreground ?? data.colors.foreground;

    Widget arrow(RefractionIconShape icon, String label, int step) => Expanded(
      child: Center(
        heightFactor: 1,
        child: RefractionButton(
          variant: RefractionButtonVariant.ghost,
          size: RefractionButtonSize.icon,
          semanticLabel: label,
          style: RefractionButtonStyle(
            height: size,
            borderRadius: look?.dayBorderRadius,
            foreground: look?.foreground,
            hoverBackground: look?.hoverBackground,
            // Named here: a foreground of its own would otherwise stay
            // under the pointer too.
            hoverForeground:
                look?.hoverForeground ?? data.colors.accentForeground,
            focusRingColor: look?.focusRingColor,
          ),
          onPressed: () => widget.onMonthChanged(
            DateTime(widget.month.year, widget.month.month + step),
          ),
          child: RefractionIcon(icon, size: 16, mirrorsInRtl: true),
        ),
      ),
    );

    final weekdayRow = Padding(
      padding: EdgeInsets.only(
        top: data.spacingXs + _weekdayPadding,
        bottom: _weekdayPadding,
      ),
      child: Semantics(
        role: SemanticsRole.row,
        explicitChildNodes: true,
        child: Row(
          spacing: gap,
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Semantics(
                  role: SemanticsRole.columnHeader,
                  child: Text(
                    weekdays[(widget.weekStartsOn + i) % 7],
                    // A screen reader says the whole name, where it is known.
                    semanticsLabel:
                        widget.weekdayLabels == null && other == null
                        ? CalendarMonth._weekdayNames[(widget.weekStartsOn +
                                  i) %
                              7]
                        : null,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    style: type.caption
                        .copyWith(
                          color: data.colors.mutedForeground,
                          fontWeight: FontWeight.w500,
                          height: _weekdayLine / (type.caption.fontSize ?? 12),
                        )
                        .merge(look?.weekdayStyle),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // On the seven columns of the days, so each arrow sits over one.
        Row(
          spacing: gap,
          children: [
            arrow(
              RefractionIcons.chevronLeft,
              widget.previousMonthLabel ??
                  words?.previousMonthTooltip ??
                  'Previous month',
              -1,
            ),
            Expanded(
              flex: 5,
              child: Semantics(
                liveRegion: true,
                child: Text(
                  months == null
                      ? other!.formatMonthYear(widget.month)
                      : '${months[widget.month.month - 1]} ${widget.month.year}',
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type.body
                      .copyWith(color: foreground, fontWeight: FontWeight.w600)
                      .merge(look?.titleStyle),
                ),
              ),
            ),
            arrow(
              RefractionIcons.chevronRight,
              widget.nextMonthLabel ?? words?.nextMonthTooltip ?? 'Next month',
              1,
            ),
          ],
        ),
        // A table to a screen reader, as on a page.
        Semantics(
          role: SemanticsRole.table,
          explicitChildNodes: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              weekdayRow,
              Focus(
                canRequestFocus: false,
                skipTraversal: true,
                onKeyEvent: _onKey,
                // Nothing of its own between the table and its rows.
                includeSemantics: false,
                child: _RaisedFlex(
                  // Another month is other days: none fades from what it was before.
                  key: ValueKey((
                    widget.month.year,
                    widget.month.month,
                    widget.weekStartsOn,
                  )),
                  direction: Axis.vertical,
                  mainAxisSize: MainAxisSize.min,
                  spacing: gap,
                  raised: _ringed == null ? null : _ringed! ~/ 7,
                  children: [
                    for (var week = 0; week < _days.length; week += 7)
                      Semantics(
                        role: SemanticsRole.row,
                        explicitChildNodes: true,
                        child: _RaisedFlex(
                          direction: Axis.horizontal,
                          spacing: gap,
                          raised: _ringed != null && _ringed! ~/ 7 == week ~/ 7
                              ? _ringed! % 7
                              : null,
                          children: [
                            for (var i = week; i < week + 7; i++)
                              Expanded(
                                child: Semantics(
                                  role: SemanticsRole.cell,
                                  explicitChildNodes: true,
                                  child: _cell(i, size: size, gap: gap),
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _cell(int index, {required double size, required double gap}) {
    final date = _days[index];
    final state = widget.stateOf(date);
    if (state.isOutsideMonth && !widget.showOutsideDays) {
      return SizedBox(height: size);
    }
    final press = _canPress(index)
        ? () {
            _last = date;
            _focus.current = index;
            widget.onDayPressed!(date);
          }
        : null;
    // Where no day can be chosen they are not buttons, only days.
    final selectable = widget.onDayPressed != null;
    Widget focusable(Widget child) => Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: (inside) {
        if (inside) _last = date;
      },
      child: child,
    );
    if (widget.dayBuilder case final build?) {
      final drawn = build(context, date, state);
      final day = widget.onDayPressed == null
          ? drawn
          : focusable(
              _DrawnDay(
                date: date,
                state: state,
                focusNode: _focus[index],
                onPressed: press,
                onFocusShown: (shown) => _ring(index, shown),
                style: widget.style,
                child: drawn,
              ),
            );
      // A day drawn by the app gets a square, as wide as its column.
      return widget.style?.daySize == null
          ? AspectRatio(aspectRatio: 1, child: day)
          : SizedBox(height: size, child: day);
    }
    bool inRange(int days) {
      final near = widget.stateOf(
        DateTime(date.year, date.month, date.day + days),
      );
      return near.isRangeStart || near.isRangeMiddle || near.isRangeEnd;
    }

    Widget day(bool hovered, bool focused) => _Day(
      date: date,
      state: state,
      selectable: selectable,
      column: index % 7,
      // The first day alone, before the last one is picked, has no band.
      bandBefore:
          state.isRangeMiddle ||
          (state.isRangeEnd && !state.isRangeStart && inRange(-1)),
      bandAfter:
          state.isRangeMiddle ||
          (state.isRangeStart && !state.isRangeEnd && inRange(1)),
      size: size,
      gap: gap,
      hovered: hovered,
      focused: focused,
      markers: widget.markersBuilder?.call(context, date) ?? const [],
      style: widget.style,
    );

    if (!selectable) {
      return state.isDisabled
          ? MouseRegion(
              cursor: SystemMouseCursors.forbidden,
              child: day(false, false),
            )
          : day(false, false);
    }
    return focusable(
      Pressable(
        focusNode: _focus[index],
        onPressed: press,
        onFocusShown: (shown) => _ring(index, shown),
        builder: (context, hovered, focused) => day(hovered, focused),
      ),
    );
  }
}

/// A row or column that paints the child at [raised] over the others, so that
/// its focus ring is not under the fill of the next one.
class _RaisedFlex extends Flex {
  const _RaisedFlex({
    super.key,
    required super.direction,
    required this.raised,
    super.mainAxisSize,
    super.spacing,
    super.children,
  });

  final int? raised;

  @override
  RenderFlex createRenderObject(BuildContext context) => _RenderRaisedFlex(
    direction: direction,
    mainAxisSize: mainAxisSize,
    mainAxisAlignment: mainAxisAlignment,
    crossAxisAlignment: crossAxisAlignment,
    textDirection: getEffectiveTextDirection(context),
    verticalDirection: verticalDirection,
    spacing: spacing,
  )..raised = raised;

  @override
  void updateRenderObject(BuildContext context, RenderFlex renderObject) {
    super.updateRenderObject(context, renderObject);
    (renderObject as _RenderRaisedFlex).raised = raised;
  }
}

class _RenderRaisedFlex extends RenderFlex {
  _RenderRaisedFlex({
    super.direction,
    super.mainAxisSize,
    super.mainAxisAlignment,
    super.crossAxisAlignment,
    super.textDirection,
    super.verticalDirection,
    super.spacing,
  });

  int? _raised;

  set raised(int? value) {
    if (value == _raised) return;
    _raised = value;
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_raised == null) return super.paint(context, offset);
    RenderBox? last;
    var index = 0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (index++ == _raised) {
        last = child;
      } else {
        _paintOne(context, offset, child);
      }
    }
    if (last != null) _paintOne(context, offset, last);
  }

  void _paintOne(PaintingContext context, Offset offset, RenderBox child) =>
      context.paintChild(
        child,
        (child.parentData! as FlexParentData).offset + offset,
      );
}

/// What a screen reader says for [date]: its number alone does not say which
/// month it is in.
String? _nameOf(
  BuildContext context,
  DateTime date,
  RefractionCalendarDayState state,
) {
  final words = Localizations.of<MaterialLocalizations>(
    context,
    MaterialLocalizations,
  );
  return words == null
      ? null
      : [
          words.formatFullDate(date),
          if (state.isToday) words.currentDateLabel,
        ].join(', ');
}

/// A day that the app draws and that can be chosen.
class _DrawnDay extends StatelessWidget {
  final DateTime date;
  final RefractionCalendarDayState state;
  final FocusNode focusNode;
  final VoidCallback? onPressed;
  final ValueChanged<bool> onFocusShown;
  final RefractionCalendarStyle? style;
  final Widget child;

  const _DrawnDay({
    required this.date,
    required this.state,
    required this.focusNode,
    required this.onPressed,
    required this.onFocusShown,
    required this.style,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    return Semantics(
      label: _nameOf(context, date, state),
      selected: state.isSelected,
      child: Pressable(
        focusNode: focusNode,
        onPressed: onPressed,
        onFocusShown: onFocusShown,
        builder: (context, hovered, focused) => Container(
          foregroundDecoration: focusRing(
            shown: focused,
            color: style?.focusRingColor ?? data.colors.ring,
            width: data.focusRingWidth,
            borderRadius:
                style?.dayBorderRadius ??
                BorderRadius.circular(data.buttonRadius),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _Day extends StatelessWidget {
  final DateTime date;
  final RefractionCalendarDayState state;

  /// Whether days can be chosen at all.
  final bool selectable;

  /// Where the day is in its week, 0 to 6.
  final int column;

  /// Whether the band of a range comes from the day before, or goes on to the
  /// day after.
  final bool bandBefore;
  final bool bandAfter;
  final double size;
  final double gap;
  final bool hovered;
  final bool focused;
  final List<Widget> markers;
  final RefractionCalendarStyle? style;

  const _Day({
    required this.date,
    required this.state,
    required this.selectable,
    required this.column,
    required this.bandBefore,
    required this.bandAfter,
    required this.size,
    required this.gap,
    required this.hovered,
    required this.focused,
    required this.markers,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final look = style;
    final chosen =
        state.isSelected && !state.isRangeMiddle && !state.isDisabled;
    final inRange = state.isRangeMiddle && !state.isDisabled;
    final hoverFill = look?.hoverBackground ?? colors.accent;
    final hoverText = look?.hoverForeground ?? colors.accentForeground;
    final band = look?.rangeBackground ?? colors.accent;

    final (Color? fill, Color ink, FontWeight weight) = switch (state) {
      RefractionCalendarDayState(isDisabled: true) => (
        null,
        look?.foreground ?? colors.foreground,
        FontWeight.w400,
      ),
      _ when chosen => (
        hovered
            ? look?.hoverSelectedBackground ??
                  look?.selectedBackground ??
                  colors.primary.withValues(alpha: 0.9)
            : look?.selectedBackground ?? colors.primary,
        look?.selectedForeground ?? colors.primaryForeground,
        look?.selectedFontWeight ?? FontWeight.w500,
      ),
      _ when inRange => (
        hovered
            ? look?.hoverRangeBackground ??
                  Color.alphaBlend(
                    colors.foreground.withValues(alpha: 0.08),
                    band,
                  )
            : null,
        look?.rangeForeground ?? colors.accentForeground,
        FontWeight.w400,
      ),
      RefractionCalendarDayState(isToday: true) => (
        look?.todayBackground ?? colors.accent,
        look?.todayForeground ?? colors.accentForeground,
        look?.todayFontWeight ?? FontWeight.w600,
      ),
      _ when hovered => (hoverFill, hoverText, FontWeight.w400),
      RefractionCalendarDayState(isOutsideMonth: true) => (
        null,
        look?.outsideForeground ?? colors.mutedForeground,
        FontWeight.w400,
      ),
      _ => (null, look?.foreground ?? colors.foreground, FontWeight.w400),
    };

    final radius =
        look?.dayBorderRadius ?? BorderRadius.circular(data.buttonRadius);

    Widget day = AnimatedContainer(
      duration: motionOf(context),
      curve: data.motionCurve,
      width: size,
      height: size,
      decoration: BoxDecoration(
        // Clear, but of the same color, so that it fades without a grey step.
        color: fill ?? hoverFill.withValues(alpha: 0),
        borderRadius: radius,
      ),
      foregroundDecoration: focusRing(
        shown: focused,
        color: look?.focusRingColor ?? colors.ring,
        width: data.focusRingWidth,
        borderRadius: radius,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            '${date.day}',
            semanticsLabel: _nameOf(context, date, state),
            style: data.resolvedTypography.body
                .copyWith(
                  height: 1,
                  fontWeight: weight,
                  fontFeatures: const [FontFeature.tabularFigures()],
                )
                .merge(look?.dayStyle)
                .copyWith(color: ink),
          ),
          if (markers.isNotEmpty)
            Positioned(
              bottom: 2,
              child: Row(mainAxisSize: MainAxisSize.min, children: markers),
            ),
        ],
      ),
    );
    if (state.isDisabled) {
      day = Opacity(
        opacity: look?.disabledOpacity ?? data.disabledOpacity,
        child: day,
      );
    }

    return Semantics(
      selected: selectable ? state.isSelected : null,
      child: SizedBox(
        height: size,
        child: Stack(
          alignment: Alignment.center,
          // The band goes on over the room between two days.
          clipBehavior: Clip.none,
          children: [
            if (bandBefore || bandAfter)
              PositionedDirectional(
                top: 0,
                bottom: 0,
                start: bandBefore && column == 0 ? 0 : -gap / 2,
                end: bandAfter && column == 6 ? 0 : -gap / 2,
                child: FractionallySizedBox(
                  alignment: bandBefore
                      ? AlignmentDirectional.centerStart
                      : AlignmentDirectional.centerEnd,
                  widthFactor: bandBefore && bandAfter ? 1 : 0.5,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: band,
                      // It goes on in another week, so it ends round here.
                      borderRadius: BorderRadiusDirectional.horizontal(
                        start: bandBefore && column == 0
                            ? radius.topLeft
                            : Radius.zero,
                        end: bandAfter && column == 6
                            ? radius.topRight
                            : Radius.zero,
                      ),
                    ),
                  ),
                ),
              ),
            day,
          ],
        ),
      ),
    );
  }
}
