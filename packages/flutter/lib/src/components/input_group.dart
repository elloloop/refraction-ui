import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../internal/button_look.dart';
import '../internal/field_frame.dart';
import '../internal/field_group.dart';
import '../internal/focus_ring.dart';
import '../internal/pressable.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'button.dart';
import 'input.dart' show RefractionInputStyle;

/// How a [RefractionInputGroup] lays out its parts.
enum RefractionInputGroupOrientation {
  /// In a row.
  horizontal,

  /// In a column.
  vertical,
}

/// The look of a [RefractionInputGroup] and its parts, down to the pixel.
/// What a group leaves out comes from the theme's tokens.
///
/// The group draws the frame, so of an input's own style only the height, the
/// text, the icons and the room around them show in it.
class RefractionInputGroupStyle
    extends RefractionComponentStyle<RefractionInputGroupStyle> {
  /// The fill.
  final Color? background;

  /// The fill of a row with an input whose text can only be read.
  final Color? readOnlyBackground;

  /// The outline, and the lines between the parts.
  final Color? borderColor;

  /// The outline under the pointer. Defaults to [borderColor].
  final Color? hoverBorderColor;

  /// The outline and ring around a valid input. Defaults to those of the input.
  final Color? validColor;

  /// The outline and ring around an invalid input. Defaults to those of the
  /// input.
  final Color? invalidColor;

  /// The ring around the group while one of its inputs has the focus.
  final Color? focusRingColor;

  /// The width of the outline and of the lines between the parts.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The shadows under the fill. A row whose text can only be read has none.
  final List<BoxShadow>? shadow;

  /// The least height of a part in a column, or in a row without an input. In
  /// a row with one every part is as high as the input.
  final double? height;

  /// The room around the content of a part. The sides where a
  /// [RefractionInputGroupText] reads on into the input stay close.
  final EdgeInsetsGeometry? padding;

  /// The text of the parts beside the input, on top of the theme's.
  final TextStyle? textStyle;

  /// The words and icons of a [RefractionInputGroupText].
  final Color? textForeground;

  /// The fill of an addon.
  final Color? addonBackground;

  /// The text and icons of an addon.
  final Color? addonForeground;

  /// The room around an addon's content. Defaults to [padding].
  final EdgeInsetsGeometry? addonPadding;

  /// The text of an addon, on top of [textStyle]. Its color is
  /// [addonForeground].
  final TextStyle? addonTextStyle;

  /// The fill of a [RefractionInputGroupButton].
  final Color? buttonBackground;

  /// The fill of a button under the pointer. Defaults to [buttonBackground].
  final Color? buttonHoverBackground;

  /// The text and icons of a button.
  final Color? buttonForeground;

  /// The text and icons of a button under the pointer. Defaults to
  /// [buttonForeground].
  final Color? buttonHoverForeground;

  /// The text of a button, on top of [textStyle]. Its color is
  /// [buttonForeground].
  final TextStyle? buttonTextStyle;

  /// How visible a disabled button is, from 0 to 1.
  final double? disabledOpacity;

  /// Creates a style. Everything is optional.
  const RefractionInputGroupStyle({
    this.background,
    this.readOnlyBackground,
    this.borderColor,
    this.hoverBorderColor,
    this.validColor,
    this.invalidColor,
    this.focusRingColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.height,
    this.padding,
    this.textStyle,
    this.textForeground,
    this.addonBackground,
    this.addonForeground,
    this.addonPadding,
    this.addonTextStyle,
    this.buttonBackground,
    this.buttonHoverBackground,
    this.buttonForeground,
    this.buttonHoverForeground,
    this.buttonTextStyle,
    this.disabledOpacity,
  });

  @override
  RefractionInputGroupStyle merge(RefractionInputGroupStyle? other) {
    if (other == null) return this;
    return RefractionInputGroupStyle(
      background: background ?? other.background,
      readOnlyBackground: readOnlyBackground ?? other.readOnlyBackground,
      borderColor: borderColor ?? other.borderColor,
      hoverBorderColor:
          hoverBorderColor ?? borderColor ?? other.hoverBorderColor,
      validColor: validColor ?? other.validColor,
      invalidColor: invalidColor ?? other.invalidColor,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      height: height ?? other.height,
      padding: padding ?? other.padding,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      textForeground: textForeground ?? other.textForeground,
      addonBackground: addonBackground ?? other.addonBackground,
      addonForeground: addonForeground ?? other.addonForeground,
      addonPadding: addonPadding ?? other.addonPadding,
      addonTextStyle:
          other.addonTextStyle?.merge(addonTextStyle) ?? addonTextStyle,
      buttonBackground: buttonBackground ?? other.buttonBackground,
      buttonHoverBackground:
          buttonHoverBackground ??
          buttonBackground ??
          other.buttonHoverBackground,
      buttonForeground: buttonForeground ?? other.buttonForeground,
      buttonHoverForeground:
          buttonHoverForeground ??
          buttonForeground ??
          other.buttonHoverForeground,
      buttonTextStyle:
          other.buttonTextStyle?.merge(buttonTextStyle) ?? buttonTextStyle,
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
    );
  }
}

