import 'package:flutter/material.dart';

import '../internal/avatar_frame.dart';
import '../internal/initials.dart';
import '../theme/refraction_component_style.dart';
import 'presence_indicator.dart';

/// The sizes that have a name.
enum RefractionAvatarSize {
  /// 24 pixels, for a line of text.
  xs(24),

  /// 32 pixels.
  sm(32),

  /// 40 pixels.
  md(40),

  /// 48 pixels.
  lg(48),

  /// 64 pixels, for the head of a profile.
  xl(64);

  const RefractionAvatarSize(this.pixels);

  /// The width and height, unless a [RefractionAvatarStyle] says otherwise.
  final double pixels;
}

/// The outline of an avatar.
enum RefractionAvatarShape {
  /// A circle, for a person.
  circle,

  /// A square with rounded corners, for a team or a company.
  square,
}

/// The look of a [RefractionAvatar], also in a [RefractionAvatarGroup].
///
/// What a field leaves out comes from the theme's tokens.
class RefractionAvatarStyle
    extends RefractionComponentStyle<RefractionAvatarStyle> {
  /// The fill behind the initials.
  final Color? background;

  /// The initials or the icon.
  final Color? foreground;

  /// The hairline inside the edge.
  final Color? borderColor;

  /// The hairline's width.
  final double? borderWidth;

  /// The corners of a [RefractionAvatarShape.circle].
  final BorderRadius? borderRadius;

  /// The corners of a [RefractionAvatarShape.square].
  final BorderRadius? squareRadius;

  /// The width and height of an avatar that is given none, 40 unless you set it.
  final double? size;

  /// The look of single named sizes, before the fields that hold for all, such
  /// as a [size] of 28 and a [presenceSize] of 8 for the smallest.
  final Map<RefractionAvatarSize, RefractionAvatarStyle> sizes;

  /// The initials, on top of the theme's text. Their color is [foreground].
  /// Without a font size they are between 10 pixels in an avatar of 24 and 20
  /// in one of 64.
  final TextStyle? textStyle;

  /// The width and height of the presence dot. Defaults to a quarter of the
  /// avatar's. Its colors are those of a [RefractionPresenceIndicatorStyle].
  final double? presenceSize;

  /// The corners of the presence dot. Without them it is a circle.
  final BorderRadius? presenceRadius;

  /// The outline of the presence dot, which parts it from the avatar: the color
  /// of the surface the avatar is on.
  final Color? presenceBorderColor;

  /// The width of that outline. It stands around the dot.
  final double? presenceBorderWidth;

  /// Creates a style. Everything is optional.
  const RefractionAvatarStyle({
    this.background,
    this.foreground,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.squareRadius,
    this.size,
    this.sizes = const {},
    this.textStyle,
    this.presenceSize,
    this.presenceRadius,
    Color? presenceBorderColor,
    double? presenceBorderWidth,
    @Deprecated('Use presenceBorderColor') Color? presenceGapColor,
    @Deprecated('Use presenceBorderWidth') double? presenceGapWidth,
  }) : presenceBorderColor = presenceBorderColor ?? presenceGapColor,
       presenceBorderWidth = presenceBorderWidth ?? presenceGapWidth;

  /// The old name of [presenceBorderColor].
  @Deprecated('Use presenceBorderColor')
  Color? get presenceGapColor => presenceBorderColor;

  /// The old name of [presenceBorderWidth].
  @Deprecated('Use presenceBorderWidth')
  double? get presenceGapWidth => presenceBorderWidth;

  @override
  RefractionAvatarStyle merge(RefractionAvatarStyle? other) {
    if (other == null) return this;
    return RefractionAvatarStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      squareRadius: squareRadius ?? other.squareRadius,
      size: size ?? other.size,
      sizes: {
        ...other.sizes,
        for (final MapEntry(:key, :value) in sizes.entries)
          key: value.merge(other.sizes[key]),
      },
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      presenceSize: presenceSize ?? other.presenceSize,
      presenceRadius: presenceRadius ?? other.presenceRadius,
      presenceBorderColor: presenceBorderColor ?? other.presenceBorderColor,
      presenceBorderWidth: presenceBorderWidth ?? other.presenceBorderWidth,
    );
  }

  /// The style of an avatar of a named [size]: the corrections for that size,
  /// then the fields that hold for every size.
  RefractionAvatarStyle of(RefractionAvatarSize? size) =>
      sizes[size]?.merge(this) ?? this;
}

