import 'package:flutter/material.dart';
import '../internal/field_group.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'button.dart';

/// How a [RefractionInputGroup] lays out its parts.
enum RefractionInputGroupOrientation {
  /// In a row.
  horizontal,

  /// In a column.
  vertical,
}

/// The look of a [RefractionInputGroup] and its addons, down to the pixel.
/// What a group leaves out comes from the theme's tokens.
///
/// The group draws the frame, so of an input's own style only the height, the
/// text, the icons and the room around them show in it.
class RefractionInputGroupStyle
    extends RefractionComponentStyle<RefractionInputGroupStyle> {
  /// The fill.
  final Color? background;

  /// The outline, and the lines between the parts.
  final Color? borderColor;

  /// The outline under the pointer. Defaults to [borderColor].
  final Color? hoverBorderColor;

  /// The ring around the group while one of its inputs has the focus.
  final Color? focusRingColor;

  /// The width of the outline and of the lines between the parts.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The shadows under the fill.
  final List<BoxShadow>? shadow;

  /// The fill of an addon.
  final Color? addonBackground;

  /// The text and icons of an addon.
  final Color? addonForeground;

  /// The room around an addon's content.
  final EdgeInsetsGeometry? addonPadding;

  /// The text of an addon, on top of the theme's. Its color is
  /// [addonForeground].
  final TextStyle? addonTextStyle;

  /// Creates a style. Everything is optional.
  const RefractionInputGroupStyle({
    this.background,
    this.borderColor,
    this.hoverBorderColor,
    this.focusRingColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.addonBackground,
    this.addonForeground,
    this.addonPadding,
    this.addonTextStyle,
  });

  @override
  RefractionInputGroupStyle merge(RefractionInputGroupStyle? other) {
    if (other == null) return this;
    return RefractionInputGroupStyle(
      background: background ?? other.background,
      borderColor: borderColor ?? other.borderColor,
      hoverBorderColor:
          hoverBorderColor ?? borderColor ?? other.hoverBorderColor,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      addonBackground: addonBackground ?? other.addonBackground,
      addonForeground: addonForeground ?? other.addonForeground,
      addonPadding: addonPadding ?? other.addonPadding,
      addonTextStyle:
          other.addonTextStyle?.merge(addonTextStyle) ?? addonTextStyle,
    );
  }
}

/// Joins inputs, addons and buttons into one control: one outline, one focus
/// ring, and a line between the parts.
///
/// In a row, addons and buttons are as wide as their content and the inputs
/// share the rest.
///
/// ```dart
/// RefractionInputGroup(
///   children: [
///     RefractionInputGroupAddon(child: Text('https://')),
///     RefractionInput(placeholder: 'example.com'),
///   ],
/// )
/// ```
class RefractionInputGroup extends StatefulWidget {
  /// The parts, in reading order.
  final List<Widget> children;

  /// Whether the parts lie in a row or a column.
  final RefractionInputGroupOrientation orientation;

  /// The look of this one group, before the theme's own style.
  final RefractionInputGroupStyle? style;

  /// Creates a [RefractionInputGroup].
  const RefractionInputGroup({
    super.key,
    required this.children,
    this.orientation = RefractionInputGroupOrientation.horizontal,
    this.style,
  });

  @override
  State<RefractionInputGroup> createState() => _RefractionInputGroupState();
}

class _RefractionInputGroupState extends State<RefractionInputGroup> {
  final FieldGroup _fields = FieldGroup();
  bool _hovered = false;

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final radius = style?.borderRadius ?? BorderRadius.circular(data.radiusSm);
    final line = BorderSide(
      color: style?.borderColor ?? colors.input,
      width: style?.borderWidth ?? data.borderWidth,
    );
    final horizontal =
        widget.orientation == RefractionInputGroupOrientation.horizontal;

    final parts = [
      for (final (i, child) in widget.children.indexed)
        _part(child, line: i == 0 ? null : line, horizontal: horizontal),
    ];

