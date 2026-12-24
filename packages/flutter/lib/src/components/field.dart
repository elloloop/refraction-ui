import 'package:flutter/material.dart';
import '../theme/refraction_theme.dart';

/// Where the label of a [RefractionField] is.
enum RefractionFieldLayout {
  /// Above the control, for a text field or a choice.
  stacked,

  /// Beside the control, for a checkbox or a switch.
  inline,
}

/// How the label of a [RefractionField] looks.
enum RefractionFieldLabelTone {
  /// The label as it is written.
  standard,

  /// Small quiet capitals, for a field in a dense panel.
  eyebrow,
}

/// A form control with a label and a hint.
///
/// A screen reader says the label as the control's name and then the hint. A
/// press on the label focuses the control, or, in the inline layout, presses it.
///
/// ```dart
/// RefractionField(
///   label: 'Work email',
///   hint: 'We only use it to sign you in.',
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
/// The input, password field, text area, select, multi combobox, time picker,
/// checkbox and switch of this package take the label by themselves. Put any other control in a
/// [RefractionFieldControl].
class RefractionField extends StatefulWidget {
  /// The name of the control.
  final String label;

  /// A few words of help.
  final String? hint;

  /// Where the label is.
  final RefractionFieldLayout layout;

  /// How the label looks.
  final RefractionFieldLabelTone labelTone;

  /// The control.
  final Widget child;

  /// Creates a control with a label.
  const RefractionField({
    super.key,
    required this.label,
    required this.child,
    this.hint,
    this.layout = RefractionFieldLayout.stacked,
    this.labelTone = RefractionFieldLabelTone.standard,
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
    if (widget.layout == RefractionFieldLayout.inline) {
      Actions.maybeInvoke(control.context!, const ActivateIntent());
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final inline = widget.layout == RefractionFieldLayout.inline;
    final eyebrow = widget.labelTone == RefractionFieldLabelTone.eyebrow;
    final hint = widget.hint?.trim() ?? '';

    // The control says both texts, so a screen reader need not read them again.
    final label = ExcludeSemantics(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _onLabelTap,
        child: Text(
          eyebrow ? widget.label.toUpperCase() : widget.label,
          style: theme.textStyle.copyWith(
            color: eyebrow
                ? theme.colors.mutedForeground
                : theme.colors.foreground,
            fontSize: eyebrow ? 11 : 14,
            fontWeight: eyebrow
                ? FontWeight.w600
                : inline
                ? FontWeight.w400
                : FontWeight.w500,
            letterSpacing: eyebrow ? 0.8 : null,
          ),
        ),
      ),
    );
    final help = hint.isEmpty
        ? null
        : ExcludeSemantics(
            child: Text(
              hint,
              style: theme.textStyle.copyWith(
                color: theme.colors.mutedForeground,
                fontSize: 12,
              ),
            ),
          );
    final control = _FieldScope(
      label: widget.label,
      hint: hint.isEmpty ? null : hint,
      onNamed: () => _named = true,
      child: Focus.withExternalFocusNode(
        focusNode: _control,
        includeSemantics: false,
        child: widget.child,
      ),
    );

    if (inline) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          // In the middle of the label's first line.
          Padding(padding: const EdgeInsets.only(top: 2), child: control),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [label, ?help],
            ),
          ),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [label, control, ?help],
    );
  }
}

/// Gives the label and the hint of the [RefractionField] around it to the one
/// control in it. Outside a field it gives the control its own [label], if any.
///
/// Leave buttons that belong to the control, such as one that clears it, outside
/// of it: everything inside becomes one control for a screen reader.
class RefractionFieldControl extends StatelessWidget {
  /// The name of the control when no field around it has one.
  final String? label;

  /// The control.
  final Widget child;

  /// Creates a control that takes the label of the field around it.
  const RefractionFieldControl({super.key, this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_FieldScope>();
    if (scope == null || scope.label == null) {
      return label == null ? child : Semantics(label: label, child: child);
    }
    scope.onNamed!();
    return MergeSemantics(
      child: Semantics(
        label: scope.label,
        hint: scope.hint,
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
