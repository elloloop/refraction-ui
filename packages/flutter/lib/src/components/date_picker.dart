import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../internal/calendar_month.dart';
import '../internal/clock.dart';
import '../internal/date_text.dart';
import '../internal/field_action.dart';
import '../internal/field_frame.dart';
import '../internal/field_text_state.dart';
import '../internal/picker_field.dart';
import '../internal/picker_surface.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'button.dart';
import 'calendar.dart';
import 'popover.dart';
import '../internal/line_icons.dart';

/// The look of a [RefractionDatePicker], down to the pixel. What a field leaves
/// out comes from the theme's tokens.
class RefractionDatePickerStyle
    extends RefractionComponentStyle<RefractionDatePickerStyle> {
  /// The fill of the field.
  final Color? background;

  /// The fill while the date can only be read.
  final Color? readOnlyBackground;

  /// The date.
  final Color? foreground;

  /// The hint while there is no date.
  final Color? placeholderColor;

  /// The hint while the date can only be read. Defaults to
  /// [placeholderColor].
  final Color? readOnlyPlaceholderColor;

  /// The calendar icon.
  final Color? iconColor;

  /// The calendar icon under the pointer.
  final Color? hoverIconColor;

  /// The outline.
  final Color? borderColor;

  /// The outline under the pointer. Defaults to [borderColor].
  final Color? hoverBorderColor;

  /// The outline, the ring and the words of a refused or invalid date.
  final Color? invalidColor;

  /// The ring while the field is open or has the keyboard's focus.
  final Color? focusRingColor;

  /// The width of the outline.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The least height.
  final double? height;

  /// The room around date and icon.
  final EdgeInsetsGeometry? padding;

  /// The width where there is room for it. Defaults to 280.
  final double? width;

  /// The date, over the theme's body text.
  final TextStyle? textStyle;

  /// The shadows under the field.
  final List<BoxShadow>? shadow;

  /// The words under a field that refused an entry, on top of the theme's
  /// caption. Their color is [invalidColor] unless it names one.
  final TextStyle? messageStyle;

  /// The room between two presets. Defaults to 8.
  final double? gap;

  /// How visible a disabled field is. The theme says it by default.
  final double? disabledOpacity;

  /// The surface the calendar opens on, before the theme's popover style.
  final RefractionPopoverStyle? panel;

  /// The calendar, before the theme's calendar style.
  final RefractionCalendarStyle? calendar;

  /// Creates a style. Everything is optional.
  const RefractionDatePickerStyle({
    this.background,
    this.readOnlyBackground,
    this.foreground,
    this.placeholderColor,
    this.readOnlyPlaceholderColor,
    this.iconColor,
    this.hoverIconColor,
    this.borderColor,
    this.hoverBorderColor,
    this.invalidColor,
    this.focusRingColor,
    this.borderWidth,
    this.borderRadius,
    this.height,
    this.padding,
    this.width,
    this.textStyle,
    this.shadow,
    this.messageStyle,
    this.gap,
    this.disabledOpacity,
    this.panel,
    this.calendar,
  });

  @override
  RefractionDatePickerStyle merge(RefractionDatePickerStyle? other) {
    if (other == null) return this;
    return RefractionDatePickerStyle(
      background: background ?? other.background,
      readOnlyBackground: readOnlyBackground ?? other.readOnlyBackground,
      foreground: foreground ?? other.foreground,
      placeholderColor: placeholderColor ?? other.placeholderColor,
      readOnlyPlaceholderColor:
          readOnlyPlaceholderColor ?? other.readOnlyPlaceholderColor,
      iconColor: iconColor ?? other.iconColor,
      hoverIconColor: hoverIconColor ?? other.hoverIconColor,
      borderColor: borderColor ?? other.borderColor,
      hoverBorderColor:
          hoverBorderColor ?? borderColor ?? other.hoverBorderColor,
      invalidColor: invalidColor ?? other.invalidColor,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      height: height ?? other.height,
      padding: padding ?? other.padding,
      width: width ?? other.width,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      shadow: shadow ?? other.shadow,
      messageStyle: other.messageStyle?.merge(messageStyle) ?? messageStyle,
      gap: gap ?? other.gap,
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
      panel: panel?.merge(other.panel) ?? other.panel,
      calendar: calendar?.merge(other.calendar) ?? other.calendar,
    );
  }
}

