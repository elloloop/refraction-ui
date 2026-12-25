import 'package:flutter/material.dart';
import '../internal/calendar_month.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// How many days a [RefractionCalendar] lets a person choose.
enum RefractionCalendarSelectionMode { none, single, multiple, range }

/// The look of a [RefractionCalendar], down to the pixel, and of the calendar
/// in a [RefractionDatePicker]. What a field leaves out comes from the theme's
/// tokens.
class RefractionCalendarStyle
    extends RefractionComponentStyle<RefractionCalendarStyle> {
  /// The surface behind the calendar. It has none of its own.
  final Color? background;

  /// The outline of the surface. It has none of its own.
  final Color? borderColor;

  /// The width of the outline, where there is a [borderColor].
  final double? borderWidth;

  /// The corners of the surface.
  final BorderRadius? borderRadius;

  /// The shadows under the surface.
  final List<BoxShadow>? shadow;

  /// The room around month and days.
  final EdgeInsetsGeometry? padding;

  /// The month, the arrows and the days.
  final Color? foreground;

  /// The month, over the theme's body text.
  final TextStyle? titleStyle;

  /// The names of the weekdays, over the theme's caption.
  final TextStyle? weekdayStyle;

  /// The number of a day, over the theme's body text. Its color comes from the
  /// state of the day.
  final TextStyle? dayStyle;

  /// The width and height of a day and of an arrow.
  final double? daySize;

  /// The room between two weeks.
  final double? dayGap;

  /// The corners of a day and of an arrow.
  final BorderRadius? dayBorderRadius;

  /// The fill of a day or an arrow under the pointer.
  final Color? hoverBackground;

  /// The text of a day or an arrow under the pointer.
  final Color? hoverForeground;

  /// The fill of a selected day, and of both ends of a range.
  final Color? selectedBackground;

  /// The fill of a selected day under the pointer. Defaults to
  /// [selectedBackground].
  final Color? hoverSelectedBackground;

  /// The text of a selected day.
  final Color? selectedForeground;

  /// The band behind the days of a range.
  final Color? rangeBackground;

  /// The text of the days between both ends of a range.
  final Color? rangeForeground;

  /// The fill of today.
  final Color? todayBackground;

  /// The text of today.
  final Color? todayForeground;

  /// The text of the days of the months before and after.
  final Color? outsideForeground;

  /// The ring around a day or an arrow that has the keyboard's focus.
  final Color? focusRingColor;

  /// Creates a style. Everything is optional.
  const RefractionCalendarStyle({
    this.background,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.padding,
    this.foreground,
    this.titleStyle,
    this.weekdayStyle,
    this.dayStyle,
    this.daySize,
    this.dayGap,
    this.dayBorderRadius,
    this.hoverBackground,
    this.hoverForeground,
    this.selectedBackground,
    this.hoverSelectedBackground,
    this.selectedForeground,
    this.rangeBackground,
    this.rangeForeground,
    this.todayBackground,
    this.todayForeground,
    this.outsideForeground,
    this.focusRingColor,
  });

  @override
  RefractionCalendarStyle merge(RefractionCalendarStyle? other) {
    if (other == null) return this;
    return RefractionCalendarStyle(
      background: background ?? other.background,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      foreground: foreground ?? other.foreground,
      titleStyle: other.titleStyle?.merge(titleStyle) ?? titleStyle,
      weekdayStyle: other.weekdayStyle?.merge(weekdayStyle) ?? weekdayStyle,
      dayStyle: other.dayStyle?.merge(dayStyle) ?? dayStyle,
      daySize: daySize ?? other.daySize,
      dayGap: dayGap ?? other.dayGap,
      dayBorderRadius: dayBorderRadius ?? other.dayBorderRadius,
      hoverBackground: hoverBackground ?? other.hoverBackground,
      hoverForeground: hoverForeground ?? other.hoverForeground,
      selectedBackground: selectedBackground ?? other.selectedBackground,
      hoverSelectedBackground:
          hoverSelectedBackground ??
          selectedBackground ??
          other.hoverSelectedBackground,
      selectedForeground: selectedForeground ?? other.selectedForeground,
      rangeBackground: rangeBackground ?? other.rangeBackground,
      rangeForeground: rangeForeground ?? other.rangeForeground,
      todayBackground: todayBackground ?? other.todayBackground,
      todayForeground: todayForeground ?? other.todayForeground,
      outsideForeground: outsideForeground ?? other.outsideForeground,
      focusRingColor: focusRingColor ?? other.focusRingColor,
    );
  }
}

