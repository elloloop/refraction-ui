import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../internal/anchored_panel.dart';
import '../internal/calendar_month.dart';
import '../internal/field_frame.dart';
import '../internal/field_status.dart';
import '../internal/field_text.dart';
import '../internal/focus_ring.dart';
import '../internal/picker_surface.dart';
import '../internal/pressable.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'calendar.dart';
import 'field.dart';
import 'popover.dart';

/// The look of a [RefractionDatePicker], down to the pixel. What a field leaves
/// out comes from the theme's tokens.
class RefractionDatePickerStyle
    extends RefractionComponentStyle<RefractionDatePickerStyle> {
  /// The fill of the field.
  final Color? background;

  /// The date.
  final Color? foreground;

  /// The words shown while there is no date.
  final Color? placeholderColor;

  /// The calendar icon.
  final Color? iconColor;

  /// The outline.
  final Color? borderColor;

  /// The outline under the pointer. Defaults to [borderColor].
  final Color? hoverBorderColor;

  /// The outline and ring of an invalid field.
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

  /// The date, over the theme's body text.
  final TextStyle? textStyle;

  /// The shadows under the field.
  final List<BoxShadow>? shadow;

  /// The surface the calendar opens on, before the theme's popover style.
  final RefractionPopoverStyle? panel;

  /// The calendar, before the theme's calendar style.
  final RefractionCalendarStyle? calendar;

  /// Creates a style. Everything is optional.
  const RefractionDatePickerStyle({
    this.background,
    this.foreground,
    this.placeholderColor,
    this.iconColor,
    this.borderColor,
    this.hoverBorderColor,
    this.invalidColor,
    this.focusRingColor,
    this.borderWidth,
    this.borderRadius,
    this.height,
    this.padding,
    this.textStyle,
    this.shadow,
    this.panel,
    this.calendar,
  });

  @override
  RefractionDatePickerStyle merge(RefractionDatePickerStyle? other) {
    if (other == null) return this;
    return RefractionDatePickerStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      placeholderColor: placeholderColor ?? other.placeholderColor,
      iconColor: iconColor ?? other.iconColor,
      borderColor: borderColor ?? other.borderColor,
      hoverBorderColor:
          hoverBorderColor ?? borderColor ?? other.hoverBorderColor,
      invalidColor: invalidColor ?? other.invalidColor,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      height: height ?? other.height,
      padding: padding ?? other.padding,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      shadow: shadow ?? other.shadow,
      panel: panel?.merge(other.panel) ?? other.panel,
      calendar: calendar?.merge(other.calendar) ?? other.calendar,
    );
  }
}

/// A field that shows a date and opens a calendar to choose it from, with the
/// time below it when [showTime] is set.
///
/// A press, Enter or Space opens and closes the calendar. The arrow keys move
/// between its days; Escape or a press anywhere else closes it.
///
/// ```dart
/// RefractionDatePicker(
///   value: due,
///   onChanged: (date) => setState(() => due = date),
/// )
/// ```
class RefractionDatePicker extends StatefulWidget {
  /// The currently selected date.
  final DateTime? value;

  /// Called when a date is selected or time is changed.
  final ValueChanged<DateTime>? onChanged;

  /// The minimum allowed date.
  final DateTime? minDate;

  /// The maximum allowed date.
  final DateTime? maxDate;

  /// Whether to show time inputs below the calendar grid.
  final bool showTime;

  /// The day marked as today, and in the month shown first when there is no
  /// [value]. By default the clock's.
  final DateTime? today;

  /// The first day of a week, [DateTime.monday] to [DateTime.sunday].
  final int weekStartsOn;

  /// The format string used for the display value.
  /// Supports `YYYY`, `MM`, `DD`, `HH`, `mm`.
  final String format;

  /// Writes the display value in place of [format], such as "18 juin 2026" in
  /// the reader's own language. It gets the [value] with its time.
  final String Function(DateTime date)? formatDate;

  /// The placeholder text when no date is selected.
  final String placeholder;

  /// Whether the date is wrong, such as one that is missing: the outline says so,
  /// and so does a screen reader. It is also while the [RefractionField] around it
  /// has an error.
  final bool invalid;

  /// The focus of the field, to move it there from outside.
  final FocusNode? focusNode;

  /// The look of this one picker, before the theme's own date picker style.
  final RefractionDatePickerStyle? style;

