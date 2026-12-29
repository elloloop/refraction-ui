import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../internal/anchored_panel.dart';
import '../internal/clock.dart';
import '../internal/field_text_state.dart';
import '../internal/menu_look.dart';
import '../internal/picker_field.dart';
import '../internal/picker_surface.dart';
import '../internal/time_text.dart';
import '../theme/refraction_component_style.dart';
import '../internal/announce.dart';
import '../theme/refraction_theme.dart';
import 'dropdown_menu.dart';
import 'field.dart';
import '../internal/line_icons.dart';

/// The look of a [RefractionTimePicker], down to the pixel. What a field leaves
/// out comes from the theme's tokens.
class RefractionTimePickerStyle
    extends RefractionComponentStyle<RefractionTimePickerStyle> {
  /// The fill of the field.
  final Color? background;

  /// The fill while the time can only be read. Defaults to [background], and
  /// without one to a muted fill.
  final Color? readOnlyBackground;

  /// The time.
  final Color? foreground;

  /// The hint while the field is empty.
  final Color? placeholderColor;

  /// The hint while the time can only be read. Defaults to [placeholderColor].
  final Color? readOnlyPlaceholderColor;

  /// The clock icon.
  final Color? iconColor;

  /// The outline.
  final Color? borderColor;

  /// The outline under the pointer. Defaults to [borderColor].
  final Color? hoverBorderColor;

  /// The outline, the ring and the words of a refused entry.
  final Color? invalidColor;

  /// The ring around the field that has the focus.
  final Color? focusRingColor;

  /// The outline's width.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The least height. Text that is scaled up may need more.
  final double? height;

  /// The room around time and icon.
  final EdgeInsetsGeometry? padding;

  /// The time and the hint, on top of the theme's body text.
  final TextStyle? textStyle;

  /// The shadows under the field.
  final List<BoxShadow>? shadow;

  /// The words under a field that refused an entry, on top of the theme's
  /// caption. Their color is [invalidColor] by default.
  final TextStyle? messageStyle;

  /// How visible the field is while it is off.
  final double? disabledOpacity;

  /// How long after the start a suggestion is.
  final Color? durationColor;

  /// How high the list may grow before it scrolls. Defaults to 240.
  final double? listHeight;

  /// The list of suggestions, before the theme's menu style.
  final RefractionMenuStyle? menu;

  /// Creates a style. Everything is optional.
  const RefractionTimePickerStyle({
    this.background,
    this.readOnlyBackground,
    this.foreground,
    this.placeholderColor,
    this.readOnlyPlaceholderColor,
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
    this.messageStyle,
    this.disabledOpacity,
    this.durationColor,
    this.listHeight,
    this.menu,
  });

  @override
  RefractionTimePickerStyle merge(RefractionTimePickerStyle? other) {
    if (other == null) return this;
    return RefractionTimePickerStyle(
      background: background ?? other.background,
      readOnlyBackground:
          readOnlyBackground ?? background ?? other.readOnlyBackground,
      foreground: foreground ?? other.foreground,
      placeholderColor: placeholderColor ?? other.placeholderColor,
      readOnlyPlaceholderColor:
          readOnlyPlaceholderColor ??
          placeholderColor ??
          other.readOnlyPlaceholderColor,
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
      messageStyle: other.messageStyle?.merge(messageStyle) ?? messageStyle,
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
      durationColor: durationColor ?? other.durationColor,
      listHeight: listHeight ?? other.listHeight,
      menu: menu?.merge(other.menu) ?? other.menu,
    );
  }
}

/// Why a [RefractionTimePicker] refused what was typed.
enum RefractionTimeInvalidReason {
  /// It is not a time.
  unparseable,

  /// It is a time outside the allowed range.
  outOfRange,
}

/// A time of day, typed or picked from suggestions.
///
/// It reads `930`, `9:30pm` or `21:30` and writes the time back on the reader's
/// 12- or 24-hour clock when Enter is pressed or the field is left. With the
/// list closed Up and Down step the time; Alt+Down, typing or a press open the
/// list, where Up and Down move and Enter picks. Escape puts back the value.
///
/// An entry that is no time stays as it was typed, with a message below it.
/// [value] is then the last good time: keep a form from being saved while
/// [onInvalidChanged] says so.
///
/// ```dart
/// RefractionTimePicker(
///   value: startsAt,
///   onChanged: (time) => setState(() => startsAt = time),
///   semanticLabel: 'Starts at',
/// )
/// ```
///
/// Give [start] for an end time: the suggestions follow it, each with how long
/// it lasts.
///
/// Leave [value] out and the field keeps the time itself, from [initialValue] on.
class RefractionTimePicker extends StatefulWidget {
  /// The chosen time. With null the field keeps the time itself.
  final TimeOfDay? value;

