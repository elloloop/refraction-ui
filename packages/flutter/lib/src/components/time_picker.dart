import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../internal/anchored_panel.dart';
import '../internal/field_frame.dart';
import '../internal/field_status.dart';
import '../internal/field_text.dart';
import '../internal/menu_look.dart';
import '../internal/picker_surface.dart';
import '../internal/time_text.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'dropdown_menu.dart';
import 'field.dart';

/// The look of a [RefractionTimePicker], down to the pixel. What a field leaves
/// out comes from the theme's tokens.
class RefractionTimePickerStyle
    extends RefractionComponentStyle<RefractionTimePickerStyle> {
  /// The fill of the field.
  final Color? background;

  /// The time.
  final Color? foreground;

  /// The hint while the field is empty.
  final Color? placeholderColor;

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
  /// caption. Their color is [invalidColor].
  final TextStyle? messageStyle;

  /// How high the list may grow before it scrolls. Defaults to 240.
  final double? listHeight;

  /// The list of suggestions, before the theme's menu style.
  final RefractionMenuStyle? menu;

  /// Creates a style. Everything is optional.
  const RefractionTimePickerStyle({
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
    this.messageStyle,
    this.listHeight,
    this.menu,
  });

  @override
  RefractionTimePickerStyle merge(RefractionTimePickerStyle? other) {
    if (other == null) return this;
    return RefractionTimePickerStyle(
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
      messageStyle: other.messageStyle?.merge(messageStyle) ?? messageStyle,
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
class RefractionTimePicker extends StatefulWidget {
  /// The chosen time; null is empty.
  final TimeOfDay? value;

  /// Called with each newly chosen time, and null when the field is cleared.
  /// Without it the field cannot be edited.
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

  /// How long after [start] a suggestion is, in words.
  final String Function(Duration duration) durationFormatter;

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

  /// The focus of the text field.
  final FocusNode? focusNode;

  /// The look of this one picker, before the theme's own time picker style.
  final RefractionTimePickerStyle? style;

  /// Creates a time picker.
  const RefractionTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.onInvalidChanged,
    this.step = 15,
    this.min = const TimeOfDay(hour: 0, minute: 0),
    this.max = const TimeOfDay(hour: 23, minute: 59),
    this.start,
    this.use24HourClock,
    this.amLabel = 'AM',
    this.pmLabel = 'PM',
    this.durationFormatter = formatDuration,
    this.invalidMessage,
    this.semanticLabel = 'Time',
    this.listLabel = 'Suggested times',
    this.placeholder,
    this.enabled = true,
    this.focusNode,
    this.style,
  }) : assert(step > 0, 'step must be more than 0');

  @override
  State<RefractionTimePicker> createState() => _RefractionTimePickerState();
}

int? _minutes(TimeOfDay? time) =>
    time == null ? null : time.hour * 60 + time.minute;

TimeOfDay _timeOfDay(int minutes) =>
    TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);

class _RefractionTimePickerState extends State<RefractionTimePicker> {
  final _panel = OverlayPortalController();
  final _scroll = ScrollController();
  final _text = TextEditingController();
  FocusNode? _ownFocus;
  bool _use24Hour = true;

  /// What the field showed for the value, to tell when to write it again.
  String? _shown;
  int _active = -1;
  RefractionTimeInvalidReason? _invalid;
  double _rowExtent = 0;
  EdgeInsets _room = EdgeInsets.zero;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  bool get _open => _panel.isShowing;

  bool get _editable => widget.enabled && widget.onChanged != null;

  int get _min => _minutes(widget.min)!;

  int get _max => _minutes(widget.max)!;

  List<int> get _times => suggestTimes(
    step: widget.step,
    min: _min,
    max: _max,
    start: _minutes(widget.start),
  );

  String _format(int? minutes) => minutes == null
      ? ''
      : formatTime(
          minutes,
          use24Hour: _use24Hour,
          am: widget.amLabel,
          pm: widget.pmLabel,
        );