  /// Creates a date picker.
  const RefractionDatePicker({
    super.key,
    this.value,
    this.onChanged,
    this.minDate,
    this.maxDate,
    this.showTime = false,
    this.today,
    this.weekStartsOn = DateTime.sunday,
    this.format = 'YYYY-MM-DD',
    this.formatDate,
    this.placeholder = 'Select date...',
    this.invalid = false,
    this.focusNode,
    this.style,
  }) : assert(weekStartsOn >= 1 && weekStartsOn <= 7, 'weekStartsOn is 1 to 7');

  @override
  State<RefractionDatePicker> createState() => _RefractionDatePickerState();
}

class _RefractionDatePickerState extends State<RefractionDatePicker> {
  final _panel = OverlayPortalController();
  FocusNode? _ownField;

  FocusNode get _field =>
      widget.focusNode ??
      (_ownField ??= FocusNode(debugLabel: 'RefractionDatePicker'));

  String get _displayValue {
    final value = widget.value;
    if (value == null) return widget.placeholder;
    if (widget.formatDate case final write?) return write(value);
    final format = widget.showTime && widget.format == 'YYYY-MM-DD'
        ? 'YYYY-MM-DD HH:mm'
        : widget.format;
    final date = format
        .replaceAll('YYYY', '${value.year}')
        .replaceAll('MM', _twoDigits(value.month))
        .replaceAll('DD', _twoDigits(value.day));
    return widget.showTime
        ? date
              .replaceAll('HH', _twoDigits(value.hour))
              .replaceAll('mm', _twoDigits(value.minute))
        : date;
  }

  @override
  void dispose() {
    _ownField?.dispose();
    super.dispose();
  }

  void _toggle() =>
      _panel.isShowing ? _closeAndReturn() : setState(_panel.show);

  void _close() {
    if (_panel.isShowing) setState(_panel.hide);
  }

