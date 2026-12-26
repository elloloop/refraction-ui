import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../internal/field_action.dart';
import '../theme/refraction_component_style.dart';
import 'input.dart';

/// A password field with a built-in reveal/hide toggle.
///
/// Wraps [RefractionInput], toggling the masking of the underlying field
/// between obscured and plain text via a trailing eye button. Mirrors the
/// React/Astro `PasswordInput` adapter — it forwards [validationState],
/// [leadingIcon], [controller], [onChanged] and friends straight through to
/// the underlying input.
///
/// A password manager fills it in. For a password that is being chosen, set
/// [autofillHints] to [AutofillHints.newPassword], and it offers a strong one.
///
/// ```dart
/// RefractionPasswordField(
///   placeholder: 'Password',
///   leadingIcon: const Icon(Icons.lock_outline),
///   onChanged: (value) => password = value,
/// )
/// ```
class RefractionPasswordField extends StatefulWidget {
  /// Optional externally-managed controller forwarded to [RefractionInput].
  final TextEditingController? controller;

  /// Optional externally-managed focus node forwarded to [RefractionInput].
  final FocusNode? focusNode;

  /// Hint text shown when the field is empty.
  final String? placeholder;

  /// When true, the field is dimmed and takes no input.
  final bool disabled;

  /// When true, the password can be shown and copied, but not changed.
  final bool readOnly;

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

  /// Creates a [RefractionPasswordField].
  const RefractionPasswordField({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.disabled = false,
    this.readOnly = false,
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
  });

  @override
  State<RefractionPasswordField> createState() =>
      _RefractionPasswordFieldState();
}

class _RefractionPasswordFieldState extends State<RefractionPasswordField> {
  bool _revealed = false;

  void _toggle() => setState(() => _revealed = !_revealed);

  @override
  Widget build(BuildContext context) {
    final style = RefractionComponentStyle.resolve(context, widget.style);

    return RefractionInput(
      controller: widget.controller,
      focusNode: widget.focusNode,
      placeholder: widget.placeholder,
      disabled: widget.disabled,
      readOnly: widget.readOnly,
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
        icon: _revealed
            ? Icons.visibility_off_outlined
            : Icons.visibility_outlined,
        label: _revealed ? widget.hideLabel : widget.revealLabel,
        onPressed: widget.disabled ? null : _toggle,
        hoverColor: style?.foreground,
        focusRingColor: style?.focusRingColor,
      ),
    );
  }
}
