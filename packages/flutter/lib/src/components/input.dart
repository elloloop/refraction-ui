import 'package:flutter/material.dart';
import '../theme/refraction_theme.dart';
import 'field.dart';

/// High-level validation affordance for a [RefractionInput].
///
/// Mirrors the React/Astro `Input` `validationState` prop:
/// - [valid] tints the border green and appends a trailing check icon.
/// - [invalid] tints the border with the destructive color.
enum RefractionInputValidationState {
  /// Green border plus a trailing check affordance.
  valid,

  /// Destructive (error) border.
  invalid,
}

/// A single-line (or, with [maxLines] > 1, multi-line) text input field.
///
/// The border animates between [RefractionColors.input] and
/// [RefractionColors.ring] as focus changes; setting [disabled] dims the
/// field and renders it read-only. Use [prefix] and [suffix] to embed icons
/// or affordances on either side of the text.
///
/// Mirrors the shadcn-ui `Input` primitive shipped in the React and
/// Astro Refraction UI packages. For a multi-line text area with a sensible
/// default height see [RefractionTextarea].
///
/// ```dart
/// RefractionInput(
///   placeholder: 'Search...',
///   prefix: const Icon(Icons.search, size: 16),
///   onChanged: (value) => setState(() => query = value),
/// )
/// ```
class RefractionInput extends StatefulWidget {
  /// Optional externally-managed controller. If null, an empty one is
  /// created for the lifetime of the widget.
  final TextEditingController? controller;

  /// Hint text shown when the field is empty.
  final String? placeholder;

  /// When true, the entered text is masked (e.g. for passwords).
  final bool obscureText;

  /// When true, the field is rendered with the muted palette and is
  /// read-only.
  final bool disabled;

  /// Optional widget placed before the text — typically a small icon.
  final Widget? prefix;

  /// Optional leading icon rendered before [prefix] and the text, tinted with
  /// the muted foreground color. Mirrors the React/Astro `Input.leadingIcon`.
  final Widget? leadingIcon;

  /// Optional validation affordance that tints the border (and, when
  /// [RefractionInputValidationState.valid], appends a trailing check icon).
  final RefractionInputValidationState? validationState;

  /// Optional widget placed after the text — typically a clear button or
  /// status indicator.
  final Widget? suffix;

  /// Called on every keystroke with the current text.
  final ValueChanged<String>? onChanged;

  /// Maximum number of lines. `1` (the default) creates a single-line
  /// field; higher values allow line wrapping.
  final int maxLines;

  /// Optional externally-managed focus node.
  final FocusNode? focusNode;

  /// Called when the user indicates that they are done editing the text in the field.
  final ValueChanged<String>? onSubmitted;

  /// Creates a [RefractionInput].
  const RefractionInput({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.obscureText = false,
    this.disabled = false,
    this.prefix,
    this.leadingIcon,
    this.validationState,
    this.suffix,
    this.onChanged,
    this.onSubmitted,
    this.maxLines = 1,
  });

  @override
  State<RefractionInput> createState() => _RefractionInputState();
}

class _RefractionInputState extends State<RefractionInput> {
  late FocusNode _focusNode;
  late TextEditingController _controller;
  bool _isFocused = false;
  bool _internalFocusNode = false;
  bool _internalController = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _internalFocusNode = widget.focusNode == null;
    _focusNode.addListener(_handleFocusChange);

    _controller = widget.controller ?? TextEditingController();
    _internalController = widget.controller == null;
    _controller.addListener(_handleTextChange);
  }

  void _handleFocusChange() {
    setState(() {
      _isFocused = _focusNode.hasFocus;
    });
  }

  void _handleTextChange() {
    setState(() {});
  }

  @override
  void didUpdateWidget(RefractionInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      if (oldWidget.focusNode == null) {
        _focusNode.dispose();
      } else {
        oldWidget.focusNode!.removeListener(_handleFocusChange);
      }
      _focusNode = widget.focusNode ?? FocusNode();
      _internalFocusNode = widget.focusNode == null;
      _focusNode.addListener(_handleFocusChange);
      _isFocused = _focusNode.hasFocus;
    }

    if (widget.controller != oldWidget.controller) {
      if (oldWidget.controller == null) {
        _controller.dispose();
      } else {
        oldWidget.controller!.removeListener(_handleTextChange);
      }
      _controller = widget.controller ?? TextEditingController();
      _internalController = widget.controller == null;
      _controller.addListener(_handleTextChange);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    if (_internalFocusNode) {
      _focusNode.dispose();
    }
    _controller.removeListener(_handleTextChange);
    if (_internalController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context);
    final colors = theme.colors;

    // Validation tinting takes precedence over the resting/focus border so an
    // invalid field always reads as an error, focused or not. `valid` reads
    // the success color token — a fixed green that reads on both light and
    // dark surfaces.
    Color borderColor;
    switch (widget.validationState) {
      case RefractionInputValidationState.invalid:
        borderColor = colors.destructive;
        break;
      case RefractionInputValidationState.valid:
        borderColor = colors.success;
        break;
      case null:
        borderColor = _isFocused ? colors.ring : colors.input;
        break;
    }
    final backgroundColor = widget.disabled ? colors.muted : colors.background;

    return Opacity(
      opacity: widget.disabled ? 0.5 : 1.0,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(theme.borderRadius),
          border: Border.all(color: borderColor, width: _isFocused ? 2 : 1),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          crossAxisAlignment: widget.maxLines > 1
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
          children: [
            if (widget.leadingIcon != null) ...[
              IconTheme.merge(
                data: IconThemeData(color: colors.mutedForeground, size: 16),
                child: widget.leadingIcon!,
              ),
              const SizedBox(width: 8),
            ],
            if (widget.prefix != null) ...[
              widget.prefix!,
              const SizedBox(width: 8),
            ],
            Expanded(
              child: TextSelectionTheme(
                data: TextSelectionThemeData(
                  cursorColor: colors.primary,
                  selectionColor: colors.primary.withValues(alpha: 0.2),
                  selectionHandleColor: colors.primary,
                ),
                child: RefractionFieldControl(
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    style: TextStyle(color: colors.foreground, fontSize: 14),
                    cursorColor: colors.primary,
                    obscureText: widget.obscureText,
                    readOnly: widget.disabled,
                    onChanged: widget.onChanged,
                    onSubmitted: widget.onSubmitted,
                    maxLines: widget.maxLines,
                    decoration: InputDecoration.collapsed(
                      hintText: widget.placeholder,
                      hintStyle: TextStyle(
                        color: colors.mutedForeground,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (widget.validationState ==
                RefractionInputValidationState.valid) ...[
              const SizedBox(width: 8),
              Icon(Icons.check, size: 16, color: colors.success),
            ],
            if (widget.suffix != null) ...[
              const SizedBox(width: 8),
              widget.suffix!,
            ],
          ],
        ),
      ),
    );
  }
}

/// A multi-line text area for longer free-form input.
///
/// A thin convenience wrapper over [RefractionInput] with `maxLines` set to
/// `4`. Use [RefractionInput] directly when you need finer control over
/// line count or affordances.
///
/// ```dart
/// RefractionTextarea(
///   placeholder: 'Tell us what happened...',
///   onChanged: (value) => description = value,
/// )
/// ```