  int? _parse(String text) =>
      parseTime(text, am: widget.amLabel, pm: widget.pmLabel);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _readClock();
    _showValue();
  }

  @override
  void didUpdateWidget(RefractionTimePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    _readClock();
    _showValue(changed: oldWidget.value != widget.value);
    // Hiding marks the overlay for a rebuild, which cannot be done here.
    if (!_editable && _open) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _close();
      });
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    _text.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  void _readClock() {
    _use24Hour =
        widget.use24HourClock ??
        (MediaQuery.alwaysUse24HourFormatOf(context) ||
            hourFormat(
                  of: MaterialLocalizations.of(context).timeOfDayFormat(),
                ) !=
                HourFormat.h);
  }

  void _write(String text) {
    _text.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _showValue({bool changed = false}) {
    final shown = _format(_minutes(widget.value));
    if (!changed && shown == _shown) return;
    _shown = shown;
    _write(shown);
    if (_invalid == null) return;
    _invalid = null;
    // The app may be building right now.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _invalid == null) widget.onInvalidChanged?.call(null);
    });
  }

  void _setInvalid(RefractionTimeInvalidReason? reason) {
    if (reason == _invalid) return;
    setState(() => _invalid = reason);
    widget.onInvalidChanged?.call(reason);
  }

  void _reveal(int index) {
    // Once the list has been laid out.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) revealRow(_scroll, index, _rowExtent, padding: _room);
    });
  }

  void _show() {
    final times = _times;
    if (!_editable || _open || times.isEmpty) return;
    final value = _minutes(widget.value);
    setState(() {
      _active = value == null ? -1 : times.indexOf(value);
      _panel.show();
    });
    _reveal(_active >= 0 ? _active : nearestTime(times, value));
  }

  void _close() {
    if (!_open) return;
    setState(() {
      _active = -1;
      _panel.hide();
    });
  }

  void _choose(int? minutes) {
    if (minutes != _minutes(widget.value)) {
      widget.onChanged!(minutes == null ? null : _timeOfDay(minutes));
    }
    _write(_format(minutes));
    _setInvalid(null);
  }

  /// Takes what was typed, or says why it cannot.
  void _commitText() {
    if (!_editable) return;
    final text = _text.text.trim();
    // Untouched text is the value, whatever the range now says about it.
    if (text == _shown && _invalid == null) return;
    final minutes = _parse(text);
    final reason = text.isEmpty
        ? null
        : minutes == null
        ? RefractionTimeInvalidReason.unparseable
        : minutes < _min || minutes > _max
        ? RefractionTimeInvalidReason.outOfRange
        : null;
    if (reason != null) {
      _setInvalid(reason);
    } else {
      _choose(minutes);
    }
  }

  void _step(int direction) {
    final typed = _parse(_text.text);
    _choose(
      stepTime(
        typed != null && typed >= _min && typed <= _max
            ? typed
            : _minutes(widget.value),
        direction,
        step: widget.step,
        origin: _minutes(widget.start) ?? 0,
        min: _min,
        max: _max,
      ),
    );
  }

  void _commitActive() {
    final times = _times;
    if (_open && _active >= 0 && _active < times.length) {
      _choose(times[_active]);
    } else {
      _commitText();
    }
    _close();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || !_editable || _text.value.composing.isValid) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final alt = HardwareKeyboard.instance.isAltPressed;
    final down = key == LogicalKeyboardKey.arrowDown;
    if (down || key == LogicalKeyboardKey.arrowUp) {
      final keyboard = HardwareKeyboard.instance;
      // These move or select in the text.
      if (keyboard.isShiftPressed ||
          keyboard.isControlPressed ||
          keyboard.isMetaPressed) {
        return KeyEventResult.ignored;
      }
      if (alt) {
        down ? _show() : _close();
      } else if (_open) {
        final last = _times.length - 1;
        final next = _active < 0
            ? (down ? 0 : last)
            : (_active + (down ? 1 : -1)).clamp(0, last);
        setState(() => _active = next);
        revealRow(_scroll, next, _rowExtent, padding: _room);
      } else {
        // Down is earlier and Up later, as in a number field.
        _step(down ? -1 : 1);
      }
    } else if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      // An Enter with nothing to take is for the form around the field.
      if (!_open && _text.text == _shown) return KeyEventResult.ignored;
      _commitActive();
    } else if (key == LogicalKeyboardKey.escape &&
        (_open || _invalid != null || _text.text != _shown)) {
      _write(_shown!);
      _setInvalid(null);
      _close();
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  String _message(RefractionTimeInvalidReason reason) {
    final custom = widget.invalidMessage;
    if (custom != null) return custom(reason);
    return switch (reason) {
      RefractionTimeInvalidReason.unparseable =>
        'Enter a time like ${_format(9 * 60 + 30)}.',
      RefractionTimeInvalidReason.outOfRange =>
        'Choose a time between ${_format(_min)} and ${_format(_max)}.',
    };
  }

  Widget _row(BuildContext context, List<int> times, int index) {
    final time = times[index];
    final selected = time == _minutes(widget.value);
    final active = index == _active;
    final start = _minutes(widget.start);
    final duration = start == null
        ? null
        : widget.durationFormatter(Duration(minutes: time - start));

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
              _close();
              _focus.requestFocus();
            },
            child: MenuRow(
              active: active,
              trailing: selected
                  ? const ExcludeSemantics(child: Icon(Icons.check))
                  : null,
              child: Text.rich(
                TextSpan(
                  text: _format(time),
                  style: TextStyle(
                    fontWeight: selected ? FontWeight.w500 : null,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                  children: [
                    if (duration != null)
                      TextSpan(
                        text: ' ($duration)',
                        style: TextStyle(
                          fontWeight: FontWeight.w400,
                          color: active
                              ? null
                              : context.refractionTheme.colors.mutedForeground,
                        ),
                      ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPanel(BuildContext context, RefractionTimePickerStyle? style) {
    final times = _times;
    return TextFieldTapRegion(
      child: TapRegion(
        groupId: this,
        child: MenuStyleScope(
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
                        _row(context, times, index),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _field(RefractionTimePickerStyle? style) {
    final data = context.refractionTheme;
    final colors = data.colors;
    final text = fieldText(
      data.resolvedTypography.body
          .copyWith(fontFeatures: const [FontFeature.tabularFigures()])
          .merge(style?.textStyle),
    );
    final invalid = _invalid != null || FieldStatus.invalidOf(context);
    return ListenableBuilder(
      listenable: _focus,
      builder: (context, child) => FieldFrame(
        focused: _focus.hasFocus,
        disabled: !widget.enabled,
        onTap: () {
          _focus.requestFocus();
          _show();
        },
        stateColor: invalid
            ? style?.invalidColor ?? colors.destructiveText
            : null,
        // One that cannot be edited has the fill of the page behind it.
        background:
            style?.background ??
            (widget.enabled && !_editable ? colors.muted : null),
        borderColor: style?.borderColor,
        hoverBorderColor: style?.hoverBorderColor,
        focusRingColor: style?.focusRingColor,
        borderWidth: style?.borderWidth,
        borderRadius: style?.borderRadius,
        minHeight: style?.height ?? data.controlHeightMd,
        padding:
            style?.padding ??
            EdgeInsets.symmetric(
              horizontal: data.spacingMd,
              vertical: data.spacingXs,
            ),
        shadow: style?.shadow,
        child: child!,
      ),
      child: Row(
        spacing: data.spacingSm,
        children: [
          Expanded(
            child: TextSelectionTheme(
              data: TextSelectionThemeData(
                cursorColor: colors.primary,
                selectionColor: colors.primary.withValues(alpha: 0.2),
                selectionHandleColor: colors.primary,
              ),
              child: RefractionFieldControl(
                label: widget.semanticLabel,
                invalid: _invalid != null,
                child: Semantics(
                  expanded: _open,
                  child: TextField(
                    controller: _text,
                    focusNode: _focus,
                    enabled: widget.enabled,
                    readOnly: widget.onChanged == null,
                    autocorrect: false,
                    enableSuggestions: false,
                    style: text.copyWith(
                      color: style?.foreground ?? colors.foreground,
                    ),
                    cursorColor: colors.primary,
                    decoration: InputDecoration.collapsed(
                      hintText: widget.placeholder,
                      hintStyle: text.copyWith(
                        color: style?.placeholderColor ?? colors.placeholder,
                      ),
                      // Or it says it is 48 high to who asks before the layout.
                    ).copyWith(isDense: true),
                    onTap: _show,
                    onChanged: (text) {
                      _show();
                      _setInvalid(null);
                      setState(() {
                        // Only an exact match is marked, so that Enter after
                        // "10:07" takes 10:07 and not the suggestion beside it.
                        final typed = _parse(text);
                        _active = typed == null ? -1 : _times.indexOf(typed);
                      });
                      _reveal(_active);
                    },
                    // A keyboard on screen has no Enter key to read.
                    onEditingComplete: _commitActive,
                  ),
                ),
              ),
            ),
          ),
          Icon(
            Icons.schedule,
            size: 16,
            color: style?.iconColor ?? colors.mutedForeground,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = context.refractionTheme;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final invalid = _invalid;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: _onKey,
      onFocusChange: (focused) {
        if (focused) return;
        _commitText();
        _close();
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFieldTapRegion(
            child: TapRegion(
              groupId: this,
              // Also with the list closed: a press on "Save" must not take the
              // time from before an entry that nobody has read.
              onTapOutside: (_) {
                _commitText();
                _close();
              },
              child: AnchoredPanel(
                controller: _panel,
                maxHeight: style?.listHeight ?? 240,
                panelBuilder: (context) => _buildPanel(context, style),
                child: _field(style),
              ),
            ),
          ),
          if (invalid != null)
            Padding(
              padding: EdgeInsets.only(top: data.spacingSm * 0.75),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  _message(invalid),
                  style: data.resolvedTypography.caption
                      .merge(style?.messageStyle)
                      .copyWith(
                        color:
                            style?.invalidColor ?? data.colors.destructiveText,
                      ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
