import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../theme/refraction_colors.dart';
import '../theme/refraction_theme.dart';

/// One colour offered by a [RefractionSwatchPicker].
///
/// ```dart
/// RefractionSwatchOption(
///   value: 'primary',
///   label: 'Primary',
///   color: context.refractionColors.primary,
/// );
/// ```
class RefractionSwatchOption<T> {
  /// What [RefractionSwatchPicker.onChanged] is called with when a person
  /// chooses this colour.
  final T value;

  /// The colour's name, read out by a screen reader and shown as a tooltip.
  final String label;

  /// The colour of its swatch: a token such as
  /// `context.refractionColors.primary`, so that it follows the theme.
  final Color color;

  /// Describes one colour on offer.
  const RefractionSwatchOption({
    required this.value,
    required this.label,
    required this.color,
  });
}

/// One colour from a few, as round swatches.
///
/// It is a group of radios: Tab reaches the chosen swatch, the arrow keys
/// move between the colours and choose as they go, and a screen reader says
/// the name of each. `RefractionSwatchPicker` is the Flutter analogue of the
/// `SwatchPicker` component from the React Refraction UI package.
///
/// ```dart
/// String colour = 'primary';
///
/// RefractionSwatchPicker<String>(
///   label: 'Label colour',
///   value: colour,
///   onChanged: (next) => setState(() => colour = next),
///   options: [
///     RefractionSwatchOption(
///       value: 'neutral',
///       label: 'Neutral',
///       color: context.refractionColors.mutedForeground,
///     ),
///     RefractionSwatchOption(
///       value: 'primary',
///       label: 'Primary',
///       color: context.refractionColors.primary,
///     ),
///   ],
/// );
/// ```
///
/// See also:
///
///  * [RefractionSwatchOption], the data type accepted by [options].
class RefractionSwatchPicker<T> extends StatefulWidget {
  /// The group's accessible name, such as "Colour".
  final String label;

  /// The colours on offer, in order.
  final List<RefractionSwatchOption<T>> options;

  /// The chosen colour. When no option has it, the first is shown as chosen.
  final T value;

  /// Called with the colour a person chose.
  final ValueChanged<T> onChanged;

  /// Offers nothing to choose: the swatches are faded and take no input.
  final bool disabled;

  /// Creates a picker of one colour among [options].
  const RefractionSwatchPicker({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.disabled = false,
  });

  @override
  State<RefractionSwatchPicker<T>> createState() =>
      _RefractionSwatchPickerState<T>();
}

/// Moves the choice to the next colour, or back to the one before.
class _MoveIntent extends Intent {
  final int by;
  const _MoveIntent(this.by);
}

class _RefractionSwatchPickerState<T> extends State<RefractionSwatchPicker<T>> {
  static const double _size = 28;
  static const double _ringWidth = 2;
  static const double _ringGap = 2;

  final List<FocusNode> _nodes = [];

  /// The swatch that shows the keyboard's focus ring, if one does.
  int? _highlighted;

  @override
  void initState() {
    super.initState();
    _matchNodes();
  }

  @override
  void didUpdateWidget(RefractionSwatchPicker<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _matchNodes();
  }

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  /// One focus node for each colour.
  void _matchNodes() {
    while (_nodes.length > widget.options.length) {
      _nodes.removeLast().dispose();
    }
    while (_nodes.length < widget.options.length) {
      _nodes.add(FocusNode(debugLabel: 'swatch ${_nodes.length}'));
    }
  }

  int get _chosen {
    final index = widget.options.indexWhere(
      (option) => option.value == widget.value,
    );
    return index < 0 ? 0 : index;
  }

  void _choose(int index) {
    if (index != _chosen || widget.options[index].value != widget.value) {
      widget.onChanged(widget.options[index].value);
    }
  }

  void _move(int from, int by) {
    final count = widget.options.length;
    final to = (from + by + count) % count;
    _nodes[to].requestFocus();
    _choose(to);
  }

  @override
  Widget build(BuildContext context) {
    final colors = RefractionTheme.of(context).data.colors;
    final chosen = _chosen;
    // An arrow moves the way it points, also where the row runs right to left.
    final forward = Directionality.of(context) == TextDirection.ltr ? 1 : -1;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.radioGroup,
      label: widget.label,
      child: Opacity(
        opacity: widget.disabled ? 0.5 : 1,
        child: Wrap(
          children: [
            for (var index = 0; index < widget.options.length; index++)
              _buildSwatch(index, index == chosen, forward, colors),
          ],
        ),
      ),
    );
  }

  Widget _buildSwatch(
    int index,
    bool isChosen,
    int forward,
    RefractionColors colors,
  ) {
    final option = widget.options[index];
    // Only the chosen swatch is a Tab stop, as with a group of radios.
    _nodes[index].skipTraversal = !isChosen;
    final ring = _highlighted == index
        ? colors.ring
        : isChosen
        ? colors.foreground
        : null;

    return Semantics(
      container: true,
      excludeSemantics: true,
      inMutuallyExclusiveGroup: true,
      checked: isChosen,
      enabled: !widget.disabled,
      focusable: !widget.disabled,
      focused: _nodes[index].hasFocus,
      label: option.label,
      onTap: widget.disabled ? null : () => _choose(index),
      child: Tooltip(
        message: option.label,
        excludeFromSemantics: true,
        child: FocusableActionDetector(
          focusNode: _nodes[index],
          enabled: !widget.disabled,
          mouseCursor: widget.disabled
              ? SystemMouseCursors.forbidden
              : SystemMouseCursors.click,
          // What a screen reader is told follows the focus.
          onFocusChange: (_) => setState(() {}),
          onShowFocusHighlight: (shown) => setState(() {
            if (shown) {
              _highlighted = index;
            } else if (_highlighted == index) {
              _highlighted = null;
            }
          }),
          shortcuts: {
            const SingleActivator(LogicalKeyboardKey.arrowRight): _MoveIntent(
              forward,
            ),
            const SingleActivator(LogicalKeyboardKey.arrowLeft): _MoveIntent(
              -forward,
            ),
            const SingleActivator(LogicalKeyboardKey.arrowDown):
                const _MoveIntent(1),
            const SingleActivator(LogicalKeyboardKey.arrowUp):
                const _MoveIntent(-1),
            const SingleActivator(LogicalKeyboardKey.space):
                const ActivateIntent(),
          },
          actions: {
            _MoveIntent: CallbackAction<_MoveIntent>(
              onInvoke: (intent) => _move(index, intent.by),
            ),
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) => _choose(index),
            ),
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.disabled
                ? null
                : () {
                    _nodes[index].requestFocus();
                    _choose(index);
                  },
            child: Container(
              // The ring stands off the swatch, so the gap shows what is behind.
              padding: const EdgeInsets.all(_ringGap),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: ring ?? Colors.transparent,
                  width: _ringWidth,
                ),
              ),
              child: Container(
                width: _size,
                height: _size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: option.color,
                ),
                child: isChosen
                    ? Icon(Icons.check, size: 16, color: colors.background)
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
