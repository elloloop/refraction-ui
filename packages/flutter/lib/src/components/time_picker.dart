import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../internal/anchored_panel.dart';
import '../internal/time_text.dart';
import '../theme/refraction_theme.dart';
import 'field.dart';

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

  /// Creates a time picker.
  const RefractionTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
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
  double _rowExtent = 44;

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
    _invalid = null;
    _write(shown);
  }

  void _reveal(int index) {
    // Once the list has been laid out.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) revealRow(_scroll, index, _rowExtent);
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
    setState(() => _invalid = null);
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
      setState(() => _invalid = reason);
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
        revealRow(_scroll, next, _rowExtent);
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
      setState(() => _invalid = null);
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

  Widget _row(List<int> times, int index) {
    final theme = context.refractionTheme;
    final time = times[index];
    final selected = time == _minutes(widget.value);
    final active = index == _active;
    final color = active
        ? theme.colors.accentForeground
        : theme.colors.popoverForeground;
    final style = theme.textStyle.copyWith(fontSize: 14, color: color);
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
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: active ? theme.colors.accent : null,
                borderRadius: BorderRadius.circular(theme.radiusSm),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 24,
                    child: selected
                        ? ExcludeSemantics(
                            child: Icon(Icons.check, size: 16, color: color),
                          )
                        : null,
                  ),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        text: _format(time),
                        children: [
                          if (duration != null)
                            TextSpan(
                              text: ' ($duration)',
                              style: TextStyle(
                                color: active
                                    ? color
                                    : theme.colors.mutedForeground,
                              ),
                            ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: style,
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

  Widget _buildPanel(BuildContext panelContext) {
    final times = _times;
    _rowExtent = math.max(
      44,
      MediaQuery.textScalerOf(context).scale(14) * 1.5 + 12,
    );
    return TextFieldTapRegion(
      child: TapRegion(
        groupId: this,
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          label: widget.listLabel,
          child: PanelSurface(
            child: ListView.builder(
              controller: _scroll,
              shrinkWrap: true,
              padding: const EdgeInsets.all(4),
              itemExtent: _rowExtent,
              itemCount: times.length,
              itemBuilder: (context, index) => _row(times, index),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field() {
    final theme = context.refractionTheme;
    final style = theme.textStyle.copyWith(
      fontSize: 14,
      color: theme.colors.foreground,
    );
    final invalid = _invalid != null;
    return ListenableBuilder(
      listenable: _focus,
      builder: (context, child) => Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: theme.colors.background,
          borderRadius: BorderRadius.circular(theme.radiusMd),
          border: Border.all(
            color: invalid ? theme.colors.destructive : theme.colors.input,
          ),
        ),
        // Always there: adding it on focus would rebuild the text field.
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(theme.radiusMd),
          border: Border.all(
            color: !_focus.hasFocus
                ? Colors.transparent
                : invalid
                ? theme.colors.destructive
                : theme.colors.ring,
            width: 2,
          ),
        ),
        // Not the Container's own alignment, which fills all the height.
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: child,
        ),
      ),
      child: RefractionFieldControl(
        label: widget.semanticLabel,
        child: Semantics(
          expanded: _open,
          child: TextField(
            controller: _text,
            focusNode: _focus,
            enabled: widget.enabled,
            readOnly: widget.onChanged == null,
            autocorrect: false,
            enableSuggestions: false,
            style: style,
            cursorColor: theme.colors.foreground,
            decoration: InputDecoration.collapsed(
              hintText: widget.placeholder,
              hintStyle: style.copyWith(color: theme.colors.mutedForeground),
            ),
            onTap: _show,
            onChanged: (text) {
              _show();
              setState(() {
                _invalid = null;
                // Only an exact match is marked, so that Enter after "10:07"
                // takes 10:07 and not the suggestion beside it.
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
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
              onTapOutside: (_) {
                if (!_open) return;
                _commitText();
                _close();
              },
              child: AnchoredPanel(
                controller: _panel,
                maxHeight: 240,
                panelBuilder: _buildPanel,
                child: Opacity(
                  opacity: widget.enabled ? 1 : 0.5,
                  child: _field(),
                ),
              ),
            ),
          ),
          if (invalid != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  _message(invalid),
                  style: theme.textStyle.copyWith(
                    fontSize: 12,
                    color: theme.colors.destructive,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
