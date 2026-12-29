import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../internal/avatar_frame.dart';
import '../internal/focus_ring.dart';
import '../internal/initials.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'avatar.dart';
import '../internal/line_icons.dart';

/// Participant model for [RefractionAudioRoom].
class RefractionAudioParticipant {
  /// Unique participant identifier.
  final String id;

  /// Display name shown below the orb.
  final String name;

  /// Optional avatar image URL. Falls back to initials when absent.
  final String? avatarUrl;

  /// Whether this participant is currently speaking.
  final bool speaking;

  /// Whether this participant's microphone is muted.
  final bool muted;

  /// Whether this participant has raised their hand.
  final bool handRaised;

  /// Creates an [RefractionAudioParticipant].
  const RefractionAudioParticipant({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.speaking = false,
    this.muted = false,
    this.handRaised = false,
  });
}

/// The look of a [RefractionAudioRoom] and a [RefractionSpeakingOrb]. What a
/// field leaves out comes from the theme's tokens.
///
/// An orb is an avatar with its states around it, so [avatar], and then the
/// theme's [RefractionAvatarStyle], gives its fill, initials and corners.
class RefractionAudioRoomStyle
    extends RefractionComponentStyle<RefractionAudioRoomStyle> {
  /// The room around the people.
  final EdgeInsetsGeometry? padding;

  /// The room between two people in a row.
  final double? gap;

  /// The room between two rows.
  final double? rowGap;

  /// The width a person takes, name included.
  final double? itemWidth;

  /// The width and height of an orb.
  final double? orbSize;

  /// The orb itself. Its initials are three tenths of the orb high, unless the
  /// text style here has a size.
  final RefractionAvatarStyle? avatar;

  /// The ring around whoever speaks. Defaults to [RefractionColors.primary].
  final Color? speakingColor;

  /// The width of that ring.
  final double? speakingBorderWidth;

  /// The glow outside that ring. Defaults to a fifth of [speakingColor].
  final Color? speakingGlowColor;

  /// The name below an orb.
  final TextStyle? nameStyle;

  /// The width and height of the badges.
  final double? badgeSize;

  /// The corners of the badges. Defaults to fully round.
  final BorderRadius? badgeRadius;

  /// The gap around a badge: the color of the surface the room is on. Defaults
  /// to [RefractionColors.background].
  final Color? badgeBorderColor;

  /// The badge of a muted microphone. Defaults to
  /// [RefractionColors.destructive].
  final Color? mutedBadgeColor;

  /// Its icon.
  final Color? mutedBadgeForeground;

  /// The badge of a raised hand. Defaults to [RefractionColors.warning].
  final Color? handBadgeColor;

  /// Its icon.
  final Color? handBadgeForeground;

  /// How long the ring takes to appear. Defaults to 300 milliseconds.
  final Duration? duration;

  /// Creates a style. Everything is optional.
  const RefractionAudioRoomStyle({
    this.padding,
    this.gap,
    this.rowGap,
    this.itemWidth,
    this.orbSize,
    this.avatar,
    this.speakingColor,
    this.speakingBorderWidth,
    this.speakingGlowColor,
    this.nameStyle,
    this.badgeSize,
    this.badgeRadius,
    this.badgeBorderColor,
    this.mutedBadgeColor,
    this.mutedBadgeForeground,
    this.handBadgeColor,
    this.handBadgeForeground,
    this.duration,
  });

  @override
  RefractionAudioRoomStyle merge(RefractionAudioRoomStyle? other) {
    if (other == null) return this;
    return RefractionAudioRoomStyle(
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      rowGap: rowGap ?? other.rowGap,
      itemWidth: itemWidth ?? other.itemWidth,
      orbSize: orbSize ?? other.orbSize,
      avatar: avatar?.merge(other.avatar) ?? other.avatar,
      speakingColor: speakingColor ?? other.speakingColor,
      speakingBorderWidth: speakingBorderWidth ?? other.speakingBorderWidth,
      // A new ring does not keep the glow of the old one.
      speakingGlowColor:
          speakingGlowColor ??
          (speakingColor == null ? other.speakingGlowColor : null),
      nameStyle: other.nameStyle?.merge(nameStyle) ?? nameStyle,
      badgeSize: badgeSize ?? other.badgeSize,
      badgeRadius: badgeRadius ?? other.badgeRadius,
      badgeBorderColor: badgeBorderColor ?? other.badgeBorderColor,
      mutedBadgeColor: mutedBadgeColor ?? other.mutedBadgeColor,
      mutedBadgeForeground: mutedBadgeForeground ?? other.mutedBadgeForeground,
      handBadgeColor: handBadgeColor ?? other.handBadgeColor,
      handBadgeForeground: handBadgeForeground ?? other.handBadgeForeground,
      duration: duration ?? other.duration,
    );
  }
}