/// What a day in a [RefractionCalendar] is.
class RefractionCalendarDayState {
  final bool isSelected;
  final bool isToday;
  final bool isOutsideMonth;
  final bool isDisabled;
  final bool isRangeStart;
  final bool isRangeEnd;
  final bool isRangeMiddle;

  const RefractionCalendarDayState({
    this.isSelected = false,
    this.isToday = false,
    this.isOutsideMonth = false,
    this.isDisabled = false,
    this.isRangeStart = false,
    this.isRangeEnd = false,
    this.isRangeMiddle = false,
  });
}

/// A month of days to look at or to choose from, themed with [RefractionTheme].
///
/// It is as wide as the space it gets; the days stay the same size in the
/// middle of their columns.
///
/// The days are one stop for the Tab key. The arrow keys go to the next day or
/// week, Home and End to the ends of the week, Page Up and Page Down to another
/// month, with Shift to another year. The month follows, and days that cannot
/// be chosen are not reached.
class RefractionCalendar extends StatefulWidget {
  final DateTime? initialMonth;

  /// The day marked as today, and in the month shown first when neither
  /// [initialMonth] nor [selectedDate] says which. By default the clock's.
  final DateTime? today;

  /// The first day of a week, [DateTime.monday] to [DateTime.sunday].
  final int weekStartsOn;
  final DateTime? minDate;
  final DateTime? maxDate;
  final RefractionCalendarSelectionMode selectionMode;

  final DateTime? selectedDate;
  final ValueChanged<DateTime?>? onDateSelected;

  final List<DateTime>? selectedDates;
  final ValueChanged<List<DateTime>>? onDatesSelected;

  final DateTimeRange? selectedRange;
  final ValueChanged<DateTimeRange?>? onRangeSelected;

  final ValueChanged<DateTime>? onMonthChanged;
  final bool showOutsideDays;

  final Widget Function(
    BuildContext context,
    DateTime date,
    RefractionCalendarDayState state,
  )?
  dayBuilder;
  final List<Widget> Function(BuildContext context, DateTime date)?
  eventMarkersBuilder;

  /// The names over the columns, from Sunday to Saturday whichever day a week
  /// starts on.
  final List<String> weekdayLabels;
  final List<String> monthLabels;

  /// The look of this one calendar, before the theme's own calendar style.
  final RefractionCalendarStyle? style;

  const RefractionCalendar({
    super.key,
    this.initialMonth,
    this.today,
    this.weekStartsOn = DateTime.sunday,
    this.minDate,
    this.maxDate,
    this.selectionMode = RefractionCalendarSelectionMode.single,
    this.selectedDate,
    this.onDateSelected,
    this.selectedDates,
    this.onDatesSelected,
    this.selectedRange,
    this.onRangeSelected,
    this.onMonthChanged,
    this.showOutsideDays = true,
    this.dayBuilder,
    this.eventMarkersBuilder,
    this.weekdayLabels = CalendarMonth.defaultWeekdayLabels,
    this.monthLabels = CalendarMonth.defaultMonthLabels,
    this.style,
  }) : assert(weekStartsOn >= 1 && weekStartsOn <= 7, 'weekStartsOn is 1 to 7');

  @override
  State<RefractionCalendar> createState() => _RefractionCalendarState();
}

class _RefractionCalendarState extends State<RefractionCalendar> {
  late DateTime _currentMonth;

  /// The clock's day when the calendar was first shown.
  final _now = DateTime.now();