  /// The time at first, of a field without a [value].
  final TimeOfDay? initialValue;

  /// Called with each newly chosen time, and null when the field is cleared.
  /// Without it the field still works and keeps what is chosen.
  final ValueChanged<TimeOfDay?>? onChanged;

  /// Called with the reason when an entry is refused, while [value] stays as it
  /// was, and with null when the field is fine again.
  final ValueChanged<RefractionTimeInvalidReason?>? onInvalidChanged;

  /// Minutes between suggestions and between the steps of Up and Down.
  final int step;

  /// The earliest time allowed.
  final TimeOfDay min;

  /// The latest time allowed.
  final TimeOfDay max;

  /// A time the suggestions follow, such as when a meeting starts.
  final TimeOfDay? start;

  /// Forces the 24-hour or the 12-hour clock. By default the platform's
  /// setting and the locale decide.
  final bool? use24HourClock;

  /// The word for before noon.
  final String amLabel;

  /// The word for after noon.
  final String pmLabel;

  /// How long after [start] a suggestion is, in words. By default such as
  /// `1 h 30 min`.
  final String Function(Duration duration) formatDuration;

  /// How long after [start] a suggestion is, in words.
  @Deprecated('Use formatDuration')
  String Function(Duration duration) get durationFormatter => formatDuration;

  /// The message for a refused entry, in place of the English one.
  final String Function(RefractionTimeInvalidReason reason)? invalidMessage;

  /// The name for a screen reader, when no [RefractionField] around it has one.
  final String semanticLabel;

  /// The name of the list of suggestions.
  final String listLabel;

  /// Shown while the field is empty.
  final String? placeholder;

  /// Turns the field off.
  final bool enabled;

  /// Whether the time can be read and copied, but not changed.
  final bool readOnly;

  /// Marks the time as wrong, for a check of your own. An entry that the field
  /// refuses marks itself.
  final bool invalid;

  /// The focus of the text field.
  final FocusNode? focusNode;

  /// The look of this one picker, before the theme's own time picker style.
  final RefractionTimePickerStyle? style;

  /// Whether the field takes the focus when it first shows. The list stays
  /// shut until it is asked for.
  final bool autofocus;

  /// Creates a time picker.
  const RefractionTimePicker({
    super.key,
    this.value,
    this.initialValue,
    this.onChanged,
    this.onInvalidChanged,
    this.step = 15,
    this.min = const TimeOfDay(hour: 0, minute: 0),
    this.max = const TimeOfDay(hour: 23, minute: 59),
    this.start,
    this.use24HourClock,
    this.amLabel = 'AM',
    this.pmLabel = 'PM',
    String Function(Duration duration)? formatDuration,
    @Deprecated('Use formatDuration')
    String Function(Duration duration)? durationFormatter,
    this.invalidMessage,
    this.semanticLabel = 'Time',
    this.listLabel = 'Suggested times',
    this.placeholder,
    this.enabled = true,
    this.readOnly = false,
    this.invalid = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
  }) : assert(step > 0, 'step must be more than 0'),
       formatDuration = formatDuration ?? durationFormatter ?? _inWords;

  @override
  State<RefractionTimePicker> createState() => _RefractionTimePickerState();
}

const _inWords = formatDuration;

/// The least width of the list, that of every menu.
const _listWidth = 160.0;

int? _minutes(TimeOfDay? time) =>
    time == null ? null : time.hour * 60 + time.minute;

TimeOfDay _timeOfDay(int minutes) =>
    TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);