/// Joins inputs, words, addons and buttons into one control: one outline, one
/// focus ring, and a line between the parts.
///
/// In a row the inputs share the room that the other parts leave.
///
/// ```dart
/// RefractionInputGroup(
///   children: [
///     const RefractionInputGroupText(child: Text('https://')),
///     const RefractionInput(placeholder: 'example.com'),
///     RefractionInputGroupButton(onPressed: check, child: const Text('Check')),
///   ],
/// )
/// ```
class RefractionInputGroup extends StatefulWidget {
  /// The parts, in reading order.
  final List<Widget> children;

  /// Whether the parts lie in a row or a column.
  final RefractionInputGroupOrientation orientation;

  /// What the group is, for a screen reader. Each input in it still needs a
  /// name of its own.
  final String? semanticLabel;

  /// The look of this one group, before the theme's own style.
  final RefractionInputGroupStyle? style;

  /// Creates a [RefractionInputGroup].
  const RefractionInputGroup({
    super.key,
    required this.children,
    this.orientation = RefractionInputGroupOrientation.horizontal,
    this.semanticLabel,
    this.style,
  });

  @override
  State<RefractionInputGroup> createState() => _RefractionInputGroupState();
}

/// What a child of a group is to the parts beside it.
enum _Part {
  /// An input, or anything else that takes the room there is.
  field,

  /// Words that read on into the input.
  text,

  /// An addon or a button: it stands apart from its neighbors.
  block;

  static _Part of(Widget child) => switch (child) {
    RefractionInputGroupText() => text,
    RefractionInputGroupAddon() ||
    RefractionInputGroupButton() ||
    RefractionButton() => block,
    _ => field,
  };
}

class _RefractionInputGroupState extends State<RefractionInputGroup> {
  final FieldGroup _fields = FieldGroup();
  bool _hovered = false;

  /// The button that has the keyboard, whose ring the frame draws.
  final ValueNotifier<_Ringed?> _ringed = ValueNotifier(null);
  final GlobalKey _frame = GlobalKey();

  @override
  void dispose() {
    _ringed.dispose();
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
      width: style?.borderWidth ?? data.lineWidth,
    );
    final horizontal =
        widget.orientation == RefractionInputGroupOrientation.horizontal;
    final parts = _parts(data, style, line: line, horizontal: horizontal);

