import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../internal/focus_ring.dart';
import '../internal/press_look.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of a [RefractionPaneHeader]. What a field leaves out comes from the
/// theme's tokens.
class RefractionPaneHeaderStyle
    extends RefractionComponentStyle<RefractionPaneHeaderStyle> {
  /// The fill of the bar.
  final Color? background;

  /// The title.
  final Color? foreground;

  /// The line below.
  final Color? borderColor;

  /// The width of that line.
  final double? borderWidth;

  /// The room left and right of the controls. The title stands twice as far from
  /// the edge.
  final double? padding;

  /// The room between back control, title and actions.
  final double? gap;

  /// The room between the avatar and the title.
  final double? avatarGap;

  /// The room between the actions.
  final double? actionsGap;

  /// The title, on top of the theme's text.
  final TextStyle? titleStyle;

  /// The subtitle, on top of the theme's text.
  final TextStyle? subtitleStyle;

  /// The fill of a title that is a button, under the pointer.
  final Color? titleHoverBackground;

  /// The fill of a title that is a button, while it is held down.
  final Color? titlePressedBackground;

  /// The corners of a title that is a button.
  final BorderRadius? titleBorderRadius;

  /// The focus ring of a title that is a button.
  final Color? focusRingColor;

  /// Creates a style. Everything is optional.
  const RefractionPaneHeaderStyle({
    this.background,
    this.foreground,
    this.borderColor,
    this.borderWidth,
    this.padding,
    this.gap,
    this.avatarGap,
    this.actionsGap,
    this.titleStyle,
    this.subtitleStyle,
    this.titleHoverBackground,
    this.titlePressedBackground,
    this.titleBorderRadius,
    this.focusRingColor,
  });

  @override
  RefractionPaneHeaderStyle merge(RefractionPaneHeaderStyle? other) {
    if (other == null) return this;
    return RefractionPaneHeaderStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      avatarGap: avatarGap ?? other.avatarGap,
      actionsGap: actionsGap ?? other.actionsGap,
      titleStyle: other.titleStyle?.merge(titleStyle) ?? titleStyle,
      subtitleStyle: other.subtitleStyle?.merge(subtitleStyle) ?? subtitleStyle,
      titleHoverBackground: titleHoverBackground ?? other.titleHoverBackground,
      titlePressedBackground:
          titlePressedBackground ?? other.titlePressedBackground,
      titleBorderRadius: titleBorderRadius ?? other.titleBorderRadius,
      focusRingColor: focusRingColor ?? other.focusRingColor,
    );
  }
}

/// The bar across the top of one pane: a back control, an avatar, a title with
/// a subtitle, and actions.
///
/// Every pane header is [defaultHeight] high unless told otherwise, so in a
/// split view the line under neighbouring headers runs straight across. The
/// bar grows with the person's text size. The title and subtitle are cut short
/// where there is no room; the controls never shrink.
///
/// With [onTitlePressed], the avatar, title and subtitle are one button.
///
/// ```dart
/// RefractionPaneHeader(
///   leading: backButton,
///   avatar: const RefractionAvatar(fallbackText: 'PS', size: 32),
///   title: const Text('Priya Shah'),
///   subtitle: const Text('Online'),
///   onTitlePressed: showDetails,
///   titleHint: 'Show contact details',
///   actions: [callButton],
/// )
/// ```
///
/// See also:
///
///  * [RefractionPageHeader], the heading of a whole page.
class RefractionPaneHeader extends StatelessWidget {
  /// The height that pane headers share.
  static const double defaultHeight = 56;

  /// The pane's title, on one line.
  final Widget title;

  /// The line under the title, such as presence or a member count.
  final Widget? subtitle;

  /// The control in front of the title, normally a back button.
  final Widget? leading;

  /// The avatar beside the title.
  final Widget? avatar;

  /// The controls at the end of the bar.
  final List<Widget> actions;

  /// Makes the avatar, title and subtitle one button.
  final VoidCallback? onTitlePressed;

  /// What a screen reader says that pressing the title does.
  final String? titleHint;

  /// The height of the bar at the normal text size. Give neighbouring panes
  /// the same one.
  final double height;

  /// The title's heading level for a screen reader, from 1 to 6.
  final int headingLevel;