/// Why a [RefractionDatePicker] refused what was typed.
enum RefractionDateInvalidReason {
  /// It is not a date, or not a time.
  unparseable,

  /// It is a day outside the allowed range.
  outOfRange,
}

/// A date offered as one press above the days of a [RefractionDatePicker], such
/// as "Tomorrow".
///
/// It is found by starting from today, moving to the next [weekday] when one is
/// given, then adding [days].
class RefractionDatePreset {
  /// The words on it, in the reader's language.
  final String label;

  /// Whole days to add.
  final int days;

  /// Moves first to the next such weekday after today, [DateTime.monday] to
  /// [DateTime.sunday]. Today itself never counts.
  final int? weekday;

  /// Creates a preset.
  const RefractionDatePreset({required this.label, this.days = 0, this.weekday})
    : assert(
        weekday == null || (weekday >= 1 && weekday <= 7),
        'weekday is 1 to 7',
      );

  /// "Today", "Tomorrow" and "Next week", which is the first day of the next
  /// week.
  static List<RefractionDatePreset> defaults({
    String today = 'Today',
    String tomorrow = 'Tomorrow',
    String nextWeek = 'Next week',
    int weekStartsOn = DateTime.monday,
  }) => [
    RefractionDatePreset(label: today),
    RefractionDatePreset(label: tomorrow, days: 1),
    RefractionDatePreset(label: nextWeek, weekday: weekStartsOn),
  ];

  /// The day it stands for, given today's date.
  DateTime resolve(DateTime today) {
    // 1 to 7 days ahead: tomorrow when it is that weekday, a week ahead when
    // today is.
    final toWeekday = weekday == null
        ? 0
        : (weekday! - today.weekday - 1) % 7 + 1;
    return DateTime(today.year, today.month, today.day + toWeekday + days);
  }
}

/// A field for a date, typed or chosen in a calendar, with a time when
/// [showTime] is set.
///
/// A press or the Down arrow opens the calendar below the field; choosing a
/// day, Escape and a press anywhere else close it. Typed dates are read in the
/// order of the app's language, also with the name of a month or without the
/// year, and `2026-12-24` always. They are taken when Enter is pressed or the
/// field is left.
///
/// An entry that is no date stays as it was typed, with a message below it.
/// [value] is then the last good date: keep a form from being saved while
/// [onInvalidChanged] says so.
///
/// ```dart
/// RefractionDatePicker(
///   value: due,
///   onChanged: (date) => setState(() => due = date),
///   onClear: () => setState(() => due = null),
///   presets: RefractionDatePreset.defaults(),
/// )
/// ```
///
/// Without a [value] it keeps the date itself, from [initialValue] on.
class RefractionDatePicker extends StatefulWidget {
  /// The chosen date, when your state holds it.
  final DateTime? value;

  /// The date at first, when the picker keeps it.
  final DateTime? initialValue;

  /// Called with each newly chosen date: a day at midnight, or with [showTime]
  /// at the time chosen for it.
  final ValueChanged<DateTime>? onChanged;

  /// Called when the date is deleted from the field.
  final VoidCallback? onClear;

  /// The first day that can be chosen.
  final DateTime? minDate;

  /// The last day that can be chosen.
  final DateTime? maxDate;

  /// Whether a time is asked for as well.
  final bool showTime;

  /// The day marked as today, and in the month shown first when there is no
  /// date. By default the clock's.
  final DateTime? today;

  /// The first day of a week, [DateTime.monday] to [DateTime.sunday]. By
  /// default that of the app's language.
  final int? weekStartsOn;

  /// How the date is written and typed, such as `DD/MM/YYYY`, in place of the
  /// form of the app's language. `HH` and `mm` are the time.
  final String? format;

  /// Writes the date in place of [format], such as "18 juin 2026" in the
  /// reader's own language. It gets the date with its time.
  final String Function(DateTime date)? formatDate;

  /// Shown while there is no date. By default the form of a date, in the
  /// letters of the app's language.
  final String? placeholder;

  /// One-press dates above the days, in order.
  final List<RefractionDatePreset> presets;

  /// The name of the group of [presets] for a screen reader.
  final String presetsLabel;

  /// The name for a screen reader, when no [RefractionField] around it has one.
  final String semanticLabel;

  /// The name of the calendar button and of the open calendar.
  final String chooseDateLabel;

