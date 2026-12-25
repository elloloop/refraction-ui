import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';

import '../theme/refraction_theme_data.dart';

/// The colors of a notice: its fill, its icon and title, and its outline.
typedef NoticeColors = ({Color background, Color foreground, Color border});

/// A notice that has no status.
NoticeColors plainNotice(RefractionThemeData data) => (
  background: data.colors.muted.withValues(alpha: 0.5),
  foreground: data.colors.foreground,
  border: data.colors.border,
);

/// A notice in the color of a status: a tint of [status] behind words in
/// [text], which is the shade of it that can be read.
NoticeColors statusNotice(Color status, Color text) => (
  background: status.withValues(alpha: 0.08),
  foreground: text,
  border: status.withValues(alpha: 0.25),
);

/// The panel that a callout and an alert are drawn with: an icon on the first
/// line of the text, and an action in the middle beside it.
class NoticePanel extends StatelessWidget {
  /// Creates the panel. What is left out comes from [data].
  const NoticePanel({
    super.key,
    required this.data,
    required this.background,
    required this.foreground,
    required this.borderColor,
    this.descriptionColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.padding,
    this.gap,
    this.iconSize,
    this.titleStyle,
    this.descriptionStyle,
    this.icon,
    this.title,
    this.description,
    this.action,
  });

  final RefractionThemeData data;
  final Color background;

  /// The icon and the title.
  final Color foreground;
  final Color borderColor;
  final Color? descriptionColor;
  final double? borderWidth;
  final BorderRadius? borderRadius;
  final List<BoxShadow>? shadow;
  final EdgeInsetsGeometry? padding;
  final double? gap;
  final double? iconSize;
  final TextStyle? titleStyle;
  final TextStyle? descriptionStyle;
  final Widget? icon;
  final String? title;
  final String? description;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final body = data.resolvedTypography.body;
    final titleText = body
        .copyWith(fontWeight: FontWeight.w600)
        .merge(titleStyle)
        .copyWith(color: foreground);
    final descriptionText = body
        .merge(descriptionStyle)
        .copyWith(
          color:
              descriptionColor ?? data.colors.foreground.withValues(alpha: 0.8),
        );
    final first = title == null ? descriptionText : titleText;
    final line =
        MediaQuery.textScalerOf(context).scale(first.fontSize ?? 14) *
        (first.height ?? 1.2);
    final outline = borderWidth ?? data.borderWidth;
    final room = gap ?? data.spacingMd;

    return Container(
      width: double.infinity,
      padding:
          padding ??
          EdgeInsets.symmetric(horizontal: data.spacingLg, vertical: 14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: borderRadius ?? BorderRadius.circular(data.radiusLg),
        border: outline > 0
            ? Border.all(color: borderColor, width: outline)
            : null,
        boxShadow: shadow,
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (icon != null) ...[
                  // As high as the line beside it, so an icon of any size is
                  // in the middle of that line.
                  SizedBox(
                    height: line,
                    child: OverflowBox(
                      fit: OverflowBoxFit.deferToChild,
                      minHeight: 0,
                      maxHeight: double.infinity,
                      child: IconTheme(
                        data: IconThemeData(
                          color: foreground,
                          size: iconSize ?? 20,
                        ),
                        child: icon!,
                      ),
                    ),
                  ),
                  SizedBox(width: room),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (title != null) Text(title!, style: titleText),
                      if (title != null && description != null)
                        const SizedBox(height: 2),
                      if (description != null)
                        Text(description!, style: descriptionText),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (action != null) ...[SizedBox(width: room), action!],
        ],
      ),
    );
  }
}
