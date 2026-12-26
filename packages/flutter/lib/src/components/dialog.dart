import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../internal/overlay_surface.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'button.dart';

/// The look of a [RefractionDialog], and of the dialogs built on it, down to
/// the pixel. What a field leaves out comes from the theme's tokens.
class RefractionDialogStyle
    extends RefractionComponentStyle<RefractionDialogStyle> {
  /// The layer over the page behind the dialog.
  final Color? scrimColor;

  /// The fill.
  final Color? background;

  /// The outline.
  final Color? borderColor;

  /// The outline's width.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The shadows under the dialog.
  final List<BoxShadow>? shadow;

  /// The most that the dialog is wide.
  final double? maxWidth;

  /// The room between the dialog and the edges of the screen.
  final EdgeInsets? margin;

  /// The room inside the dialog.
  final EdgeInsetsGeometry? padding;

  /// The title, on top of the theme's title text.
  final TextStyle? titleStyle;

  /// The text of the content, on top of the theme's body text.
  final TextStyle? contentStyle;

  /// The room between the title and the content.
  final double? titleGap;

  /// The room above the actions.
  final double? actionsGap;

  /// Creates a style. Everything is optional.
  const RefractionDialogStyle({
    this.scrimColor,
    this.background,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.maxWidth,
    this.margin,
    this.padding,
    this.titleStyle,
    this.contentStyle,
    this.titleGap,
    this.actionsGap,
  });

  @override
  RefractionDialogStyle merge(RefractionDialogStyle? other) {
    if (other == null) return this;
    return RefractionDialogStyle(
      scrimColor: scrimColor ?? other.scrimColor,
      background: background ?? other.background,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      maxWidth: maxWidth ?? other.maxWidth,
      margin: margin ?? other.margin,
      padding: padding ?? other.padding,
      titleStyle: other.titleStyle?.merge(titleStyle) ?? titleStyle,
      contentStyle: other.contentStyle?.merge(contentStyle) ?? contentStyle,
      titleGap: titleGap ?? other.titleGap,
      actionsGap: actionsGap ?? other.actionsGap,
    );
  }
}

/// Static helper for displaying themed modal dialogs.
///
/// [RefractionDialog] is not instantiated directly; call [show] to push a
/// scaled-and-faded dialog using the active [RefractionTheme]. The dialog
/// inherits the parent theme so children may continue to read tokens via
/// [RefractionTheme.of].
///
/// Mirrors the shadcn-ui `Dialog` primitive shipped in the React
/// and Astro Refraction UI packages.
///
/// ```dart
/// final result = await RefractionDialog.show<bool>(
///   context: context,
///   title: const Text('Delete file?'),
///   content: const Text('This action cannot be undone.'),
///   actions: [
///     RefractionButton(
///       variant: RefractionButtonVariant.outline,
///       onPressed: () => Navigator.of(context).pop(false),
///       child: const Text('Cancel'),
///     ),
///     RefractionButton(
///       variant: RefractionButtonVariant.destructive,
///       onPressed: () => Navigator.of(context).pop(true),
///       child: const Text('Delete'),
///     ),
///   ],
/// );
/// ```
class RefractionDialog {
  /// Pushes a Refraction-themed modal dialog onto the navigator.
  ///
  /// The dialog displays [title] and [content] using theme typography, and
  /// shows [actions] in the footer. If [actions] is null, a single
  /// outline-styled `Close` button is rendered. Content that may be taller
  /// than the screen belongs in a scroll view.
  ///
  /// [style] is the look of this one dialog, before the theme's own
  /// [RefractionDialogStyle].
  ///
  /// Returns a future that completes with the value passed to
  /// `Navigator.pop`, or `null` if dismissed by tapping the barrier (only
  /// possible when [barrierDismissible] is true).
  static Future<T?> show<T>({
    required BuildContext context,
    required Widget title,
    required Widget content,
    List<Widget>? actions,
    bool barrierDismissible = true,
    RefractionDialogStyle? style,
  }) {
    final resolved = RefractionComponentStyle.resolve(context, style);
    final data = RefractionTheme.of(context).data;
    return showOverlaySurface<T>(
      context: context,
      scrimColor: resolved?.scrimColor,
      barrierDismissible: barrierDismissible,
      transition: (animation, child) =>
          dialogTransition(data, animation, child),
      builder: (context) => DialogPanel(
        style: resolved,
        child: _DialogLayout(
          style: resolved,
          title: title,
          content: content,
          actions:
              actions ??
              [
                RefractionButton(
                  variant: RefractionButtonVariant.outline,
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Close'),
                ),
              ],
        ),
      ),
    );
  }
}

class _DialogLayout extends StatelessWidget {
  const _DialogLayout({
    required this.style,
    required this.title,
    required this.content,
    required this.actions,
  });

  final RefractionDialogStyle? style;
  final Widget title;
  final Widget content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    return IntrinsicWidth(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            // VoiceOver on iOS lands on the title by itself, and would say it
            // twice if it named the route too.
            namesRoute: defaultTargetPlatform != TargetPlatform.iOS,
            container: true,
            child: DefaultTextStyle(
              style: type.title
                  .copyWith(color: colors.popoverForeground)
                  .merge(style?.titleStyle),
              child: title,
            ),
          ),
          SizedBox(height: style?.titleGap ?? theme.spacingSm),
          Flexible(
            child: Semantics(
              container: true,
              explicitChildNodes: true,
              child: DefaultTextStyle(
                style: type.body
                    .copyWith(color: colors.mutedForeground)
                    .merge(style?.contentStyle),
                child: content,
              ),
            ),
          ),
          if (actions.isNotEmpty) ...[
            SizedBox(height: style?.actionsGap ?? theme.spacingXl),
            SurfaceActions(children: actions),
          ],
        ],
      ),
    );
  }
}
