import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../components/button.dart';
import '../components/calendar.dart';
import '../theme/refraction_theme.dart';
import 'focus_ring.dart';
import 'pressable.dart';
import 'roving_grid.dart';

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

/// A month: its name between two arrows, the weekdays and the days.
///
/// The days are one stop for the Tab key. The arrow keys move between them and
/// on into the months before and after, Home and End within the week, or the
/// month with Control or Command, Page Up and Page Down by a month, or a year
/// with Shift.
class CalendarMonth extends StatefulWidget {
  /// Any day in the month that is shown.
  final DateTime month;
  final ValueChanged<DateTime> onMonthChanged;

  /// What a day is: selected, today, outside the month and so on.
  final RefractionCalendarDayState Function(DateTime date) stateOf;

  /// What a press on a day does. Without it the days are only shown.
  final ValueChanged<DateTime>? onDayPressed;
  final bool showOutsideDays;

  /// Whether the days get the keyboard's focus when they first show.
  final bool autofocus;
  final Widget Function(BuildContext, DateTime, RefractionCalendarDayState)?
  dayBuilder;
  final List<Widget> Function(BuildContext, DateTime)? markersBuilder;

  /// The first day of a week, [DateTime.monday] to [DateTime.sunday].
  final int weekStartsOn;

  /// From Sunday to Saturday, whichever day a week starts on.
  final List<String> weekdayLabels;
  final List<String> monthLabels;

  /// A resolved style.
  final RefractionCalendarStyle? style;

  const CalendarMonth({
    super.key,
    required this.month,
    required this.onMonthChanged,
    required this.stateOf,
    required this.onDayPressed,
    this.showOutsideDays = true,
    this.autofocus = false,
    this.dayBuilder,
    this.markersBuilder,
    this.weekStartsOn = DateTime.sunday,
    this.weekdayLabels = defaultWeekdayLabels,
    this.monthLabels = defaultMonthLabels,
    this.style,
  });

  static const defaultWeekdayLabels = [
    'Su',
    'Mo',
    'Tu',
    'We',
    'Th',
    'Fr',
    'Sa',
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
  State<CalendarMonth> createState() => _CalendarMonthState();
}

class _CalendarMonthState extends State<CalendarMonth> {
  RovingGridFocus _focus = RovingGridFocus();
  late List<DateTime> _days = _daysShown();

  /// The day in another month that a key went to, until that month is shown.
  DateTime? _next;

  List<DateTime> _daysShown() =>
      daysAround(widget.month, weekStartsOn: widget.weekStartsOn);

