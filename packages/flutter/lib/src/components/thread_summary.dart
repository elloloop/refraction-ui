import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../internal/focus_ring.dart';
import '../internal/press_look.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'avatar.dart';
import 'avatar_group.dart';

/// The height of a line of the words.
const double _lineHeight = 16;

/// A person who wrote in a thread, for a [RefractionThreadSummary].
@immutable
class RefractionThreadParticipant {
  /// The person's name. Its initials stand in for a missing picture.
  final String name;

  /// The address of the person's picture.
  final String? imageUrl;

  /// Creates a person who wrote in a thread.
  const RefractionThreadParticipant({required this.name, this.imageUrl});
}

/// The look of a [RefractionThreadSummary].
///
/// Its faces take a [RefractionAvatarStyle] and a [RefractionAvatarGroupStyle],
/// as every avatar does. What a field leaves out comes from the theme's tokens.
class RefractionThreadSummaryStyle
    extends RefractionComponentStyle<RefractionThreadSummaryStyle> {
  /// The fill. Defaults to none.
  final Color? background;

  /// The fill under the pointer, also between the faces.
  final Color? hoverBackground;

  /// The fill while it is held down.
  final Color? pressedBackground;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The least height.
  final double? minHeight;

  /// The room between the edge and the words.
  final EdgeInsetsGeometry? padding;

  /// The room between the faces, the label and the detail.
  final double? gap;

  /// The width and height of a face. 24 by default.
  final double? avatarSize;

  /// The label.
  final Color? foreground;

  /// The label, on top of the theme's caption. Its color is [foreground].
  final TextStyle? labelStyle;

  /// The detail, on top of the theme's caption.
  final TextStyle? detailStyle;

  /// The focus ring.
  final Color? focusRingColor;

  /// How long a change of color takes. By default the theme's motion duration;
  /// none at all for a person who asked for less motion.
  final Duration? duration;

  /// How much of it shows while it is disabled.
  final double? disabledOpacity;

  /// Creates a style. Everything is optional.
  const RefractionThreadSummaryStyle({
    this.background,
    this.hoverBackground,
    this.pressedBackground,
    this.borderRadius,
    this.minHeight,
    this.padding,
    this.gap,
    this.avatarSize,
    this.foreground,
    this.labelStyle,
    this.detailStyle,
    this.focusRingColor,
    this.duration,
    this.disabledOpacity,
  });

  @override
  RefractionThreadSummaryStyle merge(RefractionThreadSummaryStyle? other) {
    if (other == null) return this;
    return RefractionThreadSummaryStyle(
      background: background ?? other.background,
      hoverBackground: hoverBackground ?? other.hoverBackground,
      pressedBackground: pressedBackground ?? other.pressedBackground,
      borderRadius: borderRadius ?? other.borderRadius,
      minHeight: minHeight ?? other.minHeight,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      avatarSize: avatarSize ?? other.avatarSize,
      foreground: foreground ?? other.foreground,
      labelStyle: other.labelStyle?.merge(labelStyle) ?? labelStyle,
      detailStyle: other.detailStyle?.merge(detailStyle) ?? detailStyle,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      duration: duration ?? other.duration,
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
    );
  }
}

/// The line under a message that opens its thread: who answered, how many
/// answers there are, and when the last one came.
///
/// The whole line is one button.
///
/// ```dart
/// RefractionThreadSummary(
///   label: '12 replies',
///   detail: 'Last reply 2 hours ago',
///   participants: [
///     for (final person in thread.people)
///       RefractionThreadParticipant(name: person.name),
///   ],
///   onPressed: openThread,
/// )
/// ```
class RefractionThreadSummary extends StatelessWidget {
  /// The main words, such as "12 replies".
  final String label;

  /// More words after the label. In a narrow row they stand under it.
  final String? detail;

  /// Who wrote in the thread, the most important first.
  final List<RefractionThreadParticipant> participants;

  /// The most pictures to draw.
  final int maxAvatars;

  /// Opens the thread. Without it the line is disabled.
  final VoidCallback? onPressed;

