import 'package:flutter/material.dart';
import '../theme/refraction_theme.dart';
import 'field.dart';

/// The height of a compact [RefractionSelect].
enum RefractionSelectSize {
  /// 32 high, with small text, for filter bars.
  sm,

  /// 36 high.
  defaultSize,

  /// 40 high, with larger text.
  lg,
}

/// A themed dropdown for choosing a single value out of a finite set.
///
/// `RefractionSelect` is the Flutter sibling of the `RefractionSelect`
/// component from the React and Astro Refraction UI packages
/// (a shadcn-equivalent pattern). Internally it wraps Flutter's
/// [DropdownButton] but paints the chrome with [RefractionColors.input],
/// [RefractionColors.background] and [RefractionColors.popover] so it
/// matches the rest of the design system.
///
/// The widget is generic in `T`; supply [items] of [DropdownMenuItem] for
/// the desired value type and bind [value] / [onChanged] in the usual
/// `setState` pattern:
///
/// ```dart
/// String? city = 'sf';
/// RefractionSelect<String>(
///   value: city,
///   placeholder: 'Choose a city',
///   onChanged: (v) => setState(() => city = v),
///   items: const [
///     DropdownMenuItem(value: 'sf', child: Text('San Francisco')),
///     DropdownMenuItem(value: 'nyc', child: Text('New York')),
///     DropdownMenuItem(value: 'tk', child: Text('Tokyo')),
///   ],
/// );
/// ```
///
/// Set [disabled] to `true` to render the control as inactive. Give [size] for
/// the compact heights of a form or filter bar. It is also the Flutter form of
/// the web's `NativeSelect`, whose sizes these are.
class RefractionSelect<T> extends StatefulWidget {
  /// The options exposed by the dropdown.
  final List<DropdownMenuItem<T>> items;

  /// The currently selected value, or `null` to show the [placeholder].
  final T? value;

  /// Called with the new value when the user picks a different option.
  ///
  /// Set to `null` to render the field as read-only.
  final ValueChanged<T?>? onChanged;

  /// Text shown when [value] is `null`.
  final String? placeholder;

  /// When `true`, the field is rendered with reduced opacity and ignores
  /// taps.
  final bool disabled;

  /// A compact height, which grows with larger text. Without it the field is
  /// as tall as a touch target.
  final RefractionSelectSize? size;

  /// Creates a select dropdown bound to [value] over the given [items].
  const RefractionSelect({
    super.key,
    required this.items,
    this.value,
    this.onChanged,
    this.placeholder,
    this.disabled = false,
    this.size,
  });

  @override
  State<RefractionSelect<T>> createState() => _RefractionSelectState<T>();
}

class _RefractionSelectState<T> extends State<RefractionSelect<T>> {
  bool _isHovered = false;

  /// Centres [child] in a field taller than it, without stretching the field.
  Widget _atHeight(double? height, Widget child) =>
      height == null ? child : Align(heightFactor: 1, child: child);

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context);
    final colors = theme.colors;
    final size = widget.size;
    final (double? height, double fontSize) = switch (size) {
      null => (null, 14),
      RefractionSelectSize.sm => (32, 12),
      RefractionSelectSize.defaultSize => (36, 14),
      RefractionSelectSize.lg => (40, 16),
    };

    final backgroundColor = widget.disabled ? colors.muted : colors.background;
    final borderColor = _isHovered && !widget.disabled
        ? colors.ring
        : colors.input;

    return RefractionFieldControl(
      child: Semantics(
        button: true,
        enabled: !widget.disabled,
        child: MouseRegion(
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: Opacity(
            opacity: widget.disabled ? 0.5 : 1.0,
            child: Container(
              constraints: height == null
                  ? null
                  : BoxConstraints(minHeight: height),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: backgroundColor,
                border: Border.all(color: borderColor),
                borderRadius: BorderRadius.circular(theme.borderRadius),
              ),
              child: _atHeight(
                height,
                DropdownButtonHideUnderline(
                  child: DropdownButton<T>(
                    value: widget.value,
                    hint: widget.placeholder != null
                        ? Text(
                            widget.placeholder!,
                            style: theme.data.textStyle.copyWith(
                              color: colors.mutedForeground,
                              fontSize: fontSize,
                            ),
                          )
                        : null,
                    items: widget.items,
                    onChanged: widget.disabled ? null : widget.onChanged,
                    icon: Icon(Icons.arrow_drop_down, color: colors.foreground),
                    isExpanded: true,
                    isDense: size != null,
                    dropdownColor: colors.popover,
                    style: theme.data.textStyle.copyWith(
                      color: colors.foreground,
                      fontSize: fontSize,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
