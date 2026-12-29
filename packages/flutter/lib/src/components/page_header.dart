import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../internal/action_row.dart';
import '../internal/overlay_surface.dart';
import '../internal/shell_look.dart';
import '../internal/words_and_control.dart';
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
/// The actions sit at the end of the row, and move under the text where they
/// would leave it less than 256 pixels. The header has no outer margin: the
/// page spaces it.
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

  /// A short line above the title. A [Text] is shown in capitals.
  final Widget? kicker;

  /// Supporting copy under the title.
  final Widget? description;

  /// The page's actions, such as buttons and menus. Each takes the width its
  /// content needs.
  final List<Widget> actions;

  /// Whether the actions, in a window narrower than 640 pixels, stand below the
  /// text and fill its width, in reach of the thumb.
  final bool fullWidthActions;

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
    this.fullWidthActions = false,
    this.headingLevel = 1,
    this.style,
  }) : assert(
         headingLevel >= 1 && headingLevel <= 6,
         'headingLevel must be from 1 to 6',
       );

  /// A window narrower than this is a phone.
  static const double _phone = 640;

  /// The width that the actions leave to the text beside them.
  static const double _textWidth = 256;

  /// The same for a description on a phone, where otherwise the title decides.
  static const double _phoneTextWidth = 192;

  /// The letters of the kicker stand closer than in the theme's kicker, which
  /// is for a heading of a marketing page.
  static const double _kickerSpacing = 0.6875;

  /// The widest that a description is easy to read: about 65 letters.
  static const int _readableCharacters = 65;

  /// The width of [_readableCharacters] zeros in [style], as CSS counts `65ch`.
  static double _readableWidth(BuildContext context, TextStyle style) {
    final zero = TextPainter(
      text: TextSpan(text: '0', style: style),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final width = zero.width * _readableCharacters;
    zero.dispose();
    return width;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final type = theme.resolvedTypography;
    final colors = theme.colors;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final gap = style?.gap ?? theme.spacingLg;

    // On a phone the actions stand beside the title whenever the two fit on one
    // line. A description takes the width there is, and does not count.
    final phone = MediaQuery.sizeOf(context).width < _phone;
    Widget wrapped(Widget words) =>
        actions.isEmpty || !phone ? words : _NoIntrinsicWidth(child: words);
    final descriptionStyle = type.body
        .copyWith(color: colors.mutedForeground)
        .merge(style?.descriptionStyle);
    final text = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: style?.textGap ?? theme.spacingXs,
      children: [
        if (kicker != null)
          DefaultTextStyle(
            style: type.kicker
                .copyWith(
                  color: colors.mutedForeground,
                  height: 16 / 11,
                  letterSpacing:
                      (type.kicker.letterSpacing ?? 0) * _kickerSpacing,
                )
                .merge(style?.kickerStyle),
            child: inCapitals(kicker!),
          ),
        Semantics(
          container: true,
          header: true,
          headingLevel: headingLevel,
          child: DefaultTextStyle(
            style: type.title
                .copyWith(color: colors.foreground)
                .merge(style?.titleStyle),
            // A widget other than a Text may not say how high it would be.
            child: title is Text ? BalancedLines(child: title) : title,
          ),
        ),
        if (description != null)
          wrapped(
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth:
                    style?.descriptionWidth ??
                    _readableWidth(
                      context,
                      DefaultTextStyle.of(
                        context,
                      ).style.merge(descriptionStyle),
                    ),
              ),
              child: DefaultTextStyle(
                style: descriptionStyle,
                child: description!,
              ),
            ),
          ),
      ],
    );
    // As wide as there is room for, with and without actions.
    if (actions.isEmpty) {
      return Align(
        alignment: AlignmentDirectional.topStart,
        heightFactor: 1,
        child: text,
      );
    }

    final fill = fullWidthActions && phone;
    final buttons = ActionRow(
      gap: style?.actionsGap ?? theme.spacingSm,
      fill: fill,
      children: actions,
    );
    if (fill) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: gap,
        children: [text, buttons],
      );
    }
    return WordsAndControl(
      wordsMinWidth: !phone
          ? _textWidth
          : description == null
          ? 0
          : _phoneTextWidth,
      wholeWords: phone,
      gap: gap,
      belowGap: gap,
      // A title alone stands level with the actions beside it.
      besideAtTop: kicker != null || description != null,
      words: text,
      control: buttons,
    );
  }
}

/// A child that asks for no width of its own, and takes what it is given.
class _NoIntrinsicWidth extends SingleChildRenderObjectWidget {
  const _NoIntrinsicWidth({required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderNoIntrinsicWidth();
}

class _RenderNoIntrinsicWidth extends RenderProxyBox {
  @override
  double computeMinIntrinsicWidth(double height) => 0;

  @override
  double computeMaxIntrinsicWidth(double height) => 0;
}