  /// The word before the time under the days.
  final String timeLabel;

  /// What a screen reader calls the two arrows of the calendar. By default the
  /// words of the app's language.
  final String? previousMonthLabel;
  final String? nextMonthLabel;

  /// The message for a refused entry, in place of the English one. Empty words
  /// show none.
  final String Function(RefractionDateInvalidReason reason)? invalidMessage;

  /// Called with the reason when an entry is refused, while [value] stays as it
  /// was, and with null when the field is fine again.
  final ValueChanged<RefractionDateInvalidReason?>? onInvalidChanged;

  /// Whether the date is wrong, such as one that is missing: the outline says so,
  /// and so does a screen reader. It is also while the [RefractionField] around it
  /// has an error.
  final bool invalid;

  /// Turns the field off.
  final bool enabled;

  /// Whether the date can be read and copied but not changed.
  final bool readOnly;

  /// The focus of the field, to move it there from outside.
  final FocusNode? focusNode;

  /// Whether the field takes the focus when it first shows. The calendar stays
  /// shut until it is asked for.
  final bool autofocus;

  /// The look of this one picker, before the theme's own date picker style.
  final RefractionDatePickerStyle? style;

  /// Creates a date picker.
  const RefractionDatePicker({
    super.key,
    this.value,
    this.initialValue,
    this.onChanged,
    this.onClear,
    this.minDate,
    this.maxDate,
    this.showTime = false,
    this.today,
    this.weekStartsOn,
    this.format,
    this.formatDate,
    this.placeholder,
    this.presets = const [],
    this.presetsLabel = 'Date shortcuts',
    this.semanticLabel = 'Date',
    this.chooseDateLabel = 'Choose date',
    this.timeLabel = 'Time',
    this.previousMonthLabel,
    this.nextMonthLabel,
    this.invalidMessage,
    this.onInvalidChanged,
    this.invalid = false,
    this.enabled = true,
    this.readOnly = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
  }) : assert(
         weekStartsOn == null || (weekStartsOn >= 1 && weekStartsOn <= 7),
         'weekStartsOn is 1 to 7',
       );

  @override
  State<RefractionDatePicker> createState() => _RefractionDatePickerState();
}