/// A circular avatar for one audio-room participant.
///
/// Features an animated speaking ring, mic-muted badge, and hand-raised badge.
/// The ring and its glow lie around the orb and take no room, so nothing moves
/// when somebody starts to speak. A screen reader says the name and then the
/// states.
class RefractionSpeakingOrb extends StatelessWidget {
  /// Participant display name; used for initials and accessibility label.
  final String name;

  /// Optional avatar image URL.
  final String? avatarUrl;

  /// Whether this participant is actively speaking.
  final bool speaking;

  /// Whether this participant is muted.
  final bool muted;

  /// Whether this participant has raised their hand.
  final bool handRaised;

  /// The look of this one orb. What it leaves out comes from the
  /// [RefractionAudioRoomStyle] of the theme, and then from its tokens.
  final RefractionAudioRoomStyle? style;

  /// Creates a [RefractionSpeakingOrb].
  const RefractionSpeakingOrb({
    super.key,
    required this.name,
    this.avatarUrl,
    this.speaking = false,
    this.muted = false,
    this.handRaised = false,
    this.style,
  });

  static const double _size = 80;

  /// The share of the orb that the initials are high.
  static const double _textScale = 0.3;

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final colors = theme.colors;
    final look = RefractionComponentStyle.resolve(context, style);
    final avatar = RefractionComponentStyle.resolve(context, look?.avatar);
    final size = look?.orbSize ?? avatar?.size ?? _size;
    final corners =
        avatar?.borderRadius ?? BorderRadius.circular(theme.avatarRadius);

    final ringColor = look?.speakingColor ?? colors.primary;
    final ringWidth = look?.speakingBorderWidth ?? 3;
    // The gap between the picture and the ring.
    const gap = 2.0;
    final reach = Radius.circular(gap + ringWidth);
    final motion = motionOf(
      context,
      look?.duration ?? const Duration(milliseconds: 300),
    );

    Widget badge(RefractionIconShape icon, Color fill, Color ink) {
      final badgeSize = look?.badgeSize ?? 24;
      return Container(
        width: badgeSize,
        height: badgeSize,
        decoration: BoxDecoration(
          color: fill,
          borderRadius:
              look?.badgeRadius ?? BorderRadius.circular(theme.radiusPill),
          border: Border.all(
            color: look?.badgeBorderColor ?? colors.background,
            width: 2,
            strokeAlign: BorderSide.strokeAlignOutside,
          ),
        ),
        alignment: Alignment.center,
        child: RefractionIcon(icon, size: badgeSize * 0.6, color: ink),
      );
    }

