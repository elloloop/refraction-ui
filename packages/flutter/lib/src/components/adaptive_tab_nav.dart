import 'package:flutter/material.dart';
import '../internal/pressable.dart';
import '../theme/refraction_theme.dart';

/// One section of an app in a [RefractionAdaptiveTabNav].
@immutable
class RefractionAdaptiveTabItem<T> {
  /// What tells this section from the others.
  final T value;

  /// The name of the section.
  final String label;

  /// Drawn before the name, or above it at the bottom of the screen.
  final Widget? icon;

  /// Creates a section.
  const RefractionAdaptiveTabItem({
    required this.value,
    required this.label,
    this.icon,
  });
}

/// The navigation between the few main sections of an app: a row of pills in
/// the bar at the top of a wide window, and a tab bar at the bottom of a narrow
/// one.
///
/// It draws itself for the place; the app puts it there with [isDocked]:
///
/// ```dart
/// final docked = RefractionAdaptiveTabNav.isDocked(context);
/// final nav = RefractionAdaptiveTabNav(
///   items: const [
///     RefractionAdaptiveTabItem(value: 'home', label: 'Home'),
///     RefractionAdaptiveTabItem(value: 'search', label: 'Search'),
///   ],
///   active: section,
///   onSelected: open,
/// );
/// return Scaffold(
///   appBar: docked ? null : AppBar(title: nav),
///   bottomNavigationBar: docked ? nav : null,
///   body: ...,
/// );
/// ```
///
/// See also:
///
///  * [RefractionBottomNav], a bar that is always at the bottom.
class RefractionAdaptiveTabNav<T> extends StatelessWidget {
  /// The width of a window from which the navigation is in the bar at the top.
  static const double breakpoint = 768;

  /// The sections, in order. Each has its own value.
  final List<RefractionAdaptiveTabItem<T>> items;

  /// The section on screen, or null when it is none of them.
  final T? active;

  /// Called with the section that the reader chooses.
  final ValueChanged<T> onSelected;

  /// Whether it is drawn for the bottom of the screen. Defaults to [isDocked].
  final bool? docked;

  /// The name of the navigation for a screen reader.
  final String? semanticLabel;

  /// Creates the navigation between the sections of an app.
  RefractionAdaptiveTabNav({
    super.key,
    required this.items,
    required this.active,
    required this.onSelected,
    this.docked,
    this.semanticLabel,
  }) : assert(
         {for (final item in items) item.value}.length == items.length,
         'two items have the same value',
       );

  /// Whether the window is so narrow that the navigation goes to the bottom.
  static bool isDocked(BuildContext context) =>
      MediaQuery.sizeOf(context).width < breakpoint;

  @override
  Widget build(BuildContext context) {
    final colors = context.refractionColors;
    final docked = this.docked ?? isDocked(context);
    final tabs = Row(
      mainAxisSize: docked ? MainAxisSize.max : MainAxisSize.min,
      spacing: docked ? 6 : 4,
      children: [
        for (final item in items)
          docked
              ? Expanded(child: _tab(context, item, docked: true))
              : Flexible(child: _tab(context, item, docked: false)),
      ],
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: !docked
          ? tabs
          : DecoratedBox(
              decoration: BoxDecoration(
                color: colors.card,
                border: Border(top: BorderSide(color: colors.border)),
              ),
              child: SafeArea(
                top: false,
                minimum: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 9, 10, 0),
                  child: tabs,
                ),
              ),
            ),
    );
  }

  Widget _tab(
    BuildContext context,
    RefractionAdaptiveTabItem<T> item, {
    required bool docked,
  }) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final selected = item.value == active;
    final foreground = selected
        ? colors.primarySoftForeground
        : colors.foreground;
    final radius = BorderRadius.circular(docked ? 16 : theme.radiusPill);
    final content = [
      if (item.icon != null)
        ExcludeSemantics(
          child: IconTheme.merge(
            data: IconThemeData(size: 20, color: foreground),
            child: item.icon!,
          ),
        ),
      Flexible(
        child: Text(
          item.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textStyle.copyWith(
            color: foreground,
            fontSize: docked ? 12 : 14,
            fontWeight: FontWeight.w500,
            height: 1.2,
          ),
        ),
      ),
    ];
    return Pressable(
      onPressed: () => onSelected(item.value),
      builder: (context, hovered, focused) => Semantics(
        selected: selected,
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 150),
          constraints: const BoxConstraints(minHeight: 44),
          padding: EdgeInsets.symmetric(
            horizontal: docked ? 4 : 16,
            vertical: 4,
          ),
          decoration: BoxDecoration(
            color: selected
                ? colors.primarySoft
                : colors.muted.withValues(alpha: hovered ? 1 : 0),
            borderRadius: radius,
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: radius,
            border: focused ? Border.all(color: colors.ring, width: 2) : null,
          ),
          child: docked
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 4,
                  children: content,
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 8,
                  children: content,
                ),
        ),
      ),
    );
  }
}