  /// Closes it, with the focus back on the field.
  void _closeAndReturn() {
    if (!_panel.isShowing) return;
    _close();
    _field.requestFocus();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (!_panel.isShowing ||
        event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    _closeAndReturn();
    return KeyEventResult.handled;
  }

  void _select(DateTime date) {
    widget.onChanged?.call(date);
    if (!widget.showTime) _closeAndReturn();
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final panel = _panelSize(context, style, showTime: widget.showTime);
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: _onKey,
      // The Tab key went on to something else.
      onFocusChange: (inside) {
        if (!inside) _close();
      },
      child: TapRegion(
        groupId: this,
        onTapOutside: (_) => _closeAndReturn(),
        child: AnchoredPanel(
          controller: _panel,
          width: panel.width,
          maxHeight: panel.height,
          panelBuilder: (context) => TapRegion(
            groupId: this,
            child: _DatePickerPanel(
              value: widget.value,
              onSelect: _select,
              minDate: widget.minDate,
              maxDate: widget.maxDate,
              showTime: widget.showTime,
              today: widget.today,
              weekStartsOn: widget.weekStartsOn,
              style: style,
            ),
          ),
          child: RefractionFieldControl(
            invalid: widget.invalid,
            child: MergeSemantics(
              child: Semantics(
                expanded: _panel.isShowing,
                child: Pressable(
                  focusNode: _field,
                  onPressed: _toggle,
                  builder: (context, hovered, focused) => _trigger(
                    data,
                    style,
                    hovered: hovered,
                    ringed: focused || _panel.isShowing,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _trigger(
    RefractionThemeData data,
    RefractionDatePickerStyle? style, {
    required bool hovered,
    required bool ringed,
  }) {
    final colors = data.colors;
    final radius = style?.borderRadius ?? BorderRadius.circular(data.radiusSm);
    final stateColor = widget.invalid || FieldStatus.invalidOf(context)
        ? style?.invalidColor ?? colors.destructiveText
        : null;
    return AnimatedContainer(
      duration: motionOf(context),
      curve: data.motionCurve,
      constraints: BoxConstraints(
        minHeight: style?.height ?? data.controlHeightMd,
      ),
      padding:
          style?.padding ??
          EdgeInsets.symmetric(
            horizontal: data.spacingMd,
            vertical: data.spacingXs,
          ),
      decoration: BoxDecoration(
        color: style?.background ?? colors.background,
        borderRadius: radius,
        border: Border.all(
          color:
              stateColor ??
              (hovered
                  ? style?.hoverBorderColor ??
                        style?.borderColor ??
                        colors.foreground.withValues(alpha: 0.25)
                  : style?.borderColor ?? colors.input),
          width: style?.borderWidth ?? data.borderWidth,
        ),
        boxShadow: style?.shadow,
      ),
      // Over the outline, so nothing moves.
      foregroundDecoration: focusRing(
        shown: ringed,
        color: stateColor ?? style?.focusRingColor ?? colors.ring,
        width: data.focusRingWidth,
        borderRadius: radius,
        gap: -data.focusRingWidth,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: data.spacingSm,
        children: [
          Flexible(
            child: Text(
              _displayValue,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: data.resolvedTypography.body
                  .copyWith(fontFeatures: const [FontFeature.tabularFigures()])
                  .merge(style?.textStyle)
                  .copyWith(
                    color: widget.value == null
                        ? style?.placeholderColor ?? colors.placeholder
                        : style?.foreground ?? colors.foreground,
                  ),
            ),
          ),
          Icon(
            Icons.calendar_today,
            size: 16,
            color: style?.iconColor ?? colors.mutedForeground,
          ),
        ],
      ),
    );
  }
}

String _twoDigits(int number) => '$number'.padLeft(2, '0');

/// How much room the calendar and what is around it take.
Size _panelSize(
  BuildContext context,
  RefractionDatePickerStyle? style, {
  required bool showTime,
}) {
  final data = RefractionTheme.of(context).data;
  final calendar = RefractionComponentStyle.resolve(context, style?.calendar);
  final panel = RefractionComponentStyle.resolve(context, style?.panel);
  final day =
      (calendar?.daySize ?? data.controlHeightMd) +
      (calendar?.dayGap ?? data.spacingXs);
  final around = (panel?.padding ?? EdgeInsets.all(data.spacingMd)).add(
    EdgeInsets.all(panel?.borderWidth ?? math.max(1, data.borderWidth)),
  );
  // The month, the weekdays, six weeks and the time.
  final rows = 7 * day + data.controlHeightSm + data.spacingSm;
  final time = showTime ? data.controlHeightSm + 2 * data.spacingMd : 0;
  return Size(
    panel?.width ?? 7 * day + around.horizontal,
    rows + time + around.vertical,
  );
}

/// The calendar, and the time below it.
class _DatePickerPanel extends StatefulWidget {
  final DateTime? value;
  final ValueChanged<DateTime> onSelect;
  final DateTime? minDate;
  final DateTime? maxDate;
  final bool showTime;
  final DateTime? today;
  final int weekStartsOn;
  final RefractionDatePickerStyle? style;

  const _DatePickerPanel({
    required this.value,
    required this.onSelect,
    required this.minDate,
    required this.maxDate,
    required this.showTime,
    required this.today,
    required this.weekStartsOn,
    required this.style,
  });

  @override
  State<_DatePickerPanel> createState() => _DatePickerPanelState();
}

class _DatePickerPanelState extends State<_DatePickerPanel> {
  final _now = DateTime.now();
  late DateTime _month = widget.value ?? _today;
  late final _hours = TextEditingController(
    text: _twoDigits(widget.value?.hour ?? 0),
  );
  late final _minutes = TextEditingController(
    text: _twoDigits(widget.value?.minute ?? 0),
  );

  @override
  void didUpdateWidget(_DatePickerPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final value = widget.value;
    if (value == null || value == oldWidget.value) return;
    // Not while the same number is being typed: "9" would turn into "09".
    if (int.tryParse(_hours.text) != value.hour) {
      _hours.text = _twoDigits(value.hour);
    }
    if (int.tryParse(_minutes.text) != value.minute) {
      _minutes.text = _twoDigits(value.minute);
    }
  }

  @override
  void dispose() {
    _hours.dispose();
    _minutes.dispose();
    super.dispose();
  }

  DateTime get _today => dayOf(widget.today ?? _now);

  RefractionCalendarDayState _stateOf(DateTime date) =>
      RefractionCalendarDayState(
        isSelected: widget.value != null && dayOf(widget.value!) == date,
        isToday: _today == date,
        isOutsideMonth: date.month != _month.month,
        isDisabled: isOutOfRange(date, widget.minDate, widget.maxDate),
        isRangeStart: false,
        isRangeEnd: false,
        isRangeMiddle: false,
      );

  /// [date] at the time that is set, or that is typed below.
  void _selectDay(DateTime date) => widget.onSelect(
    DateTime(
      date.year,
      date.month,
      date.day,
      widget.value?.hour ?? _typed(_hours, 0, max: 23),
      widget.value?.minute ?? _typed(_minutes, 0, max: 59),
    ),
  );

  int _typed(TextEditingController part, int otherwise, {required int max}) =>
      (int.tryParse(part.text) ?? otherwise).clamp(0, max);

  void _selectTime(String _) {
    final value = widget.value;
    if (value == null) return;
    widget.onSelect(
      DateTime(
        value.year,
        value.month,
        value.day,
        _typed(_hours, value.hour, max: 23),
        _typed(_minutes, value.minute, max: 59),
      ),
    );
  }

  /// Writes a [part] that is left as it was [taken]: one that is empty or too
  /// large does not go on saying so.
  void _settle(TextEditingController part, int? taken, {required int max}) {
    final text = _twoDigits(_typed(part, taken ?? 0, max: max));
    if (part.text != text) part.text = text;
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final muted = data.resolvedTypography.body.copyWith(
      color: data.colors.mutedForeground,
    );
    final words = Localizations.of<MaterialLocalizations>(
      context,
      MaterialLocalizations,
    );
    return PickerSurface(
      style: widget.style?.panel,
      padding: EdgeInsets.all(data.spacingMd),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CalendarMonth(
            autofocus: true,
            month: _month,
            onMonthChanged: (month) => setState(() => _month = month),
            stateOf: _stateOf,
            onDayPressed: _selectDay,
            weekStartsOn: widget.weekStartsOn,
            style: RefractionComponentStyle.resolve(
              context,
              widget.style?.calendar,
            ),
          ),
          if (widget.showTime) ...[
            SizedBox(height: data.spacingSm),
            Divider(height: 1, thickness: 1, color: data.colors.border),
            SizedBox(height: data.spacingMd),
            Row(
              spacing: data.spacingSm,
              children: [
                Expanded(child: Text('Time', style: muted)),
                _TimePart(
                  label: words?.timePickerHourLabel ?? 'Hour',
                  controller: _hours,
                  onChanged: _selectTime,
                  onLeft: () => _settle(_hours, widget.value?.hour, max: 23),
                  style: widget.style,
                ),
                Text(':', style: muted),
                _TimePart(
                  label: words?.timePickerMinuteLabel ?? 'Minute',
                  controller: _minutes,
                  onChanged: _selectTime,
                  onLeft: () =>
                      _settle(_minutes, widget.value?.minute, max: 59),
                  style: widget.style,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Two digits of the time, in a small field.
class _TimePart extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onLeft;
  final RefractionDatePickerStyle? style;

  const _TimePart({
    required this.label,
    required this.controller,
    required this.onChanged,
    required this.onLeft,
    required this.style,
  });

  @override
  State<_TimePart> createState() => _TimePartState();
}

class _TimePartState extends State<_TimePart> {
  late final _focus = FocusNode()..addListener(_onFocus);

  void _onFocus() {
    final text = widget.controller;
    if (_focus.hasFocus) {
      // Typing replaces what is there.
      text.selection = TextSelection(
        baseOffset: 0,
        extentOffset: text.text.length,
      );
    } else {
      widget.onLeft();
    }
    setState(() {});
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final style = widget.style;
    final text = fieldText(
      data.resolvedTypography.body
          .copyWith(fontFeatures: const [FontFeature.tabularFigures()])
          .merge(style?.textStyle)
          .copyWith(color: style?.foreground ?? data.colors.foreground),
    );
    return SizedBox(
      width: 48,
      child: FieldFrame(
        focused: _focus.hasFocus,
        disabled: false,
        onTap: _focus.requestFocus,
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
          child: Semantics(
            label: widget.label,
            child: TextField(
              controller: widget.controller,
              focusNode: _focus,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(2),
              ],
              onChanged: widget.onChanged,
              style: text,
              cursorColor: data.colors.primary,
              decoration: const InputDecoration.collapsed(hintText: null).copyWith(
                isDense: true,
                // As much as the field keeps free for its cursor on the right,
                // so that the figures stand in the middle.
                contentPadding: const EdgeInsets.only(left: 3),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