  /// What a screen reader says in place of [label] and [detail].
  ///
  /// Keep the words that are seen in it, for a person who presses the line by
  /// saying them.
  final String? semanticLabel;

  /// The look of this one line. What it leaves out comes from the
  /// [RefractionThreadSummaryStyle] of the theme, and then from its tokens.
  final RefractionThreadSummaryStyle? style;

  /// Creates the line that opens a thread.
  const RefractionThreadSummary({
    super.key,
    required this.label,
    required this.onPressed,
    this.detail,
    this.participants = const [],
    this.maxAvatars = 3,
    this.semanticLabel,
    this.style,
  }) : assert(maxAvatars >= 0, 'maxAvatars must not be negative');

  static String? _given(String? text) =>
      text == null || text.trim().isEmpty ? null : text.trim();

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final RefractionThemeData(:colors) = theme;
    final role = theme.resolvedTypography.caption;
    final caption = role.copyWith(
      height: _lineHeight / (role.fontSize ?? 12),
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final style = RefractionComponentStyle.resolve(context, this.style);
    final faces = theme.componentStyle<RefractionAvatarGroupStyle>();

    final page = colors.background;
    final hoverFill = style?.hoverBackground ?? colors.muted;
    final pressedFill =
        style?.pressedBackground ??
        PressLook.fill(hoverFill, colors.foreground);
    final ink = style?.foreground ?? colors.primaryText;
    final quiet = colors.mutedForeground;
    final radius =
        style?.borderRadius ?? BorderRadius.circular(theme.buttonRadius);
    final gap = style?.gap ?? theme.spacingSm;

    final detail = this.detail?.trim() ?? '';
    final name =
        _given(semanticLabel) ??
        [
          for (final part in [label.trim(), detail])
            if (part.isNotEmpty) part,
        ].join(', ');

    return PressLook(
      onPressed: onPressed,
      builder: (context, hovered, focused, pressed) => Semantics(
        label: name,
        child: ExcludeSemantics(
          child: Opacity(
            opacity: onPressed == null
                ? style?.disabledOpacity ?? theme.disabledOpacity
                : 1,
            child: AnimatedContainer(
              duration: motionOf(context, style?.duration),
              curve: theme.motionCurve,
              constraints: BoxConstraints(minHeight: style?.minHeight ?? 32),
              padding:
                  style?.padding ??
                  EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: theme.spacingXs,
                  ),
              decoration: BoxDecoration(
                color: pressed
                    ? pressedFill
                    : hovered
                    ? hoverFill
                    : style?.background ?? hoverFill.withValues(alpha: 0),
                borderRadius: radius,
              ),
              foregroundDecoration: focusRing(
                shown: focused,
                color: style?.focusRingColor ?? colors.ring,
                width: theme.focusRingWidth,
                borderRadius: radius,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: gap,
                children: [
                  if (math.min(participants.length, maxAvatars) > 0)
                    RefractionAvatarGroup(
                      avatars: [
                        for (final person in participants.take(maxAvatars))
                          RefractionAvatar(
                            imageUrl: person.imageUrl,
                            fallbackText: person.name,
                          ),
                      ],
                      max: maxAvatars,
                      size: style?.avatarSize ?? 24,
                      style: RefractionAvatarGroupStyle(
                        // Without one it grows with the faces.
                        overlap: faces?.overlap,
                        gapColor: pressed
                            ? pressedFill
                            : hovered
                            ? hoverFill
                            : style?.background ?? faces?.gapColor ?? page,
                      ),
                    ),
                  Flexible(
                    child: Wrap(
                      spacing: gap,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          label,
                          style: caption
                              .copyWith(fontWeight: FontWeight.w500)
                              .merge(style?.labelStyle)
                              .copyWith(
                                color: ink,
                                decoration: hovered || pressed
                                    ? TextDecoration.underline
                                    : null,
                                decorationColor: ink,
                              ),
                        ),
                        if (detail.isNotEmpty)
                          Text(
                            detail,
                            style: caption
                                .copyWith(color: quiet)
                                .merge(style?.detailStyle),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
