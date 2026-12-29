import 'package:flutter/material.dart';

import '../internal/key_display.dart';
import '../internal/shortcut_keys.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'keycap.dart';

/// The look of a [RefractionShortcutBadge], down to the pixel. What a field
/// leaves out comes from the theme's tokens.
class RefractionKeyboardShortcutStyle
    extends RefractionComponentStyle<RefractionKeyboardShortcutStyle> {
  /// The fill of a badge.
  final Color? background;

  /// The keys.
  final Color? foreground;

  /// The outline of a badge.
  final Color? borderColor;

  /// The outline's width of a badge. `0` draws none.
  final double? borderWidth;

  /// The corners of a badge.
  final BorderRadius? borderRadius;

  /// The height of a badge, and its least width.
  final double? height;

  /// The room around the keys in a badge.
  final EdgeInsetsGeometry? padding;

  /// The room between a key and the plus sign beside it.
  final double? gap;

  /// The keys, on top of the theme's caption. Their color is [foreground].
  final TextStyle? textStyle;

  /// The plus sign between two keys.
  final Color? separatorColor;

  /// Creates a style. Everything is optional.
  const RefractionKeyboardShortcutStyle({
    this.background,
    this.foreground,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.height,
    this.padding,
    this.gap,
    this.textStyle,
    this.separatorColor,
  });

  @override
  RefractionKeyboardShortcutStyle merge(
    RefractionKeyboardShortcutStyle? other,
  ) {
    if (other == null) return this;
    return RefractionKeyboardShortcutStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      height: height ?? other.height,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      separatorColor: separatorColor ?? other.separatorColor,
    );
  }
}

/// The keys of a shortcut, for a menu, a tooltip or a button: `⌘K` in one badge
/// on an Apple keyboard, and a badge for each key on any other.
///
/// It is a picture beside the control that the keys act on, so a screen reader
/// does not say it unless it has a [semanticLabel].
///
/// ```dart
/// RefractionShortcutBadge(keys: ['Mod', 'K'])
/// ```
///
/// See also:
///
///  * [RefractionShortcutListener], which listens for the keys.
///  * [RefractionKeycap], a single key as it is on a keyboard.
class RefractionShortcutBadge extends StatelessWidget {
  /// The keys, as in `['Mod', 'K']`. `Mod` is Command on an Apple keyboard and
  /// Ctrl on any other.
  final List<String> keys;

  /// Whose keyboard, by default the one the app runs on.
  final RefractionKeyPlatform? platform;

  /// What a screen reader says, where the keys are all there is to read.
  final String? semanticLabel;

  /// The look of this one shortcut, before the theme's own shortcut style.
  final RefractionKeyboardShortcutStyle? style;

  /// Creates the picture of a shortcut.
  const RefractionShortcutBadge({
    super.key,
    required this.keys,
    this.platform,
    this.semanticLabel,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final apple =
        (platform ?? RefractionKeyPlatform.current) ==
        RefractionKeyPlatform.apple;
    final display = apple ? appleKeyDisplay : otherKeyDisplay;
    final printed = [
      for (final key in keys.map((word) => keyOf(word, apple: apple)))
        display[key] ?? key,
    ];
    final caption = data.resolvedTypography.caption;
    final text = caption
        .copyWith(
          fontWeight: FontWeight.w500,
          height: 1,
          leadingDistribution: TextLeadingDistribution.even,
          // Signs that touch are hard to tell apart.
          letterSpacing: caption.fontSize! * 0.025,
        )
        .merge(style?.textStyle)
        .copyWith(color: style?.foreground ?? data.colors.mutedForeground);

    return Semantics(
      label: semanticLabel,
      image: semanticLabel == null ? null : true,
      excludeSemantics: true,
      child: apple
          ? _badge(data, printed.join(), text, style)
          : Wrap(
              spacing: style?.gap ?? data.spacingXs,
              runSpacing: style?.gap ?? data.spacingXs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final (index, key) in printed.indexed) ...[
                  if (index > 0)
                    Text(
                      '+',
                      style: text.copyWith(
                        color:
                            style?.separatorColor ??
                            data.colors.mutedForeground,
                        letterSpacing: 0,
                      ),
                    ),
                  _badge(data, key, text, style),
                ],
              ],
            ),
    );
  }

  Widget _badge(
    RefractionThemeData data,
    String keys,
    TextStyle text,
    RefractionKeyboardShortcutStyle? style,
  ) {
    final height = style?.height ?? 20;
    // Without an outline the badge vanishes on a muted surface, so also a
    // theme that draws none has one here.
    final borderWidth = style?.borderWidth ?? data.lineWidth;
    return Container(
      constraints: BoxConstraints(minWidth: height, minHeight: height),
      padding: style?.padding ?? const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        color: style?.background ?? data.colors.muted,
        border: borderWidth > 0
            ? Border.all(
                color:
                    style?.borderColor ??
                    data.colors.mutedForeground.withValues(alpha: 0.25),
                width: borderWidth,
              )
            : null,
        borderRadius:
            style?.borderRadius ??
            // A round theme would make so small a box a pill.
            BorderRadius.circular((data.borderRadius - 2).clamp(0, 6)),
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Text(keys, style: text, softWrap: false),
      ),
    );
  }
}

/// The picture of a shortcut, by its older name. A screen reader says the names
/// of its keys, as in "Command K".
@Deprecated('Use RefractionShortcutBadge.')
class RefractionKeyboardShortcut extends StatelessWidget {
  /// The keys, as in `['Mod', 'K']`.
  final List<String> keys;

  /// Whether to use the signs of an Apple keyboard on Apple platforms.
  final bool platformAware;

  /// Whether to show an Apple keyboard, whatever the app runs on.
  final bool? forceMacDisplay;

  /// The look of this one shortcut, before the theme's own shortcut style.
  final RefractionKeyboardShortcutStyle? style;

  /// Creates the picture of a shortcut.
  const RefractionKeyboardShortcut({
    super.key,
    required this.keys,
    this.platformAware = true,
    this.forceMacDisplay,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final apple =
        platformAware &&
        (forceMacDisplay ??
            RefractionKeyPlatform.current == RefractionKeyPlatform.apple);
    return RefractionShortcutBadge(
      keys: keys,
      platform: apple
          ? RefractionKeyPlatform.apple
          : RefractionKeyPlatform.other,
      semanticLabel: spokenShortcut(keys, apple: apple),
      style: style,
    );
  }
}