class _RefractionTimePickerState extends State<RefractionTimePicker>
    with
        FieldTextState<RefractionTimePicker>,
        PickerFieldState<
          RefractionTimePicker,
          TimeOfDay,
          RefractionTimeInvalidReason
        > {
  final _scroll = ScrollController();
  bool _use24Hour = true;

  /// The suggestion that Enter takes, or -1 for what is typed.
  int _active = -1;
  double _rowExtent = 0;
  EdgeInsets _room = EdgeInsets.zero;

  int get _min => _minutes(widget.min)!;

  int get _max => _minutes(widget.max)!;

  List<int> get _times => suggestTimes(
    step: widget.step,
    min: _min,
    max: _max,
    start: _minutes(widget.start),
  );

  String _format(int minutes) => formatTime(
    minutes,
    use24Hour: _use24Hour,
    am: widget.amLabel,
    pm: widget.pmLabel,
  );

  int? _parse(String text) =>
      parseTime(text, am: widget.amLabel, pm: widget.pmLabel);

  @override
  FocusNode? givenFocusNode(RefractionTimePicker widget) => widget.focusNode;

  @override
  TimeOfDay? givenValue(RefractionTimePicker widget) => widget.value;

  @override
  TimeOfDay? get initialValue => widget.initialValue;

  @override
  bool get canChange => widget.enabled && !widget.readOnly;

  @override
  void readForm() =>
      _use24Hour = widget.use24HourClock ?? uses24HourClock(context);

  @override
  String write(TimeOfDay value) => _format(_minutes(value)!);

  @override
  void tellValue(TimeOfDay? value) => widget.onChanged?.call(value);

  @override
  void tellInvalid(RefractionTimeInvalidReason? reason) =>
      widget.onInvalidChanged?.call(reason);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  // ─── The list ────────────────────────────────────────────────────────────

  void _reveal(int index, {bool centered = false}) {
    // Once the list has been laid out.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      revealRow(_scroll, index, _rowExtent, padding: _room, centered: centered);
    });
  }

  void _show() {
    final times = _times;
    if (!canChange || panel.isShowing || times.isEmpty) return;
    final value = _minutes(this.value);
    setState(() {
      _active = value == null ? -1 : times.indexOf(value);
      panel.show();
    });
    // It opens around the time it starts from.
    _reveal(_active >= 0 ? _active : nearestTime(times, value), centered: true);
  }

  @override
  void close() {
    _active = -1;
    super.close();
  }

  // ─── The time ────────────────────────────────────────────────────────────

  void _choose(int minutes) => choose(_timeOfDay(minutes));

  /// Takes what was typed, or says why it cannot.
  void _commitText() {
    if (!canChange) return;
    final text = controller.text.trim();
    // Untouched text is the value, whatever the range now says about it.
    if (text == shown && invalid == null) return;
    final minutes = _parse(text);
    if (text.isEmpty) {
      choose(null);
    } else if (minutes == null) {
      setInvalid(RefractionTimeInvalidReason.unparseable);
    } else if (minutes < _min || minutes > _max) {
      setInvalid(RefractionTimeInvalidReason.outOfRange);
    } else {
      _choose(minutes);
    }
  }

  void _commitActive() {
    final times = _times;
    if (panel.isShowing && _active >= 0 && _active < times.length) {
      _choose(times[_active]);
    } else {
      _commitText();
    }
    close();
  }

  void _commitAndClose() {
    _commitText();
    close();
  }

  void _step(int direction) {
    final typed = _parse(controller.text);
    _choose(
      stepTime(
        typed != null && typed >= _min && typed <= _max
            ? typed
            : _minutes(value),
        direction,
        step: widget.step,
        origin: _minutes(widget.start) ?? 0,
        min: _min,
        max: _max,
      ),
    );
  }

  void _onTyped(String text) {
    _show();
    setInvalid(null);
    setState(() {
      // Only an exact match is marked, so that Enter after "10:07" takes 10:07
      // and not the suggestion beside it.
      final typed = _parse(text);
      _active = typed == null ? -1 : _times.indexOf(typed);
    });
    _reveal(_active);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent ||
        !canChange ||
        controller.value.composing.isValid) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final keyboard = HardwareKeyboard.instance;
    final down = key == LogicalKeyboardKey.arrowDown;
    if (down || key == LogicalKeyboardKey.arrowUp) {
      // These move or select in the text.
      if (keyboard.isShiftPressed ||
          keyboard.isControlPressed ||
          keyboard.isMetaPressed) {
        return KeyEventResult.ignored;
      }
      if (keyboard.isAltPressed) {
        down ? _show() : close();
      } else if (panel.isShowing) {
        final last = _times.length - 1;
        final next = _active < 0
            ? (down ? 0 : last)
            : (_active + (down ? 1 : -1)).clamp(0, last);
        setState(() => _active = next);
        revealRow(_scroll, next, _rowExtent, padding: _room);
        // The focus stays in the field, so the row is not said by itself.
        announce(
          context,
          [_format(_times[next]), ?_duration(_times[next])].join(' '),
        );
      } else {
        // Down is earlier and Up later, as in a number field.
        _step(down ? -1 : 1);
      }
    } else if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      // An Enter with nothing to take is for the form around the field.
      if (!panel.isShowing && controller.text == shown) {
        return KeyEventResult.ignored;
      }
      _commitActive();
    } else if (key == LogicalKeyboardKey.escape &&
        (panel.isShowing || invalid != null || controller.text != shown)) {
      revert();
      close();
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  /// How long after [RefractionTimePicker.start] that is, as a row says it.
  String? _duration(int time) {
    final start = _minutes(widget.start);
    if (start == null) return null;
    return '(${widget.formatDuration(Duration(minutes: time - start))})';
  }

  String _message(RefractionTimeInvalidReason reason) {
    if (widget.invalidMessage case final words?) return words(reason);
    return switch (reason) {
      RefractionTimeInvalidReason.unparseable =>
        'Enter a time like ${_format(9 * 60 + 30)}.',
      RefractionTimeInvalidReason.outOfRange =>
        'Choose a time between ${_format(_min)} and ${_format(_max)}.',
    };
  }

  // ─── The look ────────────────────────────────────────────────────────────

  Widget _row(
    BuildContext context,
    List<int> times,
    int index,
    Color? durationColor,
  ) {
    final time = times[index];
    final selected = time == _minutes(value);
    final active = index == _active;
    final duration = _duration(time);

    return MouseRegion(
      onHover: (_) {
        if (!active) setState(() => _active = index);
      },
      child: MergeSemantics(
        child: Semantics(
          button: true,
          selected: selected,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              _choose(time);
              close();
              focusNode.requestFocus();
            },
            child: MenuRow(
              active: active,
              trailing: selected
                  ? const ExcludeSemantics(
                      child: RefractionIcon(RefractionIcons.check),
                    )
                  : null,
              // Each is a run of its own, so that right-to-left text does not
              // mix the two.
              child: Row(
                spacing: context.refractionTheme.spacingXs,
                children: [
                  Flexible(
                    child: Text(
                      _format(time),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: selected ? FontWeight.w500 : null,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  if (duration != null)
                    Flexible(
                      child: Text(
                        duration,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w400,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          color: active
                              ? null
                              : durationColor ??
                                    context
                                        .refractionTheme
                                        .colors
                                        .mutedForeground,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPanel(BuildContext context, RefractionTimePickerStyle? style) {
    final times = _times;
    return MenuStyleScope(
      style: style?.menu,
      child: Builder(
        builder: (context) {
          final look = MenuLook.of(context);
          final text = look.itemTextStyle;
          _room = look.padding;
          _rowExtent = math.max(
            look.itemHeight,
            MediaQuery.textScalerOf(context).scale(text.fontSize ?? 14) *
                    (text.height ?? 1.5) +
                look.itemPadding.vertical,
          );
          return Semantics(
            container: true,
            explicitChildNodes: true,
            label: widget.listLabel,
            child: PickerListSurface(
              child: ListView.builder(
                controller: _scroll,
                shrinkWrap: true,
                padding: _room,
                itemExtent: _rowExtent,
                itemCount: times.length,
                itemBuilder: (context, index) =>
                    _row(context, times, index, style?.durationColor),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.refractionTheme.colors;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final reason = invalid;
    return PickerField(
      panel: panel,
      panelMinWidth: _listWidth,
      panelHeight: style?.listHeight ?? 240,
      panelBuilder: (context) => _buildPanel(context, style),
      controller: controller,
      focusNode: focusNode,
      onKey: _onKey,
      onTap: () {
        focusNode.requestFocus();
        _show();
      },
      onChanged: _onTyped,
      onSubmit: _commitActive,
      onLeave: _commitAndClose,
      onPressOutside: _commitAndClose,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      invalid: widget.invalid || reason != null,
      label: widget.semanticLabel,
      placeholder: widget.placeholder,
      message: reason == null ? '' : _message(reason),
      trailing: RefractionIcon(
        RefractionIcons.clock,
        size: 16,
        color: style?.iconColor ?? colors.mutedForeground,
      ),
      look: PickerFieldLook(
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
      ),
    );
  }
}