class _RefractionDatePickerState extends State<RefractionDatePicker>
    with
        FieldTextState,
        PickerFieldState<
          RefractionDatePicker,
          DateTime,
          RefractionDateInvalidReason
        > {
  final _days = GlobalKey<CalendarMonthState>();

  /// The calendar. The Tab key goes round in it.
  final _calendar = FocusScopeNode(
    debugLabel: 'RefractionDatePicker calendar',
    skipTraversal: true,
  );
  final _time = TextEditingController();
  late final _timeFocus = FocusNode()..addListener(_onTimeFocus);

  late DateText _dates;

  /// The month of the open calendar.
  late DateTime _month;

  /// What the field of the time showed for the date.
  String _shownTime = '';

  /// Whether it is the time that was refused.
  bool _isTimeInvalid = false;

  /// What the last press was made with, until it is over.
  PointerDeviceKind? _pointer;

  /// Whether a finger opened the calendar: the keyboard on the screen then stays
  /// away from the field until a finger goes there again.
  bool _byTouch = false;

  // A moment may come as UTC, and a date is read where the person is.
  DateTime? get _minDate => widget.minDate?.toLocal();

  DateTime? get _maxDate => widget.maxDate?.toLocal();

  DateTime get _today => dayOf((widget.today ?? DateTime.now()).toLocal());

  /// The day that a time alone belongs to.
  DateTime get _timeDay => value ?? _inRange(_today);

  /// The day of the range that is nearest to [date].
  DateTime _inRange(DateTime date) {
    final min = _minDate;
    final max = _maxDate;
    if (min != null && date.isBefore(min)) return min;
    return max != null && date.isAfter(max) ? max : date;
  }

  bool _isOutOfRange(DateTime date) => isOutOfRange(date, _minDate, _maxDate);

  DateTime? _parse(String text) =>
      _dates.parse(text, today: _today, value: value);

  /// The date the calendar marks: it follows what is typed.
  DateTime? get _marked {
    if (_isTimeInvalid || controller.text == shown) return value;
    final typed = _parse(controller.text);
    return typed == null || _isOutOfRange(typed) ? null : typed;
  }

  @override
  FocusNode? givenFocusNode(RefractionDatePicker widget) => widget.focusNode;

  @override
  DateTime? givenValue(RefractionDatePicker widget) => widget.value?.toLocal();

  @override
  DateTime? get initialValue => widget.initialValue?.toLocal();

  @override
  bool get canChange => widget.enabled && !widget.readOnly;

  @override
  void readForm() => _dates = DateText(
    words: MaterialLocalizations.of(context),
    use24Hour: uses24HourClock(context),
    format: widget.format,
    formatDate: widget.formatDate,
    showTime: widget.showTime,
  );

  @override
  String write(DateTime value) => _dates.write(value);

  @override
  void writeValue() {
    super.writeValue();
    final value = this.value;
    _isTimeInvalid = false;
    _shownTime = value == null ? '' : _dates.writeTime(value);
    setFieldText(_time, _shownTime);
  }

  @override
  void tellValue(DateTime? value) =>
      value == null ? widget.onClear?.call() : widget.onChanged?.call(value);

  @override
  void tellInvalid(RefractionDateInvalidReason? reason) =>
      widget.onInvalidChanged?.call(reason);

  @override
  void dispose() {
    _calendar.dispose();
    _time.dispose();
    _timeFocus.dispose();
    super.dispose();
  }

  // ─── The calendar ────────────────────────────────────────────────────────

  /// Opens the calendar, and moves the focus into its [days] or leaves it in the
  /// field, where a person can type on.
  void _open({required bool days, bool byTouch = false}) {
    if (!canChange) return focusNode.requestFocus();
    if (!panel.isShowing) {
      setState(() {
        _byTouch = byTouch;
        _month = _inRange(_marked ?? _today);
        _calendar.canRequestFocus = true;
        panel.show();
      });
    }
    if (!days) return focusNode.requestFocus();
    // Once they are there.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _days.currentState?.focusDay();
    });
  }

  /// Closes it, with the focus back on the field.
  void _closeAndReturn() {
    if (!panel.isShowing) return;
    close();
    focusNode.requestFocus();
  }

  PointerDeviceKind? _takePointer() {
    final pointer = _pointer;
    _pointer = null;
    return pointer;
  }

  void _onPointerDown(PointerDownEvent event) {
    _pointer = event.kind;
    if (event.kind != PointerDeviceKind.touch || !canChange) return;
    // Before the field gets the focus, which would bring up the keyboard.
    final byTouch = !panel.isShowing && !focusNode.hasFocus;
    if (byTouch != _byTouch) setState(() => _byTouch = byTouch);
  }

  void _onFieldTap() {
    final byTouch = _takePointer() == PointerDeviceKind.touch;
    if (panel.isShowing) {
      focusNode.requestFocus();
    } else {
      _open(days: byTouch, byTouch: byTouch);
    }
  }

  void _onButton() {
    final pointer = _takePointer();
    if (panel.isShowing) return _closeAndReturn();
    _open(
      days: pointer != PointerDeviceKind.mouse,
      byTouch: pointer == PointerDeviceKind.touch,
    );
  }

  // ─── The date ────────────────────────────────────────────────────────────

  void _choose(DateTime date) {
    setState(() => _month = date);
    final value = this.value;
    final same =
        value != null &&
        DateUtils.isSameDay(value, date) &&
        (!widget.showTime ||
            (value.hour == date.hour && value.minute == date.minute));
    // The one that is there may have a time that nobody sees.
    choose(same ? value : date);
  }

  void _chooseDay(DateTime date) {
    // A press does not take the focus from the time that is typed.
    _commitTime();
    final value = this.value;
    _choose(
      widget.showTime && value != null
          ? withMinutes(date, value.hour * 60 + value.minute)
          : date,
    );
    // The time is still to come.
    if (!widget.showTime) _closeAndReturn();
  }

  void _choosePreset(RefractionDatePreset preset) {
    // Now, not when it was drawn: that may have been yesterday.
    final day = preset.resolve(_today);
    if (!_isOutOfRange(day)) _chooseDay(day);
  }

  /// Takes what was typed, or says why it cannot.
  void _commit() {
    final text = controller.text.trim();
    if (!canChange || _isTimeInvalid || text == shown) return;
    final date = _parse(text);
    if (text.isEmpty) {
      choose(null);
    } else if (date == null) {
      setInvalid(RefractionDateInvalidReason.unparseable);
    } else if (_isOutOfRange(date)) {
      setInvalid(RefractionDateInvalidReason.outOfRange);
    } else {
      _choose(date);
    }
  }

  void _onTyped(String text) {
    // What was refused as a time is part of this text now.
    if (_isTimeInvalid) setFieldText(_time, _shownTime);
    _isTimeInvalid = false;
    setInvalid(null);
    final date = _parse(text);
    if (date == null || _isOutOfRange(date)) return;
    setState(() => _month = date);
    if (_dates.isWhole(text, date)) _choose(date);
  }

  void _onTimeTyped(String text) {
    if (!_isTimeInvalid) return;
    _isTimeInvalid = false;
    setFieldText(controller, shown);
    setInvalid(null);
  }

  void _onTimeFocus() {
    if (!_timeFocus.hasFocus) _commitTime();
    setState(() {});
  }

  void _commitTime() {
    final text = _time.text.trim();
    if (_isTimeInvalid || text == _shownTime) return;
    final minutes = _dates.parseMinutes(text);
    if (minutes != null) {
      _choose(withMinutes(_timeDay, minutes));
    } else if (text.isEmpty) {
      setFieldText(_time, _shownTime);
    } else {
      _isTimeInvalid = true;
      // It stands in the field, which also says so with the calendar closed.
      setFieldText(controller, _dates.withTypedTime(_timeDay, text));
      setInvalid(RefractionDateInvalidReason.unparseable);
    }
  }

  void _stepTime(int direction) => _choose(
    withMinutes(_timeDay, _dates.step(_time.text, direction, value: value)),
  );

  // ─── The keyboard ────────────────────────────────────────────────────────

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    if (!focusNode.hasFocus) return _onCalendarKey(event.logicalKey);
    if (!canChange || controller.value.composing.isValid) {
      return KeyEventResult.ignored;
    }
    final keyboard = HardwareKeyboard.instance;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown
          // These move or select in the text.
          when !keyboard.isShiftPressed &&
              !keyboard.isControlPressed &&
              !keyboard.isMetaPressed:
        _open(days: true);
      case LogicalKeyboardKey.tab:
        // On to what comes after the field, not into the calendar.
        _calendar.canRequestFocus = false;
        close();
        return KeyEventResult.ignored;
      case LogicalKeyboardKey.escape when panel.isShowing:
        close();
      case LogicalKeyboardKey.escape
          when invalid != null || controller.text != shown:
        revert();
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter
          // An Enter with nothing to take is for the form around the field.
          when panel.isShowing || controller.text != shown:
        _onSubmit();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  KeyEventResult _onCalendarKey(LogicalKeyboardKey key) {
    if (key == LogicalKeyboardKey.escape && panel.isShowing) {
      // What is typed for the time is dropped, not taken.
      if (!_isTimeInvalid) setFieldText(_time, _shownTime);
      _closeAndReturn();
      return KeyEventResult.handled;
    }
    if (!_timeFocus.hasFocus || _time.value.composing.isValid) {
      return KeyEventResult.ignored;
    }
    switch (key) {
      case LogicalKeyboardKey.arrowUp:
        _stepTime(1);
      case LogicalKeyboardKey.arrowDown:
        _stepTime(-1);
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter:
        _closeAndReturn();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _onSubmit() {
    _commit();
    close();
  }

  String _message(RefractionDateInvalidReason reason) {
    if (widget.invalidMessage case final words?) return words(reason);
    if (reason == RefractionDateInvalidReason.unparseable) {
      // No day can be taken for a month in the example.
      final example = DateTime(_today.year, 12, 31, 9, 30);
      return 'Enter a date like ${_dates.write(example)}.';
    }
    final min = _minDate;
    final max = _maxDate;
    return switch ((min, max)) {
      (final min?, final max?) =>
        'Choose a date between ${_dates.writeDay(min)} and '
            '${_dates.writeDay(max)}.',
      (final min?, null) => 'Choose a date from ${_dates.writeDay(min)} on.',
      (null, final max?) => 'Choose a date up to ${_dates.writeDay(max)}.',
      (null, null) => '',
    };
  }

  // ─── The look ────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final size = _panelSize(data, style);
    final reason = invalid;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: style?.width ?? _width),
      child: Listener(
        onPointerDown: _onPointerDown,
        child: PickerField(
          panel: panel,
          panelWidth: size.width,
          panelHeight: size.height,
          panelBuilder: (context) =>
              FocusScope(node: _calendar, child: _buildPanel(context, style)),
          controller: controller,
          focusNode: focusNode,
          onKey: _onKey,
          onTap: _onFieldTap,
          onChanged: _onTyped,
          onSubmit: _onSubmit,
          onLeave: _onSubmit,
          onPressOutside: () {
            _commit();
            _calendar.hasFocus ? _closeAndReturn() : close();
          },
          enabled: widget.enabled,
          readOnly: widget.readOnly,
          autofocus: widget.autofocus,
          // The field belongs to its calendar.
          active: panel.isShowing,
          invalid: widget.invalid || reason != null,
          keyboardType: _byTouch ? TextInputType.none : TextInputType.text,
          label: widget.semanticLabel,
          placeholder: widget.placeholder ?? _dates.placeholder,
          message: reason == null ? '' : _message(reason),
          look: _lookOf(style),
          trailing: IconTheme.merge(
            data: IconThemeData(
              color: style?.iconColor ?? data.colors.mutedForeground,
            ),
            // The Down arrow of the field does the same.
            child: ExcludeFocus(
              child: FieldAction(
                icon: RefractionIcons.calendar,
                // A field that is only read shows the button as off, as a
                // field that is off does as a whole.
                dimmed: widget.readOnly && widget.enabled,
                label: widget.chooseDateLabel,
                onPressed: canChange ? _onButton : null,
                hoverColor: style?.hoverIconColor,
              ),
            ),
          ),
        ),
      ),
    );
  }

  static PickerFieldLook _lookOf(RefractionDatePickerStyle? style) =>
      PickerFieldLook(
        background: style?.background,
        readOnlyBackground: style?.readOnlyBackground,
        foreground: style?.foreground,
        placeholderColor: style?.placeholderColor,
        readOnlyPlaceholderColor: style?.readOnlyPlaceholderColor,
        borderColor: style?.borderColor,
        hoverBorderColor: style?.hoverBorderColor,
        invalidColor: style?.invalidColor,
        focusRingColor: style?.focusRingColor,
        borderWidth: style?.borderWidth,
        borderRadius: style?.borderRadius,
        height: style?.height,
        padding: style?.padding,
        textStyle: style?.textStyle,
        shadow: style?.shadow,
        messageStyle: style?.messageStyle,
        disabledOpacity: style?.disabledOpacity,
      );

  /// How much room the calendar and what is around it take.
  Size _panelSize(RefractionThemeData data, RefractionDatePickerStyle? style) {
    final calendar = RefractionComponentStyle.resolve(context, style?.calendar);
    final panel = RefractionComponentStyle.resolve(context, style?.panel);
    final around = (panel?.padding ?? EdgeInsets.all(data.spacingMd)).add(
      EdgeInsets.all(panel?.borderWidth ?? data.lineWidth),
    );
    // Two in a line, but for a long one.
    final count = widget.presets.length;
    final lines = math.min(count, 1 + count ~/ 2);
    final gap = _gap(data, style);
    final presets = lines == 0
        ? 0.0
        : lines * (_presetHeight(data) + gap) - gap + data.spacingMd;
    final time = widget.showTime
        ? data.controlHeightSm + 2 * data.spacingMd + _line
        : 0.0;
    return Size(
      panel?.width ?? CalendarMonth.widthOf(data, calendar) + around.horizontal,
      presets + CalendarMonth.heightOf(data, calendar) + time + around.vertical,
    );
  }

  static double _gap(
    RefractionThemeData data,
    RefractionDatePickerStyle? style,
  ) => style?.gap ?? data.spacingSm;

  /// A little lower than a small button.
  static double _presetHeight(RefractionThemeData data) =>
      data.controlHeightSm - data.spacingXs;

  Widget _buildPanel(BuildContext context, RefractionDatePickerStyle? style) {
    final data = RefractionTheme.of(context).data;
    final today = _today;
    final marked = _marked;
    return PickerSurface(
      style: style?.panel,
      padding: EdgeInsets.all(data.spacingMd),
      child: Semantics(
        role: SemanticsRole.dialog,
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: widget.chooseDateLabel,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.presets.isNotEmpty) ...[
              _presets(data, style, today),
              SizedBox(height: data.spacingMd),
            ],
            CalendarMonth(
              key: _days,
              month: _month,
              onMonthChanged: (month) => setState(() => _month = month),
              stateOf: (date) => RefractionCalendarDayState(
                isSelected: DateUtils.isSameDay(marked, date),
                isToday: DateUtils.isSameDay(today, date),
                isOutsideMonth: date.month != _month.month,
                isDisabled: _isOutOfRange(date),
                isRangeStart: false,
                isRangeEnd: false,
                isRangeMiddle: false,
              ),
              onDayPressed: _chooseDay,
              previousMonthLabel: widget.previousMonthLabel,
              nextMonthLabel: widget.nextMonthLabel,
              weekStartsOn: _weekStartsOn,
              style: RefractionComponentStyle.resolve(context, style?.calendar),
            ),
            if (widget.showTime) ...[
              SizedBox(height: data.spacingMd),
              Divider(
                height: _line,
                thickness: _line,
                color:
                    RefractionComponentStyle.resolve(
                      context,
                      style?.panel,
                    )?.borderColor ??
                    data.colors.border,
              ),
              SizedBox(height: data.spacingMd),
              _timeRow(data, style),
            ],
          ],
        ),
      ),
    );
  }

  /// The one of [RefractionDatePicker.weekStartsOn], or the language's, which
  /// counts from Sunday as 0.
  int get _weekStartsOn {
    final first = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    return widget.weekStartsOn ?? (first == 0 ? DateTime.sunday : first);
  }

  Widget _presets(
    RefractionThemeData data,
    RefractionDatePickerStyle? style,
    DateTime today,
  ) {
    final gap = _gap(data, style);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.presetsLabel,
      child: Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final preset in widget.presets)
            RefractionButton(
              variant: RefractionButtonVariant.outline,
              size: RefractionButtonSize.sm,
              style: RefractionButtonStyle(
                height: _presetHeight(data),
                padding: EdgeInsets.symmetric(horizontal: data.spacingSm),
                textStyle: TextStyle(
                  fontSize: data.resolvedTypography.caption.fontSize,
                ),
              ),
              onPressed: _isOutOfRange(preset.resolve(today))
                  ? null
                  : () => _choosePreset(preset),
              child: Text(preset.label),
            ),
        ],
      ),
    );
  }

  Widget _timeRow(RefractionThemeData data, RefractionDatePickerStyle? style) {
    final text = _lookOf(style).textOf(context);
    return Row(
      spacing: data.spacingSm,
      children: [
        Expanded(child: ExcludeSemantics(child: Text(widget.timeLabel))),
        SizedBox(
          width: 96,
          child: FieldFrame(
            focused: _timeFocus.hasFocus,
            disabled: false,
            onTap: _timeFocus.requestFocus,
            stateColor: _isTimeInvalid
                ? style?.invalidColor ?? data.colors.destructiveText
                : null,
            background: style?.background,
            borderColor: style?.borderColor,
            hoverBorderColor: style?.hoverBorderColor,
            focusRingColor: style?.focusRingColor,
            borderWidth: style?.borderWidth,
            borderRadius: style?.borderRadius,
            minHeight: data.controlHeightSm,
            padding: EdgeInsets.symmetric(
              horizontal: data.spacingSm,
              vertical: data.spacingXs,
            ),
            child: Center(
              child: FieldTextSelection(
                child: Semantics(
                  label: widget.timeLabel,
                  validationResult: _isTimeInvalid
                      ? SemanticsValidationResult.invalid
                      : SemanticsValidationResult.none,
                  child: TextField(
                    controller: _time,
                    focusNode: _timeFocus,
                    textAlign: TextAlign.center,
                    autocorrect: false,
                    enableSuggestions: false,
                    style: text,
                    cursorColor: data.colors.primary,
                    decoration:
                        InputDecoration.collapsed(
                          hintText: _dates.timePlaceholder,
                          hintStyle: text.copyWith(
                            color:
                                style?.placeholderColor ??
                                data.colors.placeholder,
                          ),
                        ).copyWith(
                          isDense: true,
                          // As much as the field keeps free for its cursor on the
                          // right, so that the figures stand in the middle.
                          contentPadding: const EdgeInsets.only(left: 3),
                        ),
                    onChanged: _onTimeTyped,
                    onEditingComplete: _closeAndReturn,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The width of the field where there is room for it.
const _width = 280.0;

/// The line between the days and the time.
const _line = 1.0;