    final group = MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: CustomPaint(
        key: _frame,
        painter: _FillPainter(
          fields: _fields,
          fill: BoxDecoration(
            color: style?.background ?? colors.background,
            borderRadius: radius,
            boxShadow: style?.shadow ?? fieldShadow(data),
          ),
          readOnlyFill: horizontal
              ? BoxDecoration(
                  color: style?.readOnlyBackground ?? colors.muted,
                  borderRadius: radius,
                )
              : null,
        ),
        foregroundPainter: _FramePainter(
          fields: _fields,
          outline: line,
          hoverOutline: _hovered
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
          validColor: style?.validColor,
          invalidColor: style?.invalidColor,
          radius: radius,
          ringed: _ringed,
          frame: _frame,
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
    );
    if (widget.semanticLabel == null) return group;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: group,
    );
  }

  /// The parts, each with the line before it. The line lies over the part, so a
  /// group is as high as the input in it.
  List<Widget> _parts(
    RefractionThemeData data,
    RefractionInputGroupStyle? style, {
    required BorderSide line,
    required bool horizontal,
  }) {
    final children = widget.children;
    final kinds = [for (final child in children) _Part.of(child)];
    final hasField = kinds.contains(_Part.field);

    Widget part(int i) {
      final kind = kinds[i];
      final before = i == 0 ? null : kinds[i - 1];
      final after = i == children.length - 1 ? null : kinds[i + 1];
      final lined =
          before != null &&
          (!horizontal ||
              kind == _Part.block ||
              before == _Part.block ||
              (kind == _Part.field && before == _Part.field));
      Widget child = children[i];
      if (kind == _Part.field) child = _Unframed(child: child);
      if (lined) {
        // The line before a disabled button is as faint as the button.
        final side = switch (children[i]) {
          RefractionInputGroupButton(onPressed: null, style: final own) =>
            line.copyWith(
              color: line.color.withValues(
                alpha:
                    line.color.a *
                    (own?.disabledOpacity ??
                        style?.disabledOpacity ??
                        data.disabledOpacity),
              ),
            ),
          _ => line,
        };
        // Between two parts side by side a line takes room of its own. One
        // above a part is counted within its height.
        child = horizontal
            ? Container(
                decoration: BoxDecoration(
                  border: BorderDirectional(start: side),
                ),
                child: child,
              )
            : DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(border: Border(top: side)),
                child: child,
              );
      }
      if (children[i] case RefractionButton(:final size)) {
        child = _SquareButton(
          // One with an icon only is as wide as it is high.
          asHighAsField: horizontal && hasField && !size.isSquare,
          child: child,
        );
      }
      return FieldGroupScope(
        group: _fields,
        fillsRow: horizontal,
        joinedStart: horizontal && before == _Part.text,
        joinedEnd: horizontal && after == _Part.text,
        child: _InputGroupScope(
          style: style,
          ringed: _ringed,
          lineBefore: lined && horizontal ? line.width : 0,
          joinedStart: horizontal && before != null,
          joinedEnd: horizontal && after != null,
          asHighAsField: horizontal && hasField,
          child: child,
        ),
      );
    }

    return [
      for (final (i, kind) in kinds.indexed)
        horizontal
            ? Expanded(flex: kind == _Part.field ? 1 : 0, child: part(i))
            : part(i),
    ];
  }
}

/// Paints the fill and the shadow under the parts. It listens to the fields
/// itself, for they report while the group is being built.
class _FillPainter extends CustomPainter {
  final FieldGroup fields;
  final BoxDecoration fill;

  /// The fill while the text of a field can only be read; null in a column,
  /// where the field fills its own place.
  final BoxDecoration? readOnlyFill;

  _FillPainter({
    required this.fields,
    required this.fill,
    required this.readOnlyFill,
  }) : super(repaint: fields);

  @override
  void paint(Canvas canvas, Size size) {
    final painter = (fields.readOnly ? readOnlyFill ?? fill : fill)
        .createBoxPainter();
    painter.paint(canvas, Offset.zero, ImageConfiguration(size: size));
    painter.dispose();
  }

  @override
  bool shouldRepaint(_FillPainter old) =>
      fields != old.fields ||
      fill != old.fill ||
      readOnlyFill != old.readOnlyFill;
}

/// Paints the outline and the focus ring over the parts.
class _FramePainter extends CustomPainter {
  final FieldGroup fields;
  final BorderSide outline;