  DateTime? _rangeStart;
  DateTime? _rangeEnd;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialMonth ?? widget.selectedDate ?? _today;
    _currentMonth = DateTime(initial.year, initial.month, 1);
  }

  @override
  void didUpdateWidget(RefractionCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialMonth != null &&
        widget.initialMonth != oldWidget.initialMonth) {
      _currentMonth = DateTime(
        widget.initialMonth!.year,
        widget.initialMonth!.month,
        1,
      );
    }
    if (widget.selectedRange != oldWidget.selectedRange &&
        widget.selectedRange == null) {
      _rangeStart = null;
      _rangeEnd = null;
    }
  }

  DateTime get _today => widget.today ?? _now;

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  bool _isDisabled(DateTime date) =>
      isOutOfRange(date, widget.minDate, widget.maxDate);

  void _handleDayTap(DateTime date) {
    if (_isDisabled(date)) return;

    if (widget.selectionMode == RefractionCalendarSelectionMode.single) {
      if (widget.selectedDate != null &&
          _isSameDay(widget.selectedDate!, date)) {
        widget.onDateSelected?.call(null);
      } else {
        widget.onDateSelected?.call(date);
      }
    } else if (widget.selectionMode ==
        RefractionCalendarSelectionMode.multiple) {
      final List<DateTime> current = List.of(widget.selectedDates ?? []);
      final existingIndex = current.indexWhere((d) => _isSameDay(d, date));
      if (existingIndex >= 0) {
        current.removeAt(existingIndex);
      } else {
        current.add(date);
      }
      widget.onDatesSelected?.call(current);
    } else if (widget.selectionMode == RefractionCalendarSelectionMode.range) {
      if (_rangeStart == null || (_rangeStart != null && _rangeEnd != null)) {
        setState(() {
          _rangeStart = date;
          _rangeEnd = null;
        });
        widget.onRangeSelected?.call(DateTimeRange(start: date, end: date));
      } else {
        if (date.isBefore(_rangeStart!)) {
          setState(() {
            _rangeStart = date;
          });
          widget.onRangeSelected?.call(DateTimeRange(start: date, end: date));
        } else {
          setState(() {
            _rangeEnd = date;
          });
          widget.onRangeSelected?.call(
            DateTimeRange(start: _rangeStart!, end: date),
          );
        }
      }
    }
  }

  void _showMonth(DateTime month) {
    setState(() => _currentMonth = month);
    widget.onMonthChanged?.call(month);
  }

  RefractionCalendarDayState _getDayState(DateTime date) {
    bool isSelected = false;
    bool isRangeStart = false;
    bool isRangeEnd = false;
    bool isRangeMiddle = false;

    if (widget.selectionMode == RefractionCalendarSelectionMode.single) {
      if (widget.selectedDate != null &&
          _isSameDay(widget.selectedDate!, date)) {
        isSelected = true;
      }
    } else if (widget.selectionMode ==
        RefractionCalendarSelectionMode.multiple) {
      if (widget.selectedDates != null) {
        isSelected = widget.selectedDates!.any((d) => _isSameDay(d, date));
      }
    } else if (widget.selectionMode == RefractionCalendarSelectionMode.range) {
      final start = _rangeStart ?? widget.selectedRange?.start;
      final end = (_rangeStart != null)
          ? _rangeEnd
          : (widget.selectedRange?.end);

      if (start != null && _isSameDay(start, date)) {
        isRangeStart = true;
        isSelected = true;
        // If there's no end yet, it's not a range end
        if (end != null && _isSameDay(end, date) && _rangeEnd != null) {
          isRangeEnd = true;
        }
      } else if (end != null && _isSameDay(end, date)) {
        isRangeEnd = true;
        isSelected = true;
      }

      if (start != null && end != null) {
        if (!isRangeStart &&
            !isRangeEnd &&
            date.isAfter(start) &&
            date.isBefore(end)) {
          isRangeMiddle = true;
          isSelected = true;
        }
        if (_isSameDay(start, date) && _isSameDay(end, date)) {
          isRangeStart = true;
          isRangeEnd = true;
          isSelected = true;
        }
      }
    }

    return RefractionCalendarDayState(
      isSelected: isSelected,
      isToday: _isSameDay(_today, date),
      isOutsideMonth: date.month != _currentMonth.month,
      isDisabled: _isDisabled(date),
      isRangeStart: isRangeStart,
      isRangeEnd: isRangeEnd,
      isRangeMiddle: isRangeMiddle,
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final look = RefractionComponentStyle.resolve(context, widget.style);
    final month = CalendarMonth(
      month: _currentMonth,
      onMonthChanged: _showMonth,
      stateOf: _getDayState,
      onDayPressed: widget.selectionMode == RefractionCalendarSelectionMode.none
          ? null
          : _handleDayTap,
      showOutsideDays: widget.showOutsideDays,
      dayBuilder: widget.dayBuilder,
      markersBuilder: widget.eventMarkersBuilder,
      weekStartsOn: widget.weekStartsOn,
      weekdayLabels: widget.weekdayLabels,
      monthLabels: widget.monthLabels,
      style: look,
    );
    final line = look?.borderColor;
    return Container(
      padding: look?.padding,
      decoration: BoxDecoration(
        color: look?.background,
        borderRadius:
            look?.borderRadius ?? BorderRadius.circular(data.radiusLg),
        border: line == null
            ? null
            : Border.all(
                color: line,
                width: look?.borderWidth ?? data.borderWidth,
              ),
        boxShadow: look?.shadow,
      ),
      child: month,
    );
  }
}