    return _InputGroupScope(
      style: style,
      child: FieldGroupScope(
        group: _fields,
        child: MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: style?.background ?? colors.background,
              borderRadius: radius,
              boxShadow: style?.shadow,
            ),
            child: CustomPaint(
              foregroundPainter: _FramePainter(
                fields: _fields,
                outline: _hovered
                    ? line.copyWith(
                        color:
                            style?.hoverBorderColor ??
                            style?.borderColor ??
                            colors.foreground.withValues(alpha: 0.25),
                      )
                    : line,
                ring: BorderSide(
                  color: style?.focusRingColor ?? colors.ring,
                  width: data.focusRingWidth,
                ),
                radius: radius,
              ),
              child: ClipRRect(
                borderRadius: radius,
                child: horizontal
                    ? IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: parts,
                        ),
                      )
                    : IntrinsicWidth(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: parts,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// One part with the [line] before it. The line lies over the part, so a
  /// group is as high as the input in it.
  Widget _part(
    Widget child, {
    required BorderSide? line,
    required bool horizontal,
  }) {
    final button = child is RefractionButton;
    final lined = line == null
        ? child
        : DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: horizontal
                  ? BorderDirectional(start: line)
                  : Border(top: line),
            ),
            child: child,
          );
    final part = button ? _SquareButton(child: lined) : lined;
    if (!horizontal) return part;
    return Expanded(
      flex: button || child is RefractionInputGroupAddon ? 0 : 1,
      child: part,
    );
  }
}

/// Paints the outline and the focus ring over the parts. It listens to the
/// fields itself, for they report while the group is being built.
class _FramePainter extends CustomPainter {
  final FieldGroup fields;
  final BorderSide outline;
  final BorderSide ring;
  final BorderRadius radius;

  _FramePainter({
    required this.fields,
    required this.outline,
    required this.ring,
    required this.radius,
  }) : super(repaint: fields);

  @override
  void paint(Canvas canvas, Size size) {
    final state = fields.stateColor;
    for (final side in [outline, if (fields.focused) ring]) {
      Border.fromBorderSide(
        side.copyWith(color: state),
      ).paint(canvas, Offset.zero & size, borderRadius: radius);
    }
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_FramePainter old) =>
      fields != old.fields ||
      outline != old.outline ||
      ring != old.ring ||
      radius != old.radius;
}

/// The corners of a button in a group are the group's.
class _SquareButton extends StatelessWidget {
  final Widget child;

  const _SquareButton({required this.child});

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    return RefractionTheme(
      data: data.copyWith(
        componentStyles: [
          ...data.componentStyles,
          const RefractionButtonStyle(
            borderRadius: BorderRadius.zero,
          ).merge(data.componentStyle<RefractionButtonStyle>()),
        ],
      ),
      child: child,
    );
  }
}

class _InputGroupScope extends InheritedWidget {
  final RefractionInputGroupStyle? style;

  const _InputGroupScope({required this.style, required super.child});

  static _InputGroupScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InputGroupScope>();

  @override
  bool updateShouldNotify(_InputGroupScope oldWidget) =>
      style != oldWidget.style;
}

/// Words or an icon beside the input of a [RefractionInputGroup].
class RefractionInputGroupAddon extends StatelessWidget {
  /// The words or the icon.
  final Widget child;

  /// The look of this one addon, before that of its group.
  final RefractionInputGroupStyle? style;

  /// Creates a [RefractionInputGroupAddon].
  const RefractionInputGroupAddon({super.key, required this.child, this.style});

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final group = _InputGroupScope.maybeOf(context);
    final style = RefractionComponentStyle.resolve(
      context,
      this.style?.merge(group?.style) ?? group?.style,
    );
    final foreground = style?.addonForeground ?? colors.mutedForeground;

    return Container(
      constraints: BoxConstraints(minHeight: data.controlHeightMd),
      padding:
          style?.addonPadding ??
          EdgeInsets.symmetric(
            horizontal: data.spacingMd,
            vertical: data.spacingXs,
          ),
      decoration: BoxDecoration(
        color: style?.addonBackground ?? colors.muted,
        // In a group the frame is the group's.
        border: group == null
            ? Border.all(
                color: style?.borderColor ?? colors.input,
                width: style?.borderWidth ?? data.borderWidth,
              )
            : null,
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: DefaultTextStyle.merge(
          style: data.resolvedTypography.body
              .merge(style?.addonTextStyle)
              .copyWith(color: foreground),
          child: IconTheme.merge(
            data: IconThemeData(color: foreground, size: _iconSize),
            child: child,
          ),
        ),
      ),
    );
  }
}

const double _iconSize = 16;