  /// The look of this one header, before the theme's own pane header style.
  final RefractionPaneHeaderStyle? style;

  /// Creates the bar across the top of a pane.
  const RefractionPaneHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.avatar,
    this.actions = const [],
    this.onTitlePressed,
    this.titleHint,
    this.height = defaultHeight,
    this.headingLevel = 2,
    this.style,
  }) : assert(height > 0, 'height must be more than 0'),
       assert(
         headingLevel >= 1 && headingLevel <= 6,
         'headingLevel must be from 1 to 6',
       );

  static const double _minTapTarget = 44;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final padding = style?.padding ?? theme.spacingSm;
    // Larger text needs a higher bar; smaller text keeps the lines level.
    final textSize = theme.resolvedTypography.body.fontSize!;
    final textScale =
        MediaQuery.textScalerOf(context).scale(textSize) / textSize;

    return Container(
      height: height * math.max(1, textScale),
      padding: EdgeInsets.symmetric(horizontal: padding),
      decoration: BoxDecoration(
        color: style?.background ?? colors.background,
        border: Border(
          bottom: BorderSide(
            color: style?.borderColor ?? colors.border,
            width: style?.borderWidth ?? theme.borderWidth,
          ),
        ),
      ),
      child: Row(
        spacing: style?.gap ?? theme.spacingSm,
        children: [
          ?leading,
          Expanded(
            child: MergeSemantics(
              child: Semantics(
                header: true,
                headingLevel: headingLevel,
                child: onTitlePressed == null
                    ? Padding(
                        // Text needs more room to the edge than a control,
                        // which has its own around its icon.
                        padding: EdgeInsetsDirectional.only(
                          start: leading == null ? padding : 0,
                          end: actions.isEmpty ? padding : 0,
                        ),
                        child: _buildTitle(context, style),
                      )
                    : _buildTitleButton(context, style, padding),
              ),
            ),
          ),
          if (actions.isNotEmpty)
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: style?.actionsGap ?? theme.spacingXs,
              children: actions,
            ),
        ],
      ),
    );
  }

  Widget _buildTitleButton(
    BuildContext context,
    RefractionPaneHeaderStyle? style,
    double padding,
  ) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final corners =
        style?.titleBorderRadius ?? BorderRadius.circular(theme.radiusMd);
    final title = _buildTitle(context, style);
    final hoverFill = style?.titleHoverBackground ?? colors.muted;
    return PressLook(
      onPressed: onTitlePressed,
      semanticHint: titleHint,
      builder: (context, hovered, focused, pressed) => Container(
        constraints: const BoxConstraints(minHeight: _minTapTarget),
        padding: EdgeInsets.symmetric(horizontal: padding),
        decoration: BoxDecoration(
          color: pressed
              ? style?.titlePressedBackground ??
                    PressLook.fill(hoverFill, colors.foreground)
              : hovered
              ? hoverFill
              : null,
          borderRadius: corners,
        ),
        // Inside the edge: outside, it would touch the controls beside it.
        foregroundDecoration: focusRing(
          shown: focused,
          color: style?.focusRingColor ?? colors.ring,
          width: theme.focusRingWidth,
          borderRadius: corners,
          gap: -theme.focusRingWidth,
        ),
        child: title,
      ),
    );
  }

  Widget _buildTitle(BuildContext context, RefractionPaneHeaderStyle? style) {
    final theme = context.refractionTheme;
    final type = theme.resolvedTypography;
    final foreground = style?.foreground ?? theme.colors.foreground;
    return Row(
      spacing: style?.avatarGap ?? theme.spacingMd,
      children: [
        ?avatar,
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _line(
                title,
                type.body
                    .copyWith(
                      color: foreground,
                      fontWeight: type.title.fontWeight,
                      height: type.title.height,
                    )
                    .merge(style?.titleStyle),
              ),
              if (subtitle != null)
                _line(
                  subtitle!,
                  type.caption
                      .copyWith(color: theme.colors.mutedForeground)
                      .merge(style?.subtitleStyle),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _line(Widget text, TextStyle style) => DefaultTextStyle(
    style: style,
    maxLines: 1,
    softWrap: false,
    overflow: TextOverflow.ellipsis,
    child: text,
  );
}
