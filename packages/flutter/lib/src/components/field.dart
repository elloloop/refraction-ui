import 'package:flutter/foundation.dart';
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

  /// How faint the label after a control that is turned off is: one that
  /// stands beside its control. A [RefractionFormField] has 0.7; elsewhere the
  /// label does not fade unless this is set.
  final double? labelDisabledOpacity;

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
    this.labelDisabledOpacity,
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
      labelDisabledOpacity: labelDisabledOpacity ?? other.labelDisabledOpacity,
    );
  }
}

/// A form control with a label and a hint.
///
/// A screen reader says the label as the control's name and then the hint. A
/// press on the label focuses a field that is typed into and presses a control
/// that is pressed; on a group of controls it does nothing. A pointer on the
/// label is told to the control: see [RefractionFieldControl.labelHoveredOf].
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
    this.hintStaysWithError = false,
  });

  /// Whether [error] is written below [hint] instead of in its place, as a
  /// form on the web writes a description and a message.
  final bool hintStaysWithError;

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
  bool _namesGroup = false;
  bool _labelHovered = false;
  bool _controlOff = false;

  /// The control tells whether it is turned off while it builds, which is
  /// after the label has been made.
  void _onControlOff(bool off) {
    if (off == _controlOff) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _controlOff = off);
    });
  }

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
    // In a browser the alert role of the error says it.
    if (!kIsWeb &&
        _error.isNotEmpty &&
        _error != oldWidget.error?.trim() &&
        _error != FieldErrorIsSaid.of(context)?.trim()) {
      announce(context, _error, assertiveness: Assertiveness.assertive);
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
    // As on the web, where the label of a group points at no one control.
    if (_namesGroup) return;
    // The control itself, not a button beside it such as one that removes.
    final nodes = _control.traversalDescendants;
    final control = nodes.where(_isNamed).firstOrNull ?? nodes.firstOrNull;
    if (control == null) return;
    // As a browser presses a label: what can be pressed is, without a focus
    // ring, and a field that is typed into takes the focus.
    final press = Actions.maybeFind<ActivateIntent>(control.context!);
    if (press == null) {
      control.requestFocus();
    } else {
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
    final ownHint = widget.hint?.trim() ?? '';
    final hint = invalid && !widget.hintStaysWithError ? '' : ownHint;
    final marksOptional = widget.optional && !widget.required;

    final labelStyle = switch ((eyebrow, inline)) {
      (true, _) =>
        type.kicker
            .copyWith(
              color: colors.mutedForeground,
              // As high as a label's line beside a control, which is lined up
              // with it.
              height:
                  (inline ? _labelLine : _eyebrowLine) / type.kicker.fontSize!,
              letterSpacing: _eyebrowTracking * type.kicker.fontSize!,
            )
            .merge(style?.eyebrowStyle),
      (_, true) =>
        type.body
            .copyWith(
              color: colors.foreground,
              height: _labelLine / type.body.fontSize!,
            )
            .merge(style?.inlineLabelStyle),
      _ =>
        type.label.copyWith(color: colors.foreground).merge(style?.labelStyle),
    };

    // The control says both texts, so a screen reader need not read them again.
    final label = ExcludeSemantics(
      child: MouseRegion(
        onEnter: (_) => setState(() => _labelHovered = true),
        onExit: (_) => setState(() => _labelHovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _onLabelTap,
          child: Text.rich(
            TextSpan(
              text: eyebrow ? widget.label.toUpperCase() : widget.label,
              children: [
                if (widget.required) ...[
                  // Word joiners, so that no line begins with the asterisk.
                  const TextSpan(text: '\u2060'),
                  const WidgetSpan(child: SizedBox(width: _requiredGap)),
                  TextSpan(
                    text: '\u2060*',
                    style: TextStyle(
                      color: colors.destructiveText,
                    ).merge(style?.requiredStyle),
                  ),
                ],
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
      ),
    );
    final help = <Widget>[
      if (hint.isNotEmpty)
        ExcludeSemantics(
          child: Text(
            hint,
            style: type.caption
                .copyWith(color: colors.mutedForeground, height: _helpHeight)
                .merge(style?.hintStyle),
          ),
        ),
    ];
    if (invalid) {
      final text = Text(
        error,
        style: type.caption
            .copyWith(color: colors.destructiveText, height: _helpHeight)
            .merge(style?.errorStyle),
      );
      // An alert is live by itself, and may not be told it is a second time.
      // Where nothing can be announced, the error is a live region.
      help.add(
        needsLiveRegion(context)
            ? Semantics(container: true, liveRegion: true, child: text)
            : Semantics(
                container: true,
                role: SemanticsRole.alert,
                child: text,
              ),
      );
    }
    final said = [if (hint.isNotEmpty) hint, if (invalid) error].join('\n');
    final control = FieldStatus(
      invalid: invalid,
      required: widget.required,
      child: _FieldScope(
        label: marksOptional
            ? '${widget.label} ${widget.optionalLabel}'
            : widget.label,
        hint: said.isEmpty ? null : said,
        labelHovered: _labelHovered,
        onNamed: ({required bool group, required bool disabled}) {
          _named = true;
          _namesGroup = group;
          _onControlOff(disabled);
        },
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
      final faded = _controlOff ? style?.labelDisabledOpacity : null;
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
                children: [
                  if (faded == null)
                    label
                  else
                    MouseRegion(
                      cursor: SystemMouseCursors.forbidden,
                      child: Opacity(opacity: faded, child: label),
                    ),
                  ...help,
                ],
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
          children: [label, ...help],
        ),
        control: control,
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: style?.gap ?? _gap,
      children: [label, control, ...help],
    );
  }
}

const double _gap = 6;
const double _hintGap = 2;
const double _wordsMinWidth = 224;

/// The line of the hint and the error, as a share of their text size.
const double _helpHeight = 4 / 3;

/// The line of a label beside its control, and of an eyebrow above one.
const double _labelLine = 20;
const double _eyebrowLine = 16;

/// The room between the letters of an eyebrow, as a share of its text size.
const double _eyebrowTracking = 0.05;

/// The room before the asterisk of a required field.
const double _requiredGap = 2;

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

  /// Whether a group of controls can be used, for a screen reader. Null says
  /// nothing of it, as for one control, which says it by itself.
  final bool? enabled;

  /// Whether the control is turned off, for the look of its label.
  final bool disabled;

  /// The control.
  final Widget child;

  final bool _group;

  /// Whether the pointer is on the label of the [RefractionField] whose control
  /// is around [context]: the control then looks as with the pointer on itself.
  static bool labelHoveredOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_LabelHover>()?.hovered ??
      false;

  /// Creates a control that takes the label of the field around it.
  const RefractionFieldControl({
    super.key,
    this.label,
    this.invalid = false,
    this.required = false,
    this.disabled = false,
    required this.child,
  }) : role = SemanticsRole.none,
       enabled = null,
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
    this.enabled,
    required this.child,
  }) : disabled = enabled == false,
       _group = true;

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
      scope?.onNamed?.call(group: true, disabled: disabled);
      return Semantics(
        enabled: enabled,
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
    scope.onNamed!(group: false, disabled: disabled);
    return MergeSemantics(
      child: Semantics(
        label: scope.label,
        hint: scope.hint,
        validationResult: result,
        isRequired: isRequired,
        // A control inside this one must not say the label a second time.
        child: _FieldScope(
          child: _LabelHover(hovered: scope.labelHovered, child: child),
        ),
      ),
    );
  }
}

class _LabelHover extends InheritedWidget {
  final bool hovered;

  const _LabelHover({required this.hovered, required super.child});

  @override
  bool updateShouldNotify(_LabelHover old) => old.hovered != hovered;
}

/// The label of the field around a control; without one, the control has it
/// already.
class _FieldScope extends InheritedWidget {
  final String? label;
  final String? hint;
  final bool labelHovered;
  final void Function({required bool group, required bool disabled})? onNamed;

  const _FieldScope({
    this.label,
    this.hint,
    this.labelHovered = false,
    this.onNamed,
    required super.child,
  });

  @override
  bool updateShouldNotify(_FieldScope old) =>
      old.label != label ||
      old.hint != hint ||
      old.labelHovered != labelHovered;
}
