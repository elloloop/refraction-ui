import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../internal/choice_keys.dart';
import '../internal/choice_mark.dart';
import '../internal/field_status.dart';
import '../internal/press_look.dart';
import '../internal/touch_area.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'field.dart';
import 'radio_group.dart';

/// The look of a [RefractionRadio], and of the circles in a radio group, down
/// to the pixel. What a field leaves out comes from the theme's tokens.
class RefractionRadioStyle
    extends RefractionComponentStyle<RefractionRadioStyle> {
  /// The fill of the empty circle.
  final Color? background;

  /// The fill of the empty circle while it is held down.
  final Color? pressedBackground;

  /// The outline of the empty circle.
  final Color? borderColor;

  /// The outline of the empty circle under the pointer. Defaults to
  /// [borderColor].
  final Color? hoverBorderColor;

  /// The fill and the outline of the chosen circle.
  final Color? checkedBackground;

  /// The fill and the outline of the chosen circle under the pointer. Defaults
  /// to [checkedBackground].
  final Color? hoverCheckedBackground;

  /// The outline of a circle whose choice is wrong.
  final Color? invalidColor;

  /// The dot in the chosen circle.
  final Color? dotColor;

  /// The width and height of the dot.
  final double? dotSize;

  /// The ring around the circle that has the keyboard's focus.
  final Color? focusRingColor;

  /// The outline's width.
  final double? borderWidth;

  /// The width and height of the circle.
  final double? size;

  /// How long a change of color takes.
  final Duration? duration;

  /// The opacity while disabled.
  final double? disabledOpacity;

  /// Creates a style. Everything is optional.
  const RefractionRadioStyle({
    this.background,
    this.pressedBackground,
    this.borderColor,
    this.hoverBorderColor,
    this.checkedBackground,
    this.hoverCheckedBackground,
    this.invalidColor,
    this.dotColor,
    this.dotSize,
    this.focusRingColor,
    this.borderWidth,
    this.size,
    this.duration,
    this.disabledOpacity,
  });

  @override
  RefractionRadioStyle merge(RefractionRadioStyle? other) {
    if (other == null) return this;
    return RefractionRadioStyle(
      background: background ?? other.background,
      pressedBackground: pressedBackground ?? other.pressedBackground,
      borderColor: borderColor ?? other.borderColor,
      hoverBorderColor:
          hoverBorderColor ?? borderColor ?? other.hoverBorderColor,
      checkedBackground: checkedBackground ?? other.checkedBackground,
      hoverCheckedBackground:
          hoverCheckedBackground ??
          checkedBackground ??
          other.hoverCheckedBackground,
      invalidColor: invalidColor ?? other.invalidColor,
      dotColor: dotColor ?? other.dotColor,
      dotSize: dotSize ?? other.dotSize,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      borderWidth: borderWidth ?? other.borderWidth,
      size: size ?? other.size,
      duration: duration ?? other.duration,
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
    );
  }
}

/// A standard radio button styled with Refraction tokens.
///
/// Controlled by [value] and [groupValue].
/// When [value] == [groupValue], it is selected.
/// When tapped, [onChanged] is called with [value].
///
/// It is a circle without words, for a row of a table or a card of your own.
/// Put circles that belong together in a [RefractionRadioSet], which gives them
/// a name and the arrow keys. For a few options with their words use a
/// [RefractionRadioGroup]. A finger can press it a little beside the circle: the area is
/// 44 wide and high, as far as the widget around it goes.
///
/// Mirrors the shadcn-ui `RadioGroupItem` primitive.
class RefractionRadio<T> extends StatefulWidget {
  /// The value associated with this radio button.
  final T value;

  /// The currently selected value for the group.
  final T? groupValue;

  /// Called when the user selects this radio button.
  final ValueChanged<T?>? onChanged;

  /// When true, the radio button is dimmed and ignores taps.
  final bool disabled;

  /// Whether the choice is wrong or missing: the outline says so. It is also
  /// while the [RefractionField] around it has an error.
  final bool invalid;

  /// The look of this one radio button, before the theme's own radio style.
  final RefractionRadioStyle? style;

  /// The name of the choice, for a screen reader: the circle shows no words.
  final String? semanticLabel;

  /// Creates a [RefractionRadio].
  const RefractionRadio({
    super.key,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.disabled = false,
    this.invalid = false,
    this.style,
    this.semanticLabel,
  });

  @override
  State<RefractionRadio<T>> createState() => _RefractionRadioState<T>();
}

/// What a [RefractionRadioSet] needs from a circle in it.
abstract class _InSet {
  bool get chosen;
  bool get enabled;
  void choose();
  set focusNode(FocusNode node);
}

