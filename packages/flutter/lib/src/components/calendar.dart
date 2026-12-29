import 'package:flutter/material.dart';

import '../internal/calendar_month.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// How many days a [RefractionCalendar] lets a person choose.
enum RefractionCalendarSelectionMode { none, single, multiple, range }

/// The look of a [RefractionCalendar], down to the pixel, and of the calendar
/// in a [RefractionDatePicker]. What a field leaves out comes from the theme's
/// tokens.
class RefractionCalendarStyle
    extends RefractionComponentStyle<RefractionCalendarStyle> {
  /// The surface behind the calendar.
  final Color? background;

  /// The outline of the surface.
  final Color? borderColor;

  /// The width of the outline. 0 leaves it out.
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

  /// The room between two days and between two weeks.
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

  /// The weight of the number of a selected day.
  final FontWeight? selectedFontWeight;

  /// The band behind the days of a range.
  final Color? rangeBackground;

  /// The fill of a day between both ends of a range under the pointer.
  /// Defaults to a little of the text color over [rangeBackground].
  final Color? hoverRangeBackground;

  /// The text of the days between both ends of a range.
  final Color? rangeForeground;

  /// The fill of today.
  final Color? todayBackground;

  /// The text of today.
  final Color? todayForeground;

  /// The weight of the number of today.
  final FontWeight? todayFontWeight;

  /// The text of the days of the months before and after.
  final Color? outsideForeground;

  /// The opacity of a day that cannot be chosen.
  final double? disabledOpacity;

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
    this.selectedFontWeight,
    this.rangeBackground,
    this.hoverRangeBackground,
    this.rangeForeground,
    this.todayBackground,
    this.todayForeground,
    this.todayFontWeight,
    this.outsideForeground,
    this.disabledOpacity,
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
      selectedFontWeight: selectedFontWeight ?? other.selectedFontWeight,
      rangeBackground: rangeBackground ?? other.rangeBackground,
      hoverRangeBackground:
          hoverRangeBackground ??
          (rangeBackground == null ? other.hoverRangeBackground : null),
      rangeForeground: rangeForeground ?? other.rangeForeground,
      todayBackground: todayBackground ?? other.todayBackground,
      todayForeground: todayForeground ?? other.todayForeground,
      todayFontWeight: todayFontWeight ?? other.todayFontWeight,
      outsideForeground: outsideForeground ?? other.outsideForeground,
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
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

/// A month of days to look at or to choose from: one, several or a range,
/// themed with [RefractionTheme].
///
/// It is as wide as its days. With a set width, such as in a `SizedBox` or a
/// column that stretches, the columns share that width and the days stay the
/// same size in the middle of them. With a [dayBuilder] it takes all the width
/// there is, as those days grow with it.
///
/// The days are one stop for the Tab key. The arrow keys go to the next day or
/// week, Home and End to the ends of the week, with Control or Command of the
/// month, Page Up and Page Down to another month, with Shift to another year.
/// The month follows, and days that cannot be chosen are skipped.
class RefractionCalendar extends StatefulWidget {
  /// Any day of the month to show, when your state holds it. Without it the
  /// calendar keeps the month itself.
  final DateTime? month;

  /// Any day of the month shown at first. Without it that of the chosen day,
  /// or of today.
  final DateTime? initialMonth;

  /// The day marked as today, and in the month shown first when nothing else
  /// says which. By default the clock's.
  final DateTime? today;

  /// The first day of a week, [DateTime.monday] to [DateTime.sunday].
  final int weekStartsOn;

  /// The first day that can be chosen.
  final DateTime? minDate;

  /// The last day that can be chosen.
  final DateTime? maxDate;

  /// Single days that cannot be chosen.
  final List<DateTime> disabledDates;

  /// How many days can be chosen.
  final RefractionCalendarSelectionMode selectionMode;

  /// The chosen day, when your state holds it.
  final DateTime? selectedDate;

  /// The day chosen at first, when the calendar keeps it.
  final DateTime? initialSelectedDate;

  /// Called with the day that was chosen, and with null when it was pressed
  /// again and cleared.
  final ValueChanged<DateTime?>? onDateSelected;

  /// Whether a press on the chosen day clears it. False for a day that must
  /// not be missing.
  final bool allowDeselect;

  /// The chosen days of [RefractionCalendarSelectionMode.multiple], when your
  /// state holds them.
  final List<DateTime>? selectedDates;

  /// The days of [RefractionCalendarSelectionMode.multiple] chosen at first,
  /// when the calendar keeps them.
  final List<DateTime>? initialSelectedDates;

  /// Called with all chosen days, in the order they were chosen in.
  final ValueChanged<List<DateTime>>? onDatesSelected;

  /// The chosen days of [RefractionCalendarSelectionMode.range], when your
  /// state holds them.
  final DateTimeRange? selectedRange;

  /// The days of [RefractionCalendarSelectionMode.range] chosen at first, when
  /// the calendar keeps them.
  final DateTimeRange? initialSelectedRange;

  /// Called with the first day as both ends, and then with the whole range.
  final ValueChanged<DateTimeRange?>? onRangeSelected;

  /// Called with the first day of the month that the arrows or the keyboard
  /// went to.
  final ValueChanged<DateTime>? onMonthChanged;

  /// Whether the days of the months before and after fill the first and the
  /// last weeks.
  final bool showOutsideDays;

  /// Draws the place of a day, a square as wide as its column. The day can
  /// still be chosen, by a press or by the keyboard; where it has a button or a
  /// link of its own, set [selectionMode] to none.
  final Widget Function(
    BuildContext context,
    DateTime date,
    RefractionCalendarDayState state,
  )?
  dayBuilder;

  /// The markers under the number of a day, such as a dot for each event.
  final List<Widget> Function(BuildContext context, DateTime date)?
  eventMarkersBuilder;

  /// The names over the columns, from Sunday to Saturday whichever day a week
  /// starts on. By default those of the app's language.
  final List<String>? weekdayLabels;

  /// The names of the months, from January to December. By default those of the
  /// app's language.
  final List<String>? monthLabels;

  /// What a screen reader calls the arrow to the month before. By default the
  /// words of the app's language.
  final String? previousMonthLabel;

  /// What a screen reader calls the arrow to the month after. By default the
  /// words of the app's language.
  final String? nextMonthLabel;

  /// The look of this one calendar, before the theme's own calendar style.
  final RefractionCalendarStyle? style;

  const RefractionCalendar({
    super.key,
    this.month,
    this.initialMonth,
    this.today,
    this.weekStartsOn = DateTime.sunday,
    this.minDate,
    this.maxDate,
    this.disabledDates = const [],
    this.selectionMode = RefractionCalendarSelectionMode.single,
    this.selectedDate,
    this.initialSelectedDate,
    this.onDateSelected,
    this.allowDeselect = true,
    this.selectedDates,
    this.initialSelectedDates,
    this.onDatesSelected,
    this.selectedRange,
    this.initialSelectedRange,
    this.onRangeSelected,
    this.onMonthChanged,
    this.showOutsideDays = true,
    this.dayBuilder,
    this.eventMarkersBuilder,
    this.weekdayLabels,
    this.monthLabels,
    this.previousMonthLabel,
    this.nextMonthLabel,
    this.style,
  }) : assert(weekStartsOn >= 1 && weekStartsOn <= 7, 'weekStartsOn is 1 to 7');

  @override
  State<RefractionCalendar> createState() => _RefractionCalendarState();
}

class _RefractionCalendarState extends State<RefractionCalendar> {
  late DateTime _ownMonth;

  /// The clock's day when the calendar was first shown.
  final _now = DateTime.now();

  // What was chosen here, for where nothing is given.
  DateTime? _ownDate;
  List<DateTime>? _ownDates;
  DateTimeRange? _ownRange;

  /// The first day of a range that has no last day yet.
  DateTime? _rangeStart;

  @override
  void initState() {
    super.initState();
    _ownDate = widget.initialSelectedDate;
    _ownDates = widget.initialSelectedDates;
    _ownRange = widget.initialSelectedRange;
    _ownMonth =
        widget.initialMonth ??
        _date ??
        _dates.firstOrNull ??
        _range?.start ??
        _today;
  }

  @override
  void didUpdateWidget(RefractionCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    // What was given and is then taken away leaves nothing behind.
    if (oldWidget.selectedDate != null && widget.selectedDate == null) {
      _ownDate = null;
    }
    if (oldWidget.selectedDates != null && widget.selectedDates == null) {
      _ownDates = null;
    }
    if (widget.selectedRange != oldWidget.selectedRange) {
      final range = widget.selectedRange;
      if (range == null) _ownRange = null;
      // Another range from outside ends the one that was begun.
      if (range == null ||
          range.start != _rangeStart ||
          range.end != _rangeStart) {
        _rangeStart = null;
      }
    }
  }

  DateTime get _today => widget.today ?? _now;
  DateTime get _month => widget.month ?? _ownMonth;

  DateTime? get _date =>
      widget.selectionMode == RefractionCalendarSelectionMode.single
      ? widget.selectedDate ?? _ownDate
      : null;

  List<DateTime> get _dates =>
      widget.selectionMode == RefractionCalendarSelectionMode.multiple
      ? widget.selectedDates ?? _ownDates ?? const []
      : const [];

  DateTimeRange? get _range =>
      widget.selectionMode == RefractionCalendarSelectionMode.range
      ? widget.selectedRange ?? _ownRange
      : null;

  bool _isDisabled(DateTime date) =>
      isOutOfRange(date, widget.minDate, widget.maxDate) ||
      widget.disabledDates.any((day) => DateUtils.isSameDay(day, date));

  void _selectDate(DateTime date) {
    final next = widget.allowDeselect && DateUtils.isSameDay(_date, date)
        ? null
        : date;
    if (widget.selectedDate == null) setState(() => _ownDate = next);
    widget.onDateSelected?.call(next);
  }

  void _toggleDate(DateTime date) {
    final others = [
      for (final day in _dates)
        if (!DateUtils.isSameDay(day, date)) day,
    ];
    final next = others.length < _dates.length ? others : [..._dates, date];
    if (widget.selectedDates == null) setState(() => _ownDates = next);
    widget.onDatesSelected?.call(next);
  }

  void _selectInRange(DateTime date) {
    final start = _rangeStart;
    final ends = start != null && !date.isBefore(start);
    final next = DateTimeRange(start: ends ? start : date, end: date);
    setState(() {
      // The first day, or one before it, which is then the first.
      _rangeStart = ends ? null : date;
      if (widget.selectedRange == null) _ownRange = next;
    });
    widget.onRangeSelected?.call(next);
  }

  /// What a press on a day does, if anything.
  ValueChanged<DateTime>? get _onDayPressed => switch (widget.selectionMode) {
    RefractionCalendarSelectionMode.none => null,
    RefractionCalendarSelectionMode.single => _selectDate,
    RefractionCalendarSelectionMode.multiple => _toggleDate,
    RefractionCalendarSelectionMode.range => _selectInRange,
  };

  void _showMonth(DateTime month) {
    if (widget.month == null) setState(() => _ownMonth = month);
    widget.onMonthChanged?.call(month);
  }

  RefractionCalendarDayState _getDayState(DateTime date) {
    final begun = widget.selectionMode == RefractionCalendarSelectionMode.range
        ? _rangeStart
        : null;
    final start = begun ?? _range?.start;
    // A range that is only begun has no last day yet.
    final end = begun == null ? _range?.end : null;
    final isRangeStart = DateUtils.isSameDay(start, date);
    final isRangeEnd = DateUtils.isSameDay(end, date);
    final isRangeMiddle =
        start != null &&
        end != null &&
        !isRangeStart &&
        !isRangeEnd &&
        date.isAfter(start) &&
        date.isBefore(end);

    return RefractionCalendarDayState(
      isSelected:
          DateUtils.isSameDay(_date, date) ||
          _dates.any((day) => DateUtils.isSameDay(day, date)) ||
          isRangeStart ||
          isRangeEnd ||
          isRangeMiddle,
      isToday: DateUtils.isSameDay(_today, date),
      isOutsideMonth: date.month != _month.month,
      isDisabled: _isDisabled(date),
      isRangeStart: isRangeStart,
      isRangeEnd: isRangeEnd,
      isRangeMiddle: isRangeMiddle,
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final own = RefractionCalendarStyle(
      foreground: data.colors.cardForeground,
      // Not the text of the card: a day or an arrow under the pointer is
      // filled with the accent.
      hoverForeground: data.colors.accentForeground,
    );
    final look =
        RefractionComponentStyle.resolve(context, widget.style)?.merge(own) ??
        own;
    final padding = look.padding ?? EdgeInsets.all(data.spacingMd);
    final line = look.borderWidth ?? data.lineWidth;
    final daysGrow = widget.dayBuilder != null && look.daySize == null;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: daysGrow
            ? double.infinity
            : CalendarMonth.widthOf(data, look) + padding.horizontal + 2 * line,
      ),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: look.background ?? data.colors.card,
          borderRadius:
              look.borderRadius ?? BorderRadius.circular(data.radiusLg),
          border: line == 0
              ? null
              : Border.all(
                  color: look.borderColor ?? data.colors.border,
                  width: line,
                ),
          boxShadow: look.shadow,
        ),
        child: CalendarMonth(
          month: _month,
          onMonthChanged: _showMonth,
          stateOf: _getDayState,
          onDayPressed: _onDayPressed,
          disabledDates: widget.disabledDates,
          showOutsideDays: widget.showOutsideDays,
          dayBuilder: widget.dayBuilder,
          markersBuilder: widget.eventMarkersBuilder,
          weekStartsOn: widget.weekStartsOn,
          weekdayLabels: widget.weekdayLabels,
          monthLabels: widget.monthLabels,
          previousMonthLabel: widget.previousMonthLabel,
          nextMonthLabel: widget.nextMonthLabel,
          style: look,
        ),
      ),
    );
  }
}
