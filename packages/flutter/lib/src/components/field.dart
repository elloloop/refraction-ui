import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../internal/announce.dart';
import '../internal/field_status.dart';
import '../internal/touch_area.dart';
import '../internal/words_and_control.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'form.dart';

/// Where the label of a [RefractionField] is.
enum RefractionFieldLayout {
  /// Above the control, for a text field or a choice.
  stacked,

  /// Beside the control, for a checkbox or a switch.
  inline,

  /// At the start of the row, with the control at its end: the usual row of a
  /// settings page. Where the words find no room, the control goes below them.
  horizontal,
}

/// How the label of a [RefractionField] looks.
enum RefractionFieldLabelTone {
  /// The label as it is written.
  standard,

  /// Small quiet capitals, for a field in a dense panel.
  eyebrow,
}

/// The words around a [RefractionField]'s control, down to the pixel. What a
/// field leaves out comes from the theme's tokens.
///
/// The text styles lie on top of the theme's type scale: `label`, `body` for a
/// label beside its control, `kicker` for an eyebrow and `caption` for a hint and
/// an error.
class RefractionFieldStyle
    extends RefractionComponentStyle<RefractionFieldStyle> {
  /// A label above its control.
  final TextStyle? labelStyle;

  /// A label beside its control.
  final TextStyle? inlineLabelStyle;

  /// A label in small capitals.
  final TextStyle? eyebrowStyle;

  /// The hint.
  final TextStyle? hintStyle;

  /// The error, which takes the place of the hint.
  final TextStyle? errorStyle;

  /// The asterisk of a required field, on top of its label.
  final TextStyle? requiredStyle;

  /// The words that mark an optional field, on top of its label.
  final TextStyle? optionalStyle;

  /// The room between label, control and hint, one above the other.
  final double? gap;

  /// The room between a control and the label beside it.
  final double? inlineGap;

  /// The room between a label beside its control and the hint.
  final double? hintGap;

  /// The room between the words and a control at the end of the row.
  final double? horizontalGap;

  /// The least width of the words beside a control at the end of the row. With
  /// less room the control goes below them.
  final double? wordsMinWidth;

  /// Creates a style. Everything is optional.
  const RefractionFieldStyle({
    this.labelStyle,
    this.inlineLabelStyle,
    this.eyebrowStyle,
    this.hintStyle,
    this.errorStyle,
    this.requiredStyle,
    this.optionalStyle,
    this.gap,
    this.inlineGap,
    this.hintGap,
    this.horizontalGap,
    this.wordsMinWidth,
  });

  @override
  RefractionFieldStyle merge(RefractionFieldStyle? other) {
    if (other == null) return this;
    TextStyle? both(TextStyle? own, TextStyle? under) =>
        under?.merge(own) ?? own;
    return RefractionFieldStyle(
      labelStyle: both(labelStyle, other.labelStyle),
      inlineLabelStyle: both(inlineLabelStyle, other.inlineLabelStyle),
      eyebrowStyle: both(eyebrowStyle, other.eyebrowStyle),
      hintStyle: both(hintStyle, other.hintStyle),
      errorStyle: both(errorStyle, other.errorStyle),
      requiredStyle: both(requiredStyle, other.requiredStyle),
      optionalStyle: both(optionalStyle, other.optionalStyle),
      gap: gap ?? other.gap,
      inlineGap: inlineGap ?? other.inlineGap,
      hintGap: hintGap ?? other.hintGap,
      horizontalGap: horizontalGap ?? other.horizontalGap,
      wordsMinWidth: wordsMinWidth ?? other.wordsMinWidth,
    );
  }
}

/// A form control with a label and a hint.
///
/// A screen reader says the label as the control's name and then the hint. A
/// press on the label focuses the control, or presses it where it is beside the
/// label.
///
/// An [error] takes the place of the hint, and the control looks and is said to
/// be invalid.
///
/// ```dart
/// RefractionField(
///   label: 'Work email',
///   hint: 'We only use it to sign you in.',
///   error: isEmail ? null : 'Enter an address such as ada@example.com.',
///   required: true,
///   child: RefractionInput(controller: email),
/// )
///
/// RefractionField(
///   label: 'Remember me',
///   layout: RefractionFieldLayout.inline,
///   child: RefractionCheckbox(value: remember, onChanged: setRemember),
/// )
/// ```
///
/// Side by side in a [Row], an [Expanded] around each shares the width out.
///
/// In a [Form] a [RefractionFormField] or a [RefractionTextFormField] is such a
/// field that validates and saves its value.
///
/// The input, password field, text area, select, multi combobox, date picker, time
/// picker, checkbox and switch of this package take the label by themselves. Put any
/// other control in a [RefractionFieldControl].
class RefractionField extends StatefulWidget {
  /// The name of the control.
  final String label;