    return Semantics(
      container: true,
      image: true,
      label: [
        name,
        if (speaking) 'Speaking',
        if (muted) 'Muted',
        if (handRaised) 'Hand raised',
      ].join(', '),
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                left: -gap - ringWidth,
                top: -gap - ringWidth,
                right: -gap - ringWidth,
                bottom: -gap - ringWidth,
                child: AnimatedScale(
                  scale: speaking ? 1 : 0.9,
                  duration: motion,
                  curve: theme.motionCurve,
                  child: AnimatedOpacity(
                    opacity: speaking ? 1 : 0,
                    duration: motion,
                    curve: theme.motionCurve,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: corners + BorderRadius.all(reach),
                        border: Border.all(color: ringColor, width: ringWidth),
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: corners + BorderRadius.all(reach),
                          border: Border.all(
                            color:
                                look?.speakingGlowColor ??
                                ringColor.withValues(alpha: 0.2),
                            width: 4,
                            strokeAlign: BorderSide.strokeAlignOutside,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              AvatarFrame(
                size: size,
                style: (avatar ?? const RefractionAvatarStyle()).merge(
                  RefractionAvatarStyle(
                    textStyle: TextStyle(fontSize: size * _textScale),
                  ),
                ),
                text: initialsOf(name),
                imageUrl: avatarUrl,
              ),
              if (muted)
                PositionedDirectional(
                  bottom: 0,
                  end: 0,
                  child: badge(
                    RefractionIcons.roomMicOff,
                    look?.mutedBadgeColor ?? colors.destructive,
                    look?.mutedBadgeForeground ?? colors.destructiveForeground,
                  ),
                ),
              if (handRaised)
                PositionedDirectional(
                  top: 0,
                  end: 0,
                  child: badge(
                    RefractionIcons.roomHand,
                    look?.handBadgeColor ?? colors.warning,
                    look?.handBadgeForeground ?? colors.warningForeground,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Rows of [RefractionSpeakingOrb]s for an audio-only meeting.
///
/// One person stands alone, up to four stand in twos, up to nine in threes and
/// more in fours; where the room is narrow, fewer stand in a row. It fills the
/// height it is given and scrolls when the people do not fit.
class RefractionAudioRoom extends StatelessWidget {
  /// List of participants to render as speaking orbs.
  final List<RefractionAudioParticipant> participants;

  /// What the room is called for a screen reader, such as the subject of the
  /// talk.
  final String semanticLabel;

  /// The look of this one room. What it leaves out comes from the
  /// [RefractionAudioRoomStyle] of the theme, and then from its tokens.
  final RefractionAudioRoomStyle? style;

  /// Creates a [RefractionAudioRoom].
  const RefractionAudioRoom({
    super.key,
    required this.participants,
    this.semanticLabel = 'Audio room',
    this.style,
  });

  static int _orbColumns(int count) {
    if (count <= 1) return 1;
    if (count <= 4) return 2;
    if (count <= 9) return 3;
    return 4;
  }

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final type = theme.resolvedTypography;
    final look = RefractionComponentStyle.resolve(context, style);
    final gap = look?.gap ?? theme.spacingSm;
    final padding =
        (look?.padding ??
                EdgeInsets.symmetric(
                  horizontal: theme.spacingLg,
                  vertical: theme.spacingXl,
                ))
            .resolve(Directionality.of(context));

    // An id that comes twice still gives each of the two a key of its own.
    final seen = <String, int>{};
    final keys = [
      for (final one in participants)
        ValueKey((one.id, seen[one.id] = (seen[one.id] ?? 0) + 1)),
    ];

    Widget person(int index, double width) => SizedBox(
      key: keys[index],
      width: width,
      child: Column(
        spacing: theme.spacingLg,
        children: [
          RefractionSpeakingOrb(
            name: participants[index].name,
            avatarUrl: participants[index].avatarUrl,
            speaking: participants[index].speaking,
            muted: participants[index].muted,
            handRaised: participants[index].handRaised,
            style: style,
          ),
          // The orb has said the name.
          ExcludeSemantics(
            child: _Name(
              participants[index].name,
              width: width,
              style: type.body
                  .copyWith(
                    fontWeight: type.label.fontWeight,
                    color: theme.colors.foreground,
                    height: 20 / 14,
                  )
                  .merge(look?.nameStyle),
            ),
          ),
        ],
      ),
    );

    return Semantics(
      container: true,
      label: semanticLabel,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final room = math.max(0.0, constraints.maxWidth - padding.horizontal);
          final width = math.min(look?.itemWidth ?? 104, room);
          final fitting = width == 0 ? 1 : (room + gap) ~/ (width + gap);
          final columns = math.max(
            1,
            math.min(_orbColumns(participants.length), fitting),
          );
          return ListView.separated(
            padding: padding,
            // Where there is no height to fill, as in a column that scrolls, it
            // is as high as its people.
            shrinkWrap: !constraints.hasBoundedHeight,
            itemCount: (participants.length / columns).ceil(),
            separatorBuilder: (_, _) =>
                SizedBox(height: look?.rowGap ?? theme.spacingXl),
            itemBuilder: (context, row) => Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: gap,
              children: [
                for (
                  var index = row * columns;
                  index < math.min((row + 1) * columns, participants.length);
                  index++
                )
                  person(index, width),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// A name under an orb, on two lines at most, which are about as long as each
/// other.
class _Name extends StatelessWidget {
  const _Name(this.name, {required this.width, required this.style});

  final String name;

  /// The room there is for it.
  final double width;
  final TextStyle style;

  static const int _lines = 2;

  /// The least width that needs no more lines than [width] does, and breaks no
  /// word that was whole there.
  double _balanced(BuildContext context) {
    final painter = TextPainter(
      text: TextSpan(
        text: name,
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: _lines,
    )..layout(maxWidth: width);
    final lines = painter.computeLineMetrics().length;
    var (narrow, wide) = (math.min(painter.minIntrinsicWidth, width), width);
    if (lines > 1 && !painter.didExceedMaxLines) {
      // Down to half a pixel.
      while (wide - narrow > 0.5) {
        final middle = (narrow + wide) / 2;
        painter.layout(maxWidth: middle);
        if (painter.didExceedMaxLines ||
            painter.computeLineMetrics().length > lines) {
          narrow = middle;
        } else {
          wide = middle;
        }
      }
    }
    painter.dispose();
    return wide;
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: _balanced(context),
    child: Text(
      name,
      maxLines: _lines,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: style,
    ),
  );
}
