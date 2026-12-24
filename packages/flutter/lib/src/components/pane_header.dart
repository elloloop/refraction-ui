import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import '../internal/pressable.dart';
import '../theme/refraction_theme.dart';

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
  }) : assert(height > 0, 'height must be more than 0'),
       assert(
         headingLevel >= 1 && headingLevel <= 6,
         'headingLevel must be from 1 to 6',
       );

  static const double _titleSize = 14;
  static const double _minTapTarget = 44;

  @override
  Widget build(BuildContext context) {
    final colors = context.refractionColors;
    // Larger text needs a higher bar; smaller text keeps the lines level.
    final textScale =
        MediaQuery.textScalerOf(context).scale(_titleSize) / _titleSize;

    return Container(
      height: height * math.max(1, textScale),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: colors.background,
        border: Border(bottom: BorderSide(color: colors.border)),
      ),
      child: Row(
        spacing: 8,
        children: [
          ?leading,
          Expanded(
            child: MergeSemantics(
              child: Semantics(
                header: true,
                headingLevel: headingLevel,
                child: onTitlePressed == null
                    ? _buildTitle(context)
                    : _buildTitleButton(context),
              ),
            ),
          ),
          if (actions.isNotEmpty)
            Row(mainAxisSize: MainAxisSize.min, spacing: 4, children: actions),
        ],
      ),
    );
  }

  Widget _buildTitleButton(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final title = _buildTitle(context);
    return Pressable(
      onPressed: onTitlePressed,
      semanticHint: titleHint,
      builder: (context, hovered, focused) => Container(
        constraints: const BoxConstraints(minHeight: _minTapTarget),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: hovered ? colors.accent : null,
          borderRadius: BorderRadius.circular(theme.radiusMd),
        ),
        foregroundDecoration: focused
            ? BoxDecoration(
                border: Border.all(color: colors.ring, width: 2),
                borderRadius: BorderRadius.circular(theme.radiusMd),
              )
            : null,
        child: title,
      ),
    );
  }

  Widget _buildTitle(BuildContext context) {
    final theme = context.refractionTheme;
    return Row(
      spacing: 12,
      children: [
        ?avatar,
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _line(
                title,
                theme.textStyle.copyWith(
                  fontSize: _titleSize,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (subtitle != null)
                _line(
                  subtitle!,
                  theme.textStyle.copyWith(
                    fontSize: 12,
                    height: 1.3,
                    color: theme.colors.mutedForeground,
                  ),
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
