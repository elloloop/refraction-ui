import 'package:flutter/material.dart';

import '../internal/overlay_surface.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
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

  /// Its text.
  final Color? foreground;

  /// How wide the dialog is where there is room.
  final double? maxWidth;

  /// The room between the dialog and the edges of the screen.
  final EdgeInsets? margin;

  /// The room inside the dialog.
  final EdgeInsetsGeometry? padding;

  /// The title, on top of the theme's title text.
  final TextStyle? titleStyle;

  /// The description, on top of the theme's body text. Content that has no
  /// description beside it looks like one.
  final TextStyle? descriptionStyle;

  /// The text of the content, on top of the theme's body text.
  final TextStyle? contentStyle;

  /// The room between the title and the description.
  final double? titleGap;

  /// The room between the heading, the content and the actions.
  final double? gap;

  /// The room above the actions.
  @Deprecated('Use gap')
  final double? actionsGap;

  /// The room between the actions.
  final double? footerGap;

  /// How long it takes to appear.
  final Duration? duration;

  /// Creates a style. Everything is optional.
  const RefractionDialogStyle({
    this.scrimColor,
    this.background,
    this.foreground,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.maxWidth,
    this.margin,
    this.padding,
    this.titleStyle,
    this.descriptionStyle,
    this.contentStyle,
    this.titleGap,
    this.gap,
    @Deprecated('Use gap') this.actionsGap,
    this.footerGap,
    this.duration,
  });

  @override
  RefractionDialogStyle merge(RefractionDialogStyle? other) {
    if (other == null) return this;
    return RefractionDialogStyle(
      scrimColor: scrimColor ?? other.scrimColor,
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      maxWidth: maxWidth ?? other.maxWidth,
      margin: margin ?? other.margin,
      padding: padding ?? other.padding,
      titleStyle: other.titleStyle?.merge(titleStyle) ?? titleStyle,
      descriptionStyle:
          other.descriptionStyle?.merge(descriptionStyle) ?? descriptionStyle,
      contentStyle: other.contentStyle?.merge(contentStyle) ?? contentStyle,
      titleGap: titleGap ?? other.titleGap,
      gap: gap ?? other.gap,
      // ignore: deprecated_member_use_from_same_package
      actionsGap: actionsGap ?? other.actionsGap,
      footerGap: footerGap ?? other.footerGap,
      duration: duration ?? other.duration,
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
///   description: const Text('This action cannot be undone.'),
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
  /// The dialog displays [title] and, under it, a [description] in muted text;
  /// then come the [content], such as the fields of a form, and the [actions].
  /// A [Text] as content without a description stands and looks like one. If
  /// [actions] is null, a single outline-styled button is rendered that says
  /// [closeLabel]. In a window less than 640 wide the actions are one above
  /// the other, with the last one, which is the main one, first.
  ///
  /// Content that is taller than the room there is scrolls. Pass [scrollable]
  /// as false for content that scrolls by itself, such as a [ListView].
  ///
  /// A press on the page beside it closes the dialog when
  /// [barrierDismissible]. Escape closes it too, whatever that says, unless
  /// [closeOnEscape] is false.
  ///
  /// [style] is the look of this one dialog, before the theme's own
  /// [RefractionDialogStyle].
  ///
  /// Returns a future that completes with the value passed to
  /// `Navigator.pop`, or `null` if dismissed in one of those two ways.
  static Future<T?> show<T>({
    required BuildContext context,
    required Widget title,
    Widget? description,
    Widget? content,
    List<Widget>? actions,
    bool barrierDismissible = true,
    bool? closeOnEscape,
    String closeLabel = 'Close',
    bool scrollable = true,
    RefractionDialogStyle? style,
  }) {
    final resolved = RefractionComponentStyle.resolve(context, style);
    final data = RefractionTheme.of(context).data;
    return showOverlaySurface<T>(
      context: context,
      scrimColor: resolved?.scrimColor,
      barrierDismissible: barrierDismissible,
      closeOnEscape: closeOnEscape,
      duration: resolved?.duration,
      transition: (animation, child) =>
          dialogTransition(data, animation, child),
      builder: (context) => DialogPanel(
        style: resolved,
        child: _DialogLayout(
          style: resolved,
          title: title,
          description: description,
          content: content,
          scrollable: scrollable,
          actions:
              actions ??
              [
                RefractionButton(
                  variant: RefractionButtonVariant.outline,
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(closeLabel),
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
    required this.description,
    required this.content,
    required this.scrollable,
    required this.actions,
  });

  final RefractionDialogStyle? style;
  final Widget title;
  final Widget? description;
  final Widget? content;
  final bool scrollable;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final RefractionThemeData(:colors, resolvedTypography: type) =
        context.refractionTheme;
    final gap = style?.gap ?? 20;
    final plain = description == null && content is Text;
    final narrow = MediaQuery.sizeOf(context).width < 640;
    final heading = SurfaceHeading(
      title: title,
      description: description,
      foreground: style?.foreground,
      titleStyle: style?.titleStyle,
      descriptionStyle: style?.descriptionStyle,
      gap: style?.titleGap,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (content case final content?) ...[
          heading,
          SizedBox(height: plain ? style?.titleGap ?? 6 : gap),
          Flexible(
            child: Semantics(
              container: true,
              explicitChildNodes: true,
              child: DefaultTextStyle(
                textAlign: plain && narrow ? TextAlign.center : null,
                style: type.body
                    .copyWith(
                      color: plain
                          ? colors.mutedForeground
                          : style?.foreground ?? colors.popoverForeground,
                    )
                    .merge(plain ? style?.descriptionStyle : null)
                    .merge(style?.contentStyle),
                child: scrollable ? SurfaceScroll(child: content) : content,
              ),
            ),
          ),
        ] else
          Flexible(child: SurfaceScroll(child: heading)),
        if (actions.isNotEmpty) ...[
          // ignore: deprecated_member_use_from_same_package
          SizedBox(height: style?.actionsGap ?? gap),
          SurfaceActions(gap: style?.footerGap, children: actions),
        ],
      ],
    );
  }
}