  /// A few words of help.
  final String? hint;

  /// What is wrong with the value, in the place of the hint. Null or empty while
  /// nothing is.
  final String? error;

  /// Whether the control must have a value. The label gets an asterisk, and a
  /// screen reader says it.
  final bool required;

  /// Whether the control may stay empty, said after the label. Mark the few: the
  /// optional fields of a form that asks for most, or the required ones of a form
  /// that does not.
  final bool optional;

  /// The words that mark an [optional] field.
  final String optionalLabel;

  /// Where the label is.
  final RefractionFieldLayout layout;

  /// How the label looks.
  final RefractionFieldLabelTone labelTone;

  /// The control.
  final Widget child;

  /// The look of this one field, before the theme's own style.
  final RefractionFieldStyle? style;

  /// Creates a control with a label.
  const RefractionField({
    super.key,
    required this.label,
    required this.child,
    this.hint,
    this.error,
    this.required = false,
    this.optional = false,
    this.optionalLabel = '(optional)',
    this.layout = RefractionFieldLayout.stacked,
    this.labelTone = RefractionFieldLabelTone.standard,
    this.style,
  });

  @override
  State<RefractionField> createState() => _RefractionFieldState();
}

class _RefractionFieldState extends State<RefractionField> {
  final _control = FocusNode(
    debugLabel: 'RefractionField',
    canRequestFocus: false,
    skipTraversal: true,
  );

  bool _named = false;

  @override
  void initState() {
    super.initState();
    assert(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _named) return;
        debugPrint(
          'RefractionField: nothing in "${widget.label}" takes the label, so '
          'a screen reader does not say it. Put the control in a '
          'RefractionFieldControl.',
        );
      });
      return true;
    }());
  }

  String get _error => widget.error?.trim() ?? '';

  @override
  void didUpdateWidget(RefractionField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_error.isNotEmpty &&
        _error != oldWidget.error?.trim() &&
        _error != FieldErrorIsSaid.of(context)?.trim()) {
      announce(context, _error);
    }
  }

  @override
  void dispose() {
    _control.dispose();
    super.dispose();
  }

  static bool _isNamed(FocusNode node) =>
      node.context?.findAncestorWidgetOfExactType<RefractionFieldControl>() !=
      null;

  void _onLabelTap() {
    // The control itself, not a button beside it such as one that removes.
    final nodes = _control.traversalDescendants;
    final control = nodes.where(_isNamed).firstOrNull ?? nodes.firstOrNull;
    if (control == null) return;
    control.requestFocus();
    if (widget.layout != RefractionFieldLayout.stacked) {
      Actions.maybeInvoke(control.context!, const ActivateIntent());
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final type = data.resolvedTypography;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final inline = widget.layout == RefractionFieldLayout.inline;
    final eyebrow = widget.labelTone == RefractionFieldLabelTone.eyebrow;
    final error = _error;
    final invalid = error.isNotEmpty;
    final hint = invalid ? error : widget.hint?.trim() ?? '';
    final marksOptional = widget.optional && !widget.required;

    final labelStyle = switch ((eyebrow, inline)) {
      (true, _) =>
        type.kicker
            .copyWith(color: colors.mutedForeground)
            .merge(style?.eyebrowStyle),
      (_, true) =>
        type.body
            .copyWith(color: colors.foreground)
            .merge(style?.inlineLabelStyle),
      _ =>
        type.label.copyWith(color: colors.foreground).merge(style?.labelStyle),
    };

    // The control says both texts, so a screen reader need not read them again.
    final label = ExcludeSemantics(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _onLabelTap,
        child: Text.rich(
          TextSpan(
            text: eyebrow ? widget.label.toUpperCase() : widget.label,
            children: [
              if (widget.required)
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: colors.destructiveText)
                      .merge(style?.requiredStyle),
                ),
              if (marksOptional)
                TextSpan(
                  text: ' ${widget.optionalLabel}',
                  style: TextStyle(
                    color: colors.mutedForeground,
                    fontWeight: FontWeight.w400,
                  ).merge(style?.optionalStyle),
                ),
            ],
          ),
          style: labelStyle,
        ),
      ),
    );
    final Widget? help;
    if (hint.isEmpty) {
      help = null;
    } else {
      final text = Text(
        hint,
        style: invalid
            ? type.caption
                  .copyWith(color: colors.destructiveText)
                  .merge(style?.errorStyle)
            : type.caption
                  .copyWith(color: colors.mutedForeground)
                  .merge(style?.hintStyle),
      );
      help = invalid && needsLiveRegion(context)
          ? Semantics(container: true, liveRegion: true, child: text)
          : ExcludeSemantics(child: text);
    }
    final control = FieldStatus(
      invalid: invalid,
      required: widget.required,
      child: _FieldScope(
        label: marksOptional
            ? '${widget.label} ${widget.optionalLabel}'
            : widget.label,
        hint: hint.isEmpty ? null : hint,
        onNamed: () => _named = true,
        child: Focus.withExternalFocusNode(
          focusNode: _control,
          includeSemantics: false,
          child: widget.child,
        ),
      ),
    );

    if (inline) {
      final line =
          MediaQuery.textScalerOf(context).scale(labelStyle.fontSize!) *
          (labelStyle.height ?? 1);
      return TouchArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: style?.inlineGap ?? data.spacingSm,
          children: [
            // In the middle of the label's first line.
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: line),
              child: Center(widthFactor: 1, heightFactor: 1, child: control),
            ),
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: style?.hintGap ?? _hintGap,
                children: [label, ?help],
              ),
            ),
          ],
        ),
      );
    }
    if (widget.layout == RefractionFieldLayout.horizontal) {
      return WordsAndControl(
        wordsMinWidth: style?.wordsMinWidth ?? _wordsMinWidth,
        gap: style?.horizontalGap ?? data.spacingLg,
        belowGap: style?.gap ?? _gap,
        words: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: style?.hintGap ?? _hintGap,
          children: [label, ?help],
        ),
        control: control,
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: style?.gap ?? _gap,
      children: [label, control, ?help],
    );
  }
}

