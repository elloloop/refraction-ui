import 'package:flutter/widgets.dart';
import '../theme/refraction_theme.dart';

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

  /// Creates the heading of a page.
  const RefractionPageHeader({
    super.key,
    required this.title,
    this.kicker,
    this.description,
    this.actions = const [],
    this.headingLevel = 1,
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

  static const double _gap = 16;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final muted = theme.colors.mutedForeground;

    final text = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        if (kicker != null)
          DefaultTextStyle(
            style: theme.textStyle.copyWith(
              fontSize: 11,
              letterSpacing: 0.55,
              color: muted,
            ),
            child: kicker!,
          ),
        Semantics(
          container: true,
          header: true,
          headingLevel: headingLevel,
          child: DefaultTextStyle(
            style: theme.textStyle.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
            child: title,
          ),
        ),
        if (description != null)
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _readableWidth),
            child: DefaultTextStyle(
              style: theme.textStyle.copyWith(
                fontSize: 14,
                height: 1.43,
                color: muted,
              ),
              child: description!,
            ),
          ),
      ],
    );
    if (actions.isEmpty) return text;

    final buttons = Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      // A RefractionButton fills the width it is offered; here each action
      // takes only the width it needs, so they sit side by side.
      children: [for (final action in actions) IntrinsicWidth(child: action)],
    );
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth < _narrow
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: _gap,
              children: [text, buttons],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: _gap,
              children: [
                Expanded(child: text),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: constraints.maxWidth - _textWidth - _gap,
                  ),
                  child: buttons,
                ),
              ],
            ),
    );
  }
}