  @override
  void initState() {
    super.initState();
    _focus.resize(_days.length);
    _aim();
    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus.focus(_focus.current);
      });
    }
  }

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

  /// Lets the Tab key go to the selected day, to today, or to the first one.
  void _aim() {
    final open = [
      for (var i = 0; i < _days.length; i++)
        if (_canPress(i) && !widget.stateOf(_days[i]).isOutsideMonth) i,
    ];
    int? first(bool Function(RefractionCalendarDayState state) test) =>
        open.where((i) => test(widget.stateOf(_days[i]))).firstOrNull;
    _focus.current =
        first((state) => state.isSelected) ??
        first((state) => state.isToday) ??
        open.firstOrNull ??
        0;
  }

  bool _canPress(int index) {
    if (widget.onDayPressed == null || widget.dayBuilder != null) return false;
    final state = widget.stateOf(_days[index]);
    return !state.isDisabled &&
        (widget.showOutsideDays || !state.isOutsideMonth);
  }

  /// The day that [key] goes to: [from] where no other can be chosen, or null
  /// if it is not a key of the calendar.
  DateTime? _dayFor(LogicalKeyboardKey key, DateTime from) {
    final keyboard = HardwareKeyboard.instance;
    final toEdge = keyboard.isControlPressed || keyboard.isMetaPressed;
    final months = keyboard.isShiftPressed ? 12 : 1;
    final forward = Directionality.of(context) == TextDirection.ltr ? 1 : -1;
    final column = (from.weekday - widget.weekStartsOn) % 7;
    DateTime day(int step) => DateTime(from.year, from.month, from.day + step);

    // The best one first.
    final wanted = switch (key) {
      LogicalKeyboardKey.arrowLeft => [day(-forward)],
      LogicalKeyboardKey.arrowRight => [day(forward)],
      LogicalKeyboardKey.arrowUp => [day(-7)],
      LogicalKeyboardKey.arrowDown => [day(7)],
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
    final size = look?.daySize ?? data.controlHeightMd;
    final gap = look?.dayGap ?? data.spacingXs;
    final type = data.resolvedTypography;
    final words = Localizations.of<MaterialLocalizations>(
      context,
      MaterialLocalizations,
    );
    final foreground = look?.foreground ?? data.colors.foreground;

    Widget arrow(IconData icon, String label, int step) => Expanded(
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
            hoverForeground: look?.hoverForeground,
            focusRingColor: look?.focusRingColor,
          ),
          onPressed: () => widget.onMonthChanged(
            DateTime(widget.month.year, widget.month.month + step),
          ),
          child: Icon(icon),
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // On the seven columns of the days, so each arrow sits over one.
        Row(
          children: [
            arrow(
              Icons.chevron_left,
              words?.previousMonthTooltip ?? 'Previous month',
              -1,
            ),
            Expanded(
              flex: 5,
              child: Semantics(
                liveRegion: true,
                child: Text(
                  '${widget.monthLabels[widget.month.month - 1]} ${widget.month.year}',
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
              Icons.chevron_right,
              words?.nextMonthTooltip ?? 'Next month',
              1,
            ),
          ],
        ),
        Padding(
          padding: EdgeInsets.only(top: data.spacingSm, bottom: data.spacingXs),
          child: Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Text(
                    widget.weekdayLabels[(widget.weekStartsOn + i) % 7],
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    style: type.caption
                        .copyWith(
                          color: data.colors.mutedForeground,
                          fontWeight: FontWeight.w500,
                        )
                        .merge(look?.weekdayStyle),
                  ),
                ),
            ],
          ),
        ),
        Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onKeyEvent: _onKey,
          child: Column(
            // Another month is other days: none fades from what it was before.
            key: ValueKey((
              widget.month.year,
              widget.month.month,
              widget.weekStartsOn,
            )),
            children: [
              for (var week = 0; week < _days.length; week += 7)
                Row(
                  children: [
                    for (var i = week; i < week + 7; i++)
                      Expanded(
                        child: _cell(i, size: size, gap: gap),
                      ),
                  ],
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
      return SizedBox(height: size + gap);
    }
    if (widget.dayBuilder case final build?) {
      // A day drawn by the app gets a square, as wide as its column.
      final day = build(context, date, state);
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

    return Pressable(
      focusNode: _focus[index],
      onPressed: _canPress(index) ? () => widget.onDayPressed!(date) : null,
      builder: (context, hovered, focused) => _Day(
        date: date,
        state: state,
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
      ),
    );
  }
}

class _Day extends StatelessWidget {
  final DateTime date;
  final RefractionCalendarDayState state;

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

    final (Color? fill, Color ink) = switch (state) {
      RefractionCalendarDayState(isDisabled: true) => (
        null,
        look?.foreground ?? colors.foreground,
      ),
      _ when chosen => (
        hovered
            ? look?.hoverSelectedBackground ??
                  look?.selectedBackground ??
                  colors.primary.withValues(alpha: 0.9)
            : look?.selectedBackground ?? colors.primary,
        look?.selectedForeground ?? colors.primaryForeground,
      ),
      _ when inRange => (
        hovered
            ? Color.alphaBlend(colors.foreground.withValues(alpha: 0.08), band)
            : null,
        look?.rangeForeground ?? colors.accentForeground,
      ),
      RefractionCalendarDayState(isToday: true) => (
        look?.todayBackground ?? colors.accent,
        look?.todayForeground ?? colors.accentForeground,
      ),
      _ when hovered => (hoverFill, hoverText),
      RefractionCalendarDayState(isOutsideMonth: true) => (
        null,
        look?.outsideForeground ?? colors.mutedForeground,
      ),
      _ => (null, look?.foreground ?? colors.foreground),
    };

    final radius =
        look?.dayBorderRadius ?? BorderRadius.circular(data.radiusMd);
    final words = Localizations.of<MaterialLocalizations>(
      context,
      MaterialLocalizations,
    );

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
            // The number alone does not say which month it is in.
            semanticsLabel: words == null
                ? null
                : [
                    words.formatFullDate(date),
                    if (state.isToday) words.currentDateLabel,
                  ].join(', '),
            style: data.resolvedTypography.body
                .copyWith(
                  height: 1,
                  fontWeight: chosen || state.isToday
                      ? FontWeight.w600
                      : FontWeight.w400,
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
      day = Opacity(opacity: data.disabledOpacity, child: day);
    }

    return Semantics(
      selected: state.isSelected,
      child: SizedBox(
        height: size + gap,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (bandBefore || bandAfter)
              Positioned.fill(
                top: gap / 2,
                bottom: gap / 2,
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