  /// The outline while the pointer is over a group that takes text.
  final BorderSide hoverOutline;
  final BorderSide ring;
  final Color? validColor;
  final Color? invalidColor;
  final BorderRadius radius;
  final ValueListenable<_Ringed?> ringed;

  /// What this paints on, to say where a ringed button lies.
  final GlobalKey frame;

  _FramePainter({
    required this.fields,
    required this.outline,
    required this.hoverOutline,
    required this.ring,
    required this.validColor,
    required this.invalidColor,
    required this.radius,
    required this.ringed,
    required this.frame,
  }) : super(repaint: Listenable.merge([fields, ringed]));

  /// A ring lies half over the edge of [box] and half outside of it, as that
  /// of a text field does.
  void _paintRing(
    Canvas canvas,
    BorderSide side,
    Rect box,
    BorderRadius corners,
  ) {
    final out = side.width + fieldRingGap;
    Radius wider(Radius radius) =>
        radius == Radius.zero ? radius : radius + Radius.circular(out);
    Border.fromBorderSide(side).paint(
      canvas,
      box.inflate(out),
      borderRadius: BorderRadius.only(
        topLeft: wider(corners.topLeft),
        topRight: wider(corners.topRight),
        bottomLeft: wider(corners.bottomLeft),
        bottomRight: wider(corners.bottomRight),
      ),
    );
  }

  /// The ring around one button, with the corners of the group where it lies
  /// in one.
  void _paintButtonRing(Canvas canvas, Size size, _Ringed button) {
    final group = frame.currentContext?.findRenderObject();
    if (!button.context.mounted || group is! RenderBox) return;
    final own = button.context.findRenderObject()! as RenderBox;
    var box = own.localToGlobal(Offset.zero, ancestor: group) & own.size;
    final rtl = button.direction == TextDirection.rtl;
    box = Rect.fromLTRB(
      box.left - (rtl ? 0 : button.lineBefore),
      box.top,
      box.right + (rtl ? button.lineBefore : 0),
      box.bottom,
    );
    // Within half a pixel of an edge of the group it is at that edge.
    final left = box.left < 0.5;
    final top = box.top < 0.5;
    final right = box.right > size.width - 0.5;
    final bottom = box.bottom > size.height - 0.5;
    _paintRing(
      canvas,
      ring.copyWith(color: button.color),
      box,
      BorderRadius.only(
        topLeft: left && top ? radius.topLeft : Radius.zero,
        topRight: right && top ? radius.topRight : Radius.zero,
        bottomLeft: left && bottom ? radius.bottomLeft : Radius.zero,
        bottomRight: right && bottom ? radius.bottomRight : Radius.zero,
      ),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final state = fields.stateColor == null
        ? null
        : (fields.valid ? validColor : invalidColor) ?? fields.stateColor;
    final whole = Offset.zero & size;
    Border.fromBorderSide(
      (fields.readOnly ? outline : hoverOutline).copyWith(color: state),
    ).paint(canvas, whole, borderRadius: radius);
    if (fields.focused) {
      _paintRing(canvas, ring.copyWith(color: state), whole, radius);
    }
    if (ringed.value case final button?) {
      _paintButtonRing(canvas, size, button);
    }
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_FramePainter old) =>
      fields != old.fields ||
      outline != old.outline ||
      hoverOutline != old.hoverOutline ||
      ring != old.ring ||
      validColor != old.validColor ||
      invalidColor != old.invalidColor ||
      radius != old.radius ||
      ringed != old.ringed;
}

/// A button to ring: where it is, the line it has before it, and the color.
typedef _Ringed = ({
  BuildContext context,
  double lineBefore,
  TextDirection direction,
  Color color,
});

/// The corners of a button in a group are the group's, and in a row its height
/// is the input's.
class _SquareButton extends StatelessWidget {
  final bool asHighAsField;
  final Widget child;

