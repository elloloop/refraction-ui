import 'package:flutter/widgets.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of a [RefractionPageHeader]. What a field leaves out comes from the
/// theme's tokens.
class RefractionPageHeaderStyle
    extends RefractionComponentStyle<RefractionPageHeaderStyle> {
  /// The line above the title, on top of the theme's text.
  final TextStyle? kickerStyle;

  /// The title, on top of the theme's text.
  final TextStyle? titleStyle;

  /// The copy under the title, on top of the theme's text.
  final TextStyle? descriptionStyle;

  /// The room between the text and the actions.
  final double? gap;

  /// The room between kicker, title and description.
  final double? textGap;

  /// The room between the actions.
  final double? actionsGap;

  /// The widest that the description gets.
  final double? descriptionWidth;

  /// Creates a style. Everything is optional.
  const RefractionPageHeaderStyle({
    this.kickerStyle,
    this.titleStyle,
    this.descriptionStyle,
    this.gap,
    this.textGap,
    this.actionsGap,
    this.descriptionWidth,
  });

  @override
  RefractionPageHeaderStyle merge(RefractionPageHeaderStyle? other) {
    if (other == null) return this;
    return RefractionPageHeaderStyle(
      kickerStyle: other.kickerStyle?.merge(kickerStyle) ?? kickerStyle,
      titleStyle: other.titleStyle?.merge(titleStyle) ?? titleStyle,
      descriptionStyle:
          other.descriptionStyle?.merge(descriptionStyle) ?? descriptionStyle,
      gap: gap ?? other.gap,
      textGap: textGap ?? other.textGap,
      actionsGap: actionsGap ?? other.actionsGap,
      descriptionWidth: descriptionWidth ?? other.descriptionWidth,
    );
  }
}

/// The heading at the top of an application page: an optional [kicker] above
/// the [title], an optional [description] and a row of [actions].
///
/// The actions sit at the end of the row, and move under the text where the
/// header is narrow. The header has no outer margin: the page spaces it.
///
/// ```dart
/// RefractionPageHeader(
///   kicker: const Text('WORKSPACE'),
///   title: const Text('Members'),
///   description: const Text('Everyone who can open this workspace.'),
///   actions: [
///     RefractionButton(onPressed: invite, child: const Text('Invite')),
///   ],
/// )
/// ```
///
/// See also:
///
///  * [RefractionPaneHeader], the bar across the top of one pane.
///  * [RefractionSectionHead], a centred heading for marketing pages.
class RefractionPageHeader extends StatelessWidget {
  /// The page's title.
  final Widget title;

  /// A short line above the title.
  final Widget? kicker;

  /// Supporting copy under the title.
  final Widget? description;

  /// The page's actions, such as buttons and menus. Each takes the width its
  /// content needs.
  final List<Widget> actions;

  /// The title's heading level for a screen reader, from 1 to 6.
  final int headingLevel;

  /// The look of this one header, before the theme's own page header style.
  final RefractionPageHeaderStyle? style;

  /// Creates the heading of a page.
  const RefractionPageHeader({
    super.key,
    required this.title,
    this.kicker,
    this.description,
    this.actions = const [],
    this.headingLevel = 1,
    this.style,
  }) : assert(
         headingLevel >= 1 && headingLevel <= 6,
         'headingLevel must be from 1 to 6',
       );

  /// Where the header is narrower than this, the actions move under the text.
  static const double _narrow = 480;

  /// The width that the actions always leave to the text beside them.
  static const double _textWidth = 256;

  /// The widest that a description is easy to read.
  static const double _readableWidth = 560;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final type = theme.resolvedTypography;
    final colors = theme.colors;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final gap = style?.gap ?? theme.spacingLg;
    final actionsGap = style?.actionsGap ?? theme.spacingSm;

    final text = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: style?.textGap ?? theme.spacingXs,
      children: [
        if (kicker != null)
          DefaultTextStyle(
            style: type.kicker
                .copyWith(color: colors.mutedForeground)
                .merge(style?.kickerStyle),
            child: kicker!,
          ),
        Semantics(
          container: true,
          header: true,
          headingLevel: headingLevel,
          child: DefaultTextStyle(
            style: type.title
                .copyWith(color: colors.foreground)
                .merge(style?.titleStyle),
            child: title,
          ),
        ),
        if (description != null)
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: style?.descriptionWidth ?? _readableWidth,
            ),
            child: DefaultTextStyle(
              style: type.body
                  .copyWith(color: colors.mutedForeground)
                  .merge(style?.descriptionStyle),
              child: description!,
            ),
          ),
      ],
    );
    if (actions.isEmpty) return text;

    final buttons = Wrap(
      spacing: actionsGap,
      runSpacing: actionsGap,
      crossAxisAlignment: WrapCrossAlignment.center,
      // A select or a field fills the width it is offered; here each action
      // takes only the width it needs, so they sit side by side.
      children: [for (final action in actions) IntrinsicWidth(child: action)],
    );
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth < _narrow
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: gap,
              children: [text, buttons],
            )
          : Row(
              // A title alone stands level with the actions beside it.
              crossAxisAlignment: kicker == null && description == null
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              spacing: gap,
              children: [
                Expanded(child: text),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: constraints.maxWidth - _textWidth - gap,
                  ),
                  child: buttons,
                ),
              ],
            ),
    );
  }
}