class _RefractionRadioState<T> extends State<RefractionRadio<T>>
    implements _InSet {
  _RefractionRadioSetState? _set;
  FocusNode? _focusNode;

  @override
  bool get chosen => widget.value == widget.groupValue;

  @override
  bool get enabled => !widget.disabled && !(_set?.widget.disabled ?? false);

  @override
  void choose() => widget.onChanged?.call(widget.value);

  @override
  set focusNode(FocusNode node) {
    if (identical(node, _focusNode)) return;
    setState(() => _focusNode = node);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _set = context.dependOnInheritedWidgetOfExactType<_SetScope>()?.state;
    if (_set == null) _focusNode = null;
  }

  @override
  void deactivate() {
    _set?.settle();
    super.deactivate();
  }

  @override
  Widget build(BuildContext context) {
    final RefractionRadio<T>(
      :value,
      :onChanged,
      :invalid,
      :style,
      :semanticLabel,
    ) = widget;
    final disabled = !enabled;
    // The set finds its Tab stop once all its circles are there.
    _set?.settle();
    final data = RefractionTheme.of(context).data;
    final look = RefractionComponentStyle.resolve(context, style);
    final selected = chosen;
    final wrong =
        invalid ||
        (_set?.widget.invalid ?? false) ||
        FieldStatus.invalidOf(context);

    return TouchArea(
      child: Semantics(
        label: semanticLabel,
        inMutuallyExclusiveGroup: true,
        checked: selected,
        enabled: !disabled,
        validationResult: wrong
            ? SemanticsValidationResult.invalid
            : SemanticsValidationResult.none,
        child: ChoiceLook(
          disabled: disabled,
          focusNode: _focusNode,
          onPressed: onChanged == null ? null : () => onChanged(value),
          builder: (context, hovered, focused, pressed) => Opacity(
            opacity: disabled
                ? look?.disabledOpacity ?? data.disabledOpacity
                : 1,
            child: RadioMark(
              chosen: selected,
              stateColor: wrong
                  ? look?.invalidColor ?? data.colors.destructiveText
                  : null,
              hovered: hovered,
              focused: focused,
              pressed: pressed,
              style: look,
            ),
          ),
        ),
      ),
    );
  }
}

/// Circles of your own layout of which one is chosen, such as one in each row of
/// a table: Tab stops at them once, and the arrow keys, Home and End choose
/// another, in the order they are built in.
///
/// ```dart
/// RefractionRadioSet(
///   semanticLabel: 'Owner',
///   child: Column(
///     children: [
///       for (final person in people)
///         RefractionRadio(
///           value: person.id,
///           groupValue: owner,
///           onChanged: setOwner,
///           semanticLabel: person.name,
///         ),
///     ],
///   ),
/// )
/// ```
///
/// Each [RefractionRadio] still has its own value and callback.
class RefractionRadioSet extends StatefulWidget {
  /// What the circles are a choice of, for a screen reader. In a
  /// [RefractionField] it is the label of the field.
  final String? semanticLabel;

  /// Turns every circle off.
  final bool disabled;

  /// Whether the choice is wrong or missing.
  final bool invalid;

  /// The layout with the circles in it.
  final Widget child;

  /// Creates a set of radio buttons.
  const RefractionRadioSet({
    super.key,
    required this.child,
    this.semanticLabel,
    this.disabled = false,
    this.invalid = false,
  });

  @override
  State<RefractionRadioSet> createState() => _RefractionRadioSetState();
}

class _RefractionRadioSetState extends State<RefractionRadioSet> {
  final _keys = ChoiceKeys();
  List<_InSet> _circles = const [];
  bool _settling = false;

  @override
  void dispose() {
    _keys.dispose();
    super.dispose();
  }

  /// Looks at the circles again after this frame.
  void settle() {
    if (_settling) return;
    _settling = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _settling = false;
      if (!mounted) return;
      // In the order of the tree, as the web takes that of the page.
      final circles = <_InSet>[];
      void visit(Element element) {
        if (element is StatefulElement && element.state is _InSet) {
          circles.add(element.state as _InSet);
        } else if (element.widget is! RefractionRadioSet) {
          element.visitChildren(visit);
        }
      }

      context.visitChildElements(visit);
      _circles = circles;
      _keys.update(
        count: circles.length,
        chosen: circles.indexWhere((circle) => circle.chosen),
        enabled: (index) => circles[index].enabled,
      );
      for (final (index, circle) in circles.indexed) {
        circle.focusNode = _keys[index];
      }
    });
  }

  @override
  Widget build(BuildContext context) => RefractionFieldControl.group(
    role: SemanticsRole.radioGroup,
    label: widget.semanticLabel,
    enabled: widget.disabled ? false : null,
    invalid: widget.invalid,
    child: ChoiceKeyListener(
      onKeyEvent: (_, event) => _keys.onKey(
        event,
        direction: Directionality.of(context),
        onMove: (index) => _circles[index].choose(),
      ),
      child: _SetScope(
        state: this,
        disabled: widget.disabled,
        invalid: widget.invalid,
        child: widget.child,
      ),
    ),
  );
}

class _SetScope extends InheritedWidget {
  final _RefractionRadioSetState state;
  final bool disabled;
  final bool invalid;

  const _SetScope({
    required this.state,
    required this.disabled,
    required this.invalid,
    required super.child,
  });

  @override
  bool updateShouldNotify(_SetScope old) =>
      old.disabled != disabled || old.invalid != invalid;
}