  const _SquareButton({required this.asHighAsField, required this.child});

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    return RefractionTheme(
      data: data.copyWith(
        componentStyles: [
          ...data.componentStyles,
          RefractionButtonStyle(
            borderRadius: BorderRadius.zero,
            height: asHighAsField ? 0 : null,
          ).merge(data.componentStyle<RefractionButtonStyle>()),
        ],
      ),
      child: child,
    );
  }
}

/// An input in a group has no outline of its own, nor room for one, so that
/// its text starts where the group's padding says.
class _Unframed extends StatelessWidget {
  final Widget child;

  const _Unframed({required this.child});

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    return RefractionTheme(
      data: data.copyWith(
        componentStyles: [
          ...data.componentStyles,
          const RefractionInputStyle(
            borderWidth: 0,
          ).merge(data.componentStyle<RefractionInputStyle>()),
        ],
      ),
      child: child,
    );
  }
}

/// What a part has from its group.
class _InputGroupScope extends InheritedWidget {
  final RefractionInputGroupStyle? style;

  /// Whether another part lies beside this one in its row.
  final bool joinedStart;
  final bool joinedEnd;

  /// Whether a field in the row says how high the part is.
  final bool asHighAsField;

  /// Where a button says that it is to be ringed.
  final ValueNotifier<_Ringed?> ringed;

  /// The width of the line before the part, which its own box does not hold.
  final double lineBefore;

  const _InputGroupScope({
    required this.style,
    required this.joinedStart,
    required this.joinedEnd,
    required this.asHighAsField,
    required this.ringed,
    required this.lineBefore,
    required super.child,
  });

  static _InputGroupScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InputGroupScope>();

  @override
  bool updateShouldNotify(_InputGroupScope old) =>
      style != old.style ||
      joinedStart != old.joinedStart ||
      joinedEnd != old.joinedEnd ||
      asHighAsField != old.asHighAsField ||
      ringed != old.ringed ||
      lineBefore != old.lineBefore;
}

/// The content of an addon, of words or of a button: centered, in one text
/// style and one room.
class _PartContent extends StatelessWidget {
  final RefractionInputGroupStyle? style;
  final EdgeInsetsGeometry? padding;
  final TextStyle? textStyle;
  final Color foreground;
  final BoxDecoration? decoration;
  final Widget child;

  const _PartContent({
    required this.style,
    required this.foreground,
    required this.child,
    this.padding,
    this.textStyle,
    this.decoration,
  });

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final asHighAsField =
        _InputGroupScope.maybeOf(context)?.asHighAsField ?? false;
    return Container(
      constraints: BoxConstraints(
        minHeight: asHighAsField ? 0 : style?.height ?? data.controlHeightMd,
      ),
      padding: padding ?? _paddingOf(data, style),
      decoration: decoration,
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: DefaultTextStyle.merge(
          style: data.resolvedTypography.body
              .merge(style?.textStyle)
              .merge(textStyle)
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

EdgeInsetsGeometry _paddingOf(
  RefractionThemeData data,
  RefractionInputGroupStyle? style,
) =>
    style?.padding ??
    EdgeInsets.symmetric(horizontal: data.spacingMd, vertical: data.spacingXs);

/// The style of a part: its own, then its group's, then the theme's.
RefractionInputGroupStyle? _styleOf(
  BuildContext context,
  RefractionInputGroupStyle? own,
) {
  final group = _InputGroupScope.maybeOf(context)?.style;
  return RefractionComponentStyle.resolve(context, own?.merge(group) ?? group);
}

/// Words or an icon beside the input of a [RefractionInputGroup], on a fill of
/// their own. For words that read on into the input see
/// [RefractionInputGroupText].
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
    final style = _styleOf(context, this.style);

    return _PartContent(
      style: style,
      padding: style?.addonPadding,
      textStyle: style?.addonTextStyle,
      foreground: style?.addonForeground ?? colors.mutedForeground,
      decoration: BoxDecoration(
        color: style?.addonBackground ?? colors.muted,
        // In a group the frame is the group's.
        border: _InputGroupScope.maybeOf(context) == null
            ? Border.all(
                color: style?.borderColor ?? colors.input,
                width: style?.borderWidth ?? data.lineWidth,
              )
            : null,
      ),
      child: child,
    );
  }
}

/// Words or an icon in a [RefractionInputGroup] that read on into the input,
/// such as "https://" or a unit after a number: no fill and no line of their
/// own.
class RefractionInputGroupText extends StatelessWidget {
  /// The words or the icon.
  final Widget child;

