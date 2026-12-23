import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import '../internal/pressable.dart';
import '../theme/refraction_theme.dart';

/// How much room a [RefractionActionListItem] takes.
enum RefractionActionListDensity {
  /// Room to read and to tap.
  regular,

  /// Less padding, for long lists.
  compact,
}

/// A vertical list whose rows are each one action: open, select, go to.
///
/// Hairlines separate the rows. Each row is one button, so Tab reaches it and
/// Enter or Space presses it.
///
/// ```dart
/// RefractionActionList(
///   children: [
///     RefractionActionListItem(
///       title: const Text('Quarterly report'),
///       description: const Text('Updated by Priya'),
///       trailing: const Text('2 MB'),
///       onPressed: () => open(report),
///     ),
///   ],
/// )
/// ```
class RefractionActionList extends StatelessWidget {
  /// The rows, normally [RefractionActionListItem]s.
  final List<Widget> children;

  /// What a screen reader calls the list.
  final String? semanticLabel;

  /// Creates a list of actions.
  const RefractionActionList({
    super.key,
    required this.children,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final line = BorderSide(color: context.refractionColors.borderSubtle);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.list,
      label: semanticLabel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, child) in children.indexed)
            Semantics(
              container: true,
              explicitChildNodes: true,
              role: SemanticsRole.listItem,
              child: Container(
                decoration: index == 0
                    ? null
                    : BoxDecoration(border: Border(top: line)),
                child: child,
              ),
            ),
        ],
      ),
    );
  }
}

/// One row of a [RefractionActionList]: a title, optional lines under it and a
/// trailing column. The whole row is one button.
class RefractionActionListItem extends StatelessWidget {
  /// The main line.
  final Widget title;

  /// The line under the title.
  final Widget? description;

  /// A third line, such as the owner or tags.
  final Widget? meta;

  /// The column at the end of the row: a date, a size or a count.
  final Widget? trailing;

  /// What the row does. Without it the row is faded and takes no input.
  final VoidCallback? onPressed;

  /// How much room the row takes.
  final RefractionActionListDensity density;

  /// Creates a row that is one action.
  const RefractionActionListItem({
    super.key,
    required this.title,
    required this.onPressed,
    this.description,
    this.meta,
    this.trailing,
    this.density = RefractionActionListDensity.regular,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final small = theme.textStyle.copyWith(
      fontSize: 12,
      color: colors.mutedForeground,
    );

    return Pressable(
      onPressed: onPressed,
      builder: (context, hovered, focused) => Opacity(
        opacity: onPressed == null ? 0.5 : 1,
        child: Container(
          color: hovered ? colors.muted : null,
          foregroundDecoration: focused
              ? BoxDecoration(border: Border.all(color: colors.ring, width: 2))
              : null,
          padding: switch (density) {
            RefractionActionListDensity.regular => const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            RefractionActionListDensity.compact => const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
          },
          child: Row(
            spacing: 16,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    DefaultTextStyle(
                      style: theme.textStyle.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      child: title,
                    ),
                    if (description != null)
                      DefaultTextStyle(style: small, child: description!),
                    if (meta != null)
                      DefaultTextStyle(style: small, child: meta!),
                  ],
                ),
              ),
              if (trailing != null)
                DefaultTextStyle(
                  style: small.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                  child: trailing!,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