/// A circular profile image with a graceful text fallback.
///
/// Renders the network image at [imageUrl]; if the URL is null, and until the
/// image is there, the initials of [fallbackText] are displayed on a muted
/// background.
///
/// Mirrors the shadcn-ui `Avatar` primitive shipped in the React and
/// Astro Refraction UI packages.
///
/// ```dart
/// RefractionAvatar(
///   imageUrl: 'https://example.com/jane.png',
///   fallbackText: 'Jane Doe',
///   size: 48,
/// )
/// ```
///
/// Where no name stands beside the avatar, give it a [semanticLabel]: a screen
/// reader then says that name and the [presence], as in "Jane Doe (Away)".
///
/// To stack several avatars together, use [RefractionAvatarGroup].
class RefractionAvatar extends StatelessWidget {
  /// Network URL of the avatar image. If null or unloadable, the
  /// initials fallback is shown.
  final String? imageUrl;

  /// The name the fallback initials come from.
  ///
  /// They are the first letters of its first and its last word, uppercased:
  /// `"Jane Doe"` displays `"JD"`, and `"Ada"` displays `"A"`. Two capitals, such
  /// as `"JD"`, are initials already and stay as they are.
  final String fallbackText;

  /// Stands in place of the initials, such as `Icon(Icons.groups)` for a team.
  /// A screen reader then says [fallbackText].
  final Widget? icon;

  /// Shows a dot at the lower corner.
  final RefractionPresenceStatus? presence;

  /// The words a screen reader has for [presence], such as in another language.
  /// Defaults to those of a [RefractionPresenceIndicator].
  final String? presenceLabel;

  /// What a screen reader calls the avatar; the [presence] joins it. Without it
  /// the initials are read out, and the presence apart from them.
  final String? semanticLabel;

  /// A circle for a person, or a square with rounded corners for a team or a
  /// company.
  final RefractionAvatarShape shape;

  /// Corner radius applied to the container, in logical pixels.
  ///
  /// Defaults to that of [style] for the [shape].
  final double? radius;

  /// Width and height of the avatar in logical pixels. It wins over
  /// [sizeName]. Without either, that of [style] holds, and then [defaultSize].
  final double? size;

  /// The size by its name: 24, 32, 40, 48 or 64 pixels, unless the style says
  /// otherwise.
  final RefractionAvatarSize? sizeName;

  /// The look of this one avatar. What it leaves out comes from the
  /// [RefractionAvatarStyle] of the theme, and then from its tokens.
  final RefractionAvatarStyle? style;

  /// The width and height of an avatar that is given none.
  static const double defaultSize = 40;

  /// Creates a [RefractionAvatar].
  ///
  /// [fallbackText] is required because it is used both as the visible
  /// fallback and (typically) for accessibility.
  const RefractionAvatar({
    super.key,
    this.imageUrl,
    required this.fallbackText,
    this.icon,
    this.presence,
    this.presenceLabel,
    this.semanticLabel,
    this.shape = RefractionAvatarShape.circle,
    this.radius,
    this.size,
    this.sizeName,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final look = AvatarLook.of(
      context,
      style: style,
      size: size,
      sizeName: sizeName,
    );
    final corners = look.corners(context, shape: shape, radius: radius);
    final initials = initialsOf(fallbackText);
    final label = semanticLabel;

    Widget avatar = AvatarFrame(
      size: look.size,
      borderRadius: corners,
      style: look.style,
      text: initials.isEmpty ? '?' : initials,
      icon: icon == null
          ? null
          : Semantics(
              label: fallbackText,
              child: ExcludeSemantics(child: icon),
            ),
      imageUrl: imageUrl,
    );
    if (presence case final presence?) {
      final inset = look.presenceInset(corners);
      avatar = Stack(
        clipBehavior: Clip.none,
        children: [
          avatar,
          PositionedDirectional(
            bottom: inset,
            end: inset,
            child: AvatarPresence(
              status: presence,
              label: presenceLabel,
              look: look,
            ),
          ),
        ],
      );
    }
    if (label == null) return avatar;

    return Semantics(
      container: true,
      image: true,
      label: AvatarPresence.join(label, presence, presenceLabel),
      child: ExcludeSemantics(child: avatar),
    );
  }
}