  /// The look of these words alone, before that of their group.
  final RefractionInputGroupStyle? style;

  /// Creates a [RefractionInputGroupText].
  const RefractionInputGroupText({super.key, required this.child, this.style});

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final style = _styleOf(context, this.style);
    final scope = _InputGroupScope.maybeOf(context);
    final direction = Directionality.of(context);
    final room = _paddingOf(data, style).resolve(direction);
    final rtl = direction == TextDirection.rtl;
    final (joinedLeft, joinedRight) = switch (scope) {
      null => (false, false),
      _ when rtl => (scope.joinedEnd, scope.joinedStart),
      _ => (scope.joinedStart, scope.joinedEnd),
    };

    return _PartContent(
      style: style,
      padding: room.copyWith(
        left: joinedLeft ? data.spacingSm : null,
        right: joinedRight ? data.spacingSm : null,
      ),
      foreground: style?.textForeground ?? data.colors.mutedForeground,
      child: child,
    );
  }
}

/// A button in a [RefractionInputGroup], flush with its frame.
///
/// For one in the color of the brand put a [RefractionButton] into the group.
class RefractionInputGroupButton extends StatelessWidget {
  /// Called when the button is activated. Without it the button is disabled.
  final VoidCallback? onPressed;

  /// The words or the icon.
  final Widget child;

  /// What the button does, for a screen reader, when its [child] is an icon.
  final String? semanticLabel;

  /// The look of this one button, before that of its group.
  final RefractionInputGroupStyle? style;

  /// Creates a [RefractionInputGroupButton].
  const RefractionInputGroupButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.semanticLabel,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final style = _styleOf(context, this.style);
    final group = _InputGroupScope.maybeOf(context);
    final direction = Directionality.of(context);
    final ringColor = style?.focusRingColor ?? colors.ring;

    return Pressable(
      onPressed: onPressed,
      builder: (context, hovered, focused) {
        // The group cuts its parts to its corners, so it draws the ring, which
        // lies partly outside of them.
        if (group != null) {
          if (focused) {
            group.ringed.value = (
              context: context,
              lineBefore: group.lineBefore,
              direction: direction,
              color: ringColor,
            );
          } else if (group.ringed.value?.context == context) {
            group.ringed.value = null;
          }
        }
        final foreground = hovered
            ? style?.buttonHoverForeground ??
                  style?.buttonForeground ??
                  colors.accentForeground
            : style?.buttonForeground ?? colors.foreground;
        final content = _PartContent(
          style: style,
          textStyle: TextStyle(
            fontWeight: data.resolvedTypography.label.fontWeight,
          ).merge(style?.buttonTextStyle),
          foreground: foreground,
          child: semanticLabel == null
              ? child
              : Semantics(
                  label: semanticLabel,
                  excludeSemantics: true,
                  child: child,
                ),
        );
        return Opacity(
          opacity: onPressed == null
              ? style?.disabledOpacity ?? data.disabledOpacity
              : 1,
          child: AnimatedContainer(
            duration: motionOf(context),
            curve: data.motionCurve,
            color: hovered
                ? style?.buttonHoverBackground ??
                      style?.buttonBackground ??
                      colors.accent
                : style?.buttonBackground ?? colors.accent.withValues(alpha: 0),
            foregroundDecoration: focusRing(
              shown: focused && group == null,
              color: ringColor,
              width: data.focusRingWidth,
              borderRadius: BorderRadius.zero,
              gap: fieldRingGap,
            ),
            child: content,
          ),
        );
      },
    );
  }
}

const double _iconSize = 16;
