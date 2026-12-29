import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../internal/field_action.dart';
import '../theme/refraction_component_style.dart';
import 'input.dart';
import '../internal/line_icons.dart';

/// The eye of a [RefractionPasswordInput]. What it leaves out comes from the look
/// of the field, and that from the theme. The field itself is a
/// [RefractionInputStyle].
class RefractionPasswordInputStyle
    extends RefractionComponentStyle<RefractionPasswordInputStyle> {
  /// The eye. Defaults to the field's icons.
  final Color? toggleForeground;

  /// The eye under the pointer. Defaults to the field's text.
  final Color? toggleHoverForeground;

  /// The ring around the eye that has the focus. Defaults to the field's.
  final Color? toggleFocusRingColor;

  /// The corners of that ring.
  final BorderRadius? toggleBorderRadius;

  /// Creates a style. Everything is optional.
  const RefractionPasswordInputStyle({
    this.toggleForeground,
    this.toggleHoverForeground,
    this.toggleFocusRingColor,
    this.toggleBorderRadius,
  });

  @override
  RefractionPasswordInputStyle merge(RefractionPasswordInputStyle? other) {
    if (other == null) return this;
    return RefractionPasswordInputStyle(
      toggleForeground: toggleForeground ?? other.toggleForeground,
      toggleHoverForeground:
          toggleHoverForeground ?? other.toggleHoverForeground,
      toggleFocusRingColor: toggleFocusRingColor ?? other.toggleFocusRingColor,
      toggleBorderRadius: toggleBorderRadius ?? other.toggleBorderRadius,
    );
  }
}

/// A password field with a built-in reveal/hide toggle.
///
/// Wraps [RefractionInput], toggling the masking of the underlying field
/// between obscured and plain text via a trailing eye button. Mirrors the
/// React/Astro `PasswordInput` adapter — it forwards [size], [validationState],
/// [leadingIcon], [controller], [onChanged] and friends straight through to
/// the underlying input.
///
/// The eye of a [disabled] field is off. That of a [readOnly] one works, for a
/// password somebody may look at.
///
/// A password manager fills it in. For a password that is being chosen, set
/// [autofillHints] to [AutofillHints.newPassword], and it offers a strong one.
///
/// ```dart
/// RefractionPasswordInput(
///   placeholder: 'Password',
///   leadingIcon: const Icon(Icons.lock_outline),
///   onChanged: (value) => password = value,
/// )
/// ```
class RefractionPasswordInput extends StatefulWidget {
  /// Optional externally-managed controller forwarded to [RefractionInput].
  final TextEditingController? controller;

  /// Optional externally-managed focus node forwarded to [RefractionInput].
  final FocusNode? focusNode;

  /// Hint text shown when the field is empty.
  final String? placeholder;

  /// The name a screen reader says, in place of the [placeholder].
  final String? semanticLabel;

  /// When true, the field is dimmed and takes no input.
  final bool disabled;

  /// When true, the password can be shown and copied, but not changed.
  final bool readOnly;

  /// Whether the field must have a value: a screen reader says so.
  final bool required;

  /// The height and the text size, as those of a [RefractionInput].
  final RefractionInputSize size;

  /// Optional leading icon (e.g. a lock) forwarded to [RefractionInput].
  final Widget? leadingIcon;

  /// Optional validation affordance forwarded to [RefractionInput].
  final RefractionInputValidationState? validationState;

  /// Called on every keystroke with the current text.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits the field.
  final ValueChanged<String>? onSubmitted;

  /// The keyboard a phone shows, such as the one for the digits of a PIN.
  final TextInputType? keyboardType;

  /// The action key of a phone's keyboard, such as "go".
  final TextInputAction? textInputAction;

  /// Which letters a phone's keyboard starts in capitals. None by default.
  final TextCapitalization textCapitalization;

  /// What a password manager fills in: the password somebody has, by default.
  /// Null keeps it out.
  final Iterable<String>? autofillHints;

  /// Change or refuse what is typed, one after the other.
  final List<TextInputFormatter>? inputFormatters;

  /// Accessible label for the reveal action. Defaults to `'Show password'`.
  final String revealLabel;

  /// Accessible label for the hide action. Defaults to `'Hide password'`.
  final String hideLabel;

  /// The look of this one field, before the theme's own input style. The eye
  /// is one of its icons.
  final RefractionInputStyle? style;

  /// The look of the eye of this one field, before the theme's own style of it.
  final RefractionPasswordInputStyle? toggleStyle;

  /// Creates a [RefractionPasswordInput].
  const RefractionPasswordInput({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.semanticLabel,
    this.disabled = false,
    this.readOnly = false,
    this.required = false,
    this.size = RefractionInputSize.defaultSize,
    this.leadingIcon,
    this.validationState,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints = const [AutofillHints.password],
    this.inputFormatters,
    this.revealLabel = 'Show password',
    this.hideLabel = 'Hide password',
    this.style,
    this.toggleStyle,
  });

  @override
  State<RefractionPasswordInput> createState() =>
      _RefractionPasswordInputState();
}

/// The old name of [RefractionPasswordInput].
@Deprecated('Use RefractionPasswordInput')
typedef RefractionPasswordField = RefractionPasswordInput;

class _RefractionPasswordInputState extends State<RefractionPasswordInput> {
  bool _revealed = false;

  void _toggle() => setState(() => _revealed = !_revealed);

  @override
  Widget build(BuildContext context) {
    final style = RefractionInputStyle.resolve(
      context,
      widget.style,
      widget.size,
    );
    final toggle = RefractionComponentStyle.resolve(
      context,
      widget.toggleStyle,
    );

    return RefractionInput(
      controller: widget.controller,
      focusNode: widget.focusNode,
      placeholder: widget.placeholder,
      semanticLabel: widget.semanticLabel,
      disabled: widget.disabled,
      readOnly: widget.readOnly,
      required: widget.required,
      size: widget.size,
      leadingIcon: widget.leadingIcon,
      validationState: widget.validationState,
      obscureText: !_revealed,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      autofillHints: widget.autofillHints,
      inputFormatters: widget.inputFormatters,
      // A keyboard must not learn a password, also while it is shown.
      autocorrect: false,
      style: widget.style,
      suffix: FieldAction(
        icon: _revealed ? RefractionIcons.eyeOff : RefractionIcons.eye,
        label: _revealed ? widget.hideLabel : widget.revealLabel,
        onPressed: widget.disabled ? null : _toggle,
        color: toggle?.toggleForeground,
        hoverColor: toggle?.toggleHoverForeground ?? style?.foreground,
        focusRingColor: toggle?.toggleFocusRingColor ?? style?.focusRingColor,
        borderRadius: toggle?.toggleBorderRadius,
        ringSize: _toggleSize,
      ),
    );
  }
}

/// It fits into the smallest field.
const double _toggleSize = 28;