const double _gap = 6;
const double _hintGap = 2;
const double _wordsMinWidth = 224;

/// Gives the label and the hint of the [RefractionField] around it to the one
/// control in it. Outside a field it gives the control its own [label], if any.
///
/// Leave buttons that belong to the control, such as one that clears it, outside
/// of it: everything inside becomes one control for a screen reader.
class RefractionFieldControl extends StatelessWidget {
  /// The name of the control when no field around it has one.
  final String? label;

  /// Whether a screen reader says that the value is wrong. It does so anyway
  /// while the field around it has an error.
  final bool invalid;

  /// Whether a screen reader says that a value is needed. It does so anyway
  /// while the field around the control is required.
  final bool required;

  /// What the control is to a screen reader, when it is a group of several.
  final SemanticsRole role;

  /// The control.
  final Widget child;

  final bool _group;

  /// Creates a control that takes the label of the field around it.
  const RefractionFieldControl({
    super.key,
    this.label,
    this.invalid = false,
    this.required = false,
    required this.child,
  }) : role = SemanticsRole.none,
       _group = false;

  /// Creates a group of controls that takes the label of the field around it,
  /// such as the options of a radio group. Each control in it keeps the name it
  /// has.
  const RefractionFieldControl.group({
    super.key,
    this.label,
    this.invalid = false,
    this.required = false,
    this.role = SemanticsRole.none,
    required this.child,
  }) : _group = true;

  @override
  Widget build(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_FieldScope>();
    final result = invalid || FieldStatus.invalidOf(context)
        ? SemanticsValidationResult.invalid
        : SemanticsValidationResult.none;
    final isRequired = required || FieldStatus.requiredOf(context)
        ? true
        : null;
    if (_group) {
      scope?.onNamed?.call();
      return Semantics(
        container: true,
        explicitChildNodes: true,
        role: role,
        label: scope?.label ?? label,
        hint: scope?.hint,
        validationResult: result,
        isRequired: isRequired,
        child: _FieldScope(child: child),
      );
    }
    if (scope == null || scope.label == null) {
      return Semantics(
        label: label,
        validationResult: result,
        isRequired: isRequired,
        child: child,
      );
    }
    scope.onNamed!();
    return MergeSemantics(
      child: Semantics(
        label: scope.label,
        hint: scope.hint,
        validationResult: result,
        isRequired: isRequired,
        // A control inside this one must not say the label a second time.
        child: _FieldScope(child: child),
      ),
    );
  }
}

/// The label of the field around a control; without one, the control has it
/// already.
class _FieldScope extends InheritedWidget {
  final String? label;
  final String? hint;
  final VoidCallback? onNamed;

  const _FieldScope({
    this.label,
    this.hint,
    this.onNamed,
    required super.child,
  });

  @override
  bool updateShouldNotify(_FieldScope old) =>
      old.label != label || old.hint != hint;
}
