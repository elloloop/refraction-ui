import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import '../internal/over_media.dart';
import '../internal/video_tile_name.dart';

/// Microphone states for a participant in a [RefractionVideoTile].
enum RefractionVideoTileMicState {
  /// Microphone is active and capturing audio.
  on,

  /// Microphone is muted.
  muted,
}

/// The words a [RefractionVideoTile] shows and says.
class RefractionVideoTileLabels {
  /// Said for a muted microphone.
  final String muted;

  /// Said while the participant speaks.
  final String speaking;

  /// Said for a raised hand.
  final String handRaised;

  /// Said for a pinned tile.
  final String pinned;

  /// Added to the name of a shared screen.
  final String screenShare;

  /// Creates the words of a tile.
  const RefractionVideoTileLabels({
    this.muted = 'Microphone muted',
    this.speaking = 'Speaking',
    this.handRaised = 'Hand raised',
    this.pinned = 'Pinned',
    this.screenShare = 'Presenting',
  });
}

/// The look of a [RefractionVideoTile], also in a grid and on a stage. What a
/// field leaves out comes from the theme's tokens.
///
/// What lies on the picture has a fill of its own by default, so that it reads
/// on a light picture and on a dark one. Keep that when you change it.
///
/// ```dart
/// RefractionThemeData.light().copyWith(
///   componentStyles: [
///     RefractionVideoTileStyle(
///       borderRadius: BorderRadius.circular(20),
///       nameRadius: BorderRadius.circular(999),
///     ),
///   ],
/// )
/// ```
class RefractionVideoTileStyle
    extends RefractionComponentStyle<RefractionVideoTileStyle> {
  /// The fill behind the avatar. Defaults to [RefractionColors.muted].
  final Color? background;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The width of the edge of a tile that is speaking or pinned.
  final double? edgeWidth;

  /// The edge while the participant speaks. Defaults to
  /// [RefractionColors.success].
  final Color? speakingEdgeColor;

  /// The edge of a pinned tile. Defaults to [RefractionColors.primary].
  final Color? pinnedEdgeColor;

  /// The avatar of a tile without a picture. Give it a size to stop it from
  /// growing with the tile.
  final RefractionAvatarStyle? avatar;

  /// The fill behind the name, and behind the badges that are given none.
  final Color? nameBackground;

  /// The name.
  final TextStyle? nameStyle;

  /// The corners around the name.
  final BorderRadius? nameRadius;

  /// The room beside the name.
  final double? namePadding;

  /// The size of the marks beside the name, and in the badges. Without it a
  /// badge's mark grows with [badgeSize].
  final double? iconSize;

  /// The mark of a participant who speaks.
  final Color? speakingColor;

  /// The mark of a muted microphone.
  final Color? mutedColor;

  /// The height of the badges at the top: the pin, the raised hand and the
  /// reaction.
  final double? badgeSize;

  /// The corners of the badges. Defaults to fully round.
  final BorderRadius? badgeRadius;

  /// The fill of the pin and of the reaction.
  final Color? badgeBackground;

  /// The pin.
  final Color? badgeForeground;

  /// The fill of the raised hand. Defaults to [RefractionColors.warning].
  final Color? handBackground;

  /// The raised hand.
  final Color? handForeground;

  /// The shadow of what lies on the picture. An empty list leaves it flat.
  final List<BoxShadow>? shadow;

  /// A ghost [RefractionIconButton] in the tile's menu.
  final RefractionIconButtonStyle? menuButton;

  /// The time the edge takes to come and go. Defaults to the theme's
  /// [RefractionThemeData.motionDuration].
  final Duration? duration;

  /// Creates a style. Everything is optional.
  const RefractionVideoTileStyle({
    this.background,
    this.borderRadius,
    this.edgeWidth,
    this.speakingEdgeColor,
    this.pinnedEdgeColor,
    this.avatar,
    this.nameBackground,
    this.nameStyle,
    this.nameRadius,
    this.namePadding,
    this.iconSize,
    this.speakingColor,
    this.mutedColor,
    this.badgeSize,
    this.badgeRadius,
    this.badgeBackground,
    this.badgeForeground,
    this.handBackground,
    this.handForeground,
    this.shadow,
    this.menuButton,
    this.duration,
  });

  @override
  RefractionVideoTileStyle merge(RefractionVideoTileStyle? other) {
    if (other == null) return this;
    return RefractionVideoTileStyle(
      background: background ?? other.background,
      borderRadius: borderRadius ?? other.borderRadius,
      edgeWidth: edgeWidth ?? other.edgeWidth,
      speakingEdgeColor: speakingEdgeColor ?? other.speakingEdgeColor,
      pinnedEdgeColor: pinnedEdgeColor ?? other.pinnedEdgeColor,
      avatar: avatar?.merge(other.avatar) ?? other.avatar,
      nameBackground: nameBackground ?? other.nameBackground,
      nameStyle: other.nameStyle?.merge(nameStyle) ?? nameStyle,
      nameRadius: nameRadius ?? other.nameRadius,
      namePadding: namePadding ?? other.namePadding,
      iconSize: iconSize ?? other.iconSize,
      speakingColor: speakingColor ?? other.speakingColor,
      mutedColor: mutedColor ?? other.mutedColor,
      badgeSize: badgeSize ?? other.badgeSize,
      badgeRadius: badgeRadius ?? other.badgeRadius,
      badgeBackground: badgeBackground ?? other.badgeBackground,
      badgeForeground: badgeForeground ?? other.badgeForeground,
      handBackground: handBackground ?? other.handBackground,
      handForeground: handForeground ?? other.handForeground,
      shadow: shadow ?? other.shadow,
      menuButton: menuButton?.merge(other.menuButton) ?? other.menuButton,
      duration: duration ?? other.duration,
    );
  }
}

/// A single participant tile for a video meeting grid.
///
/// If [mediaSlot] is provided, it fills the tile. Otherwise, an avatar fallback
/// with initials is centered on a muted background. The tile never touches a
/// camera or a stream: the app supplies the video as [mediaSlot].
///
/// Over the media it shows the name (with marks for speaking, a muted
/// microphone and a shared screen), a raised hand, a pin, the [reaction] and
/// the [menu]. The edge is drawn in the success colour while speaking, else in
/// the primary colour when pinned; each state has a mark too, so colour is never
/// the only sign. A screen reader hears the name and the states.
///
/// ```dart
/// RefractionVideoTile(
///   name: 'Ada Lovelace',
///   speaking: true,
///   mediaSlot: camera,
/// )
/// ```
class RefractionVideoTile extends StatelessWidget {
  /// Participant display name — shown in the name chip and used for initials.
  final String name;

  /// Current microphone state. Defaults to [RefractionVideoTileMicState.on].
  final RefractionVideoTileMicState micState;

  /// Whether the participant is actively speaking.
  final bool speaking;

  /// Whether the tile is pinned in the grid.
  final bool pinned;

  /// Whether the participant has raised their hand.
  final bool handRaised;

  /// Whether the tile carries a shared screen. Give the media a
  /// [BoxFit.contain] then, so that no part of the screen is cut off.
  final bool screenShare;

  /// URL of the participant's avatar image, used in the fallback circle.
  final String? avatarUrl;

  /// Media slot — pass any Widget (e.g., camera preview) to render as the
  /// tile's background media layer. When omitted, an avatar fallback is shown.
  final Widget? mediaSlot;

  /// Optional emoji/reaction badge rendered at the top end of the tile. It is
  /// decoration: a screen reader does not hear it.
  final Widget? reaction;

  /// Controls at the top end corner, such as a menu button. A ghost
  /// [RefractionIconButton] gets a fill here, to be seen on any picture.
  final Widget? menu;

  /// Fills the parent instead of keeping a 16:9 shape.
  final bool fill;

  /// The words the tile shows and says.
  final RefractionVideoTileLabels labels;

  /// The look of this one tile. What it leaves out comes from the
  /// [RefractionVideoTileStyle] of the theme, and then from its tokens.
  final RefractionVideoTileStyle? style;

  /// Creates a [RefractionVideoTile].
  const RefractionVideoTile({
    super.key,
    required this.name,
    this.micState = RefractionVideoTileMicState.on,
    this.speaking = false,
    this.pinned = false,
    this.avatarUrl,
    this.mediaSlot,
    this.reaction,
    this.handRaised = false,
    this.screenShare = false,
    this.menu,
    this.fill = false,
    this.labels = const RefractionVideoTileLabels(),
    this.style,
  });

  /// This tile with a [menu] or a [reaction] of its own.
  RefractionVideoTile copyWith({Widget? menu, Widget? reaction}) =>
      RefractionVideoTile(
        key: key,
        name: name,
        micState: micState,
        speaking: speaking,
        pinned: pinned,
        handRaised: handRaised,
        screenShare: screenShare,
        avatarUrl: avatarUrl,
        mediaSlot: mediaSlot,
        reaction: reaction ?? this.reaction,
        menu: menu ?? this.menu,
        fill: fill,
        labels: labels,
        style: style,
      );

  /// The room between the edge of the tile and what lies on the picture.
  static const double _inset = 8;

  /// How much is drawn of a badge, and of a button in the menu.
  static const double _badgeSize = 28;

  /// The share of the avatar's height that the initials take.
  static const double _initialsShare = 0.36;

  static const double _nameHeight = 24;

  TextStyle _nameStyle(
    RefractionThemeData theme,
    RefractionVideoTileStyle? look,
  ) {
    final type = theme.resolvedTypography;
    return type.caption
        .copyWith(
          color: theme.colors.foreground,
          fontWeight: type.label.fontWeight,
        )
        .merge(look?.nameStyle);
  }

  Widget _avatar(
    BuildContext context,
    RefractionThemeData theme,
    RefractionVideoTileStyle? look,
  ) {
    final colors = theme.colors;
    final text = _nameStyle(theme, look);
    final name = math.max(
      _nameHeight,
      MediaQuery.textScalerOf(context).scale(text.fontSize!) *
          (text.height ?? 1.4),
    );
    final style = (look?.avatar ?? const RefractionAvatarStyle())
        .merge(theme.componentStyle<RefractionAvatarStyle>())
        .merge(
          RefractionAvatarStyle(
            background: colors.card,
            foreground: colors.cardForeground,
            borderColor: Colors.transparent,
          ),
        );
    return LayoutBuilder(
      builder: (context, constraints) {
        // In the middle of the tile, but never under the name.
        final Size(:width, :height) = constraints.biggest;
        final floor = height - _inset - name - 4;
        final side = math.min(
          style.size ?? ((floor - 4) * 0.36).clamp(64, 112),
          math.min(width - _inset, floor - 4),
        );
        // Too little is left to tell who it is; the name does.
        if (side < 24) return const SizedBox.shrink();
        final picture = avatarUrl?.isNotEmpty ?? false;
        return Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: EdgeInsets.only(
              top: math.min((height - side) / 2, floor - side),
            ),
            // A picture is named; initials only repeat the tile's name.
            child: Semantics(
              container: picture,
              image: picture,
              label: picture ? this.name : null,
              excludeSemantics: true,
              // The letters grow with the circle, not with the text size.
              child: MediaQuery.withNoTextScaling(
                child: RefractionAvatar(
                  fallbackText: this.name,
                  // Without a name the circle stays empty.
                  icon: this.name.trim().isEmpty
                      ? const SizedBox.shrink()
                      : null,
                  imageUrl: picture ? avatarUrl : null,
                  size: side,
                  style: style.merge(
                    RefractionAvatarStyle(
                      textStyle: TextStyle(fontSize: side * _initialsShare),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _badge(
    RefractionThemeData theme,
    RefractionVideoTileStyle? look,
    RefractionIconShape icon, {
    required String label,
    required Color fill,
    required Color ink,
  }) {
    final size = look?.badgeSize ?? _badgeSize;
    return Semantics(
      container: true,
      image: true,
      label: label,
      child: RefractionTooltip(
        message: ExcludeSemantics(child: Text(label)),
        child: Container(
          width: size,
          height: size,
          decoration: _badgeLook(theme, look, fill),
          child: Center(
            child: RefractionIcon(
              icon,
              size: look?.iconSize ?? size * 4 / 7,
              color: ink,
            ),
          ),
        ),
      ),
    );
  }

  BoxDecoration _badgeLook(
    RefractionThemeData theme,
    RefractionVideoTileStyle? look,
    Color fill,
  ) => BoxDecoration(
    color: fill,
    borderRadius: look?.badgeRadius ?? BorderRadius.circular(theme.radiusPill),
    boxShadow: look?.shadow ?? theme.elevationSm,
  );

  /// Behind the pin and the reaction.
  Color _badgeFill(RefractionThemeData theme, RefractionVideoTileStyle? look) =>
      look?.badgeBackground ?? look?.nameBackground ?? theme.overMediaFill;

  Widget _reaction(
    RefractionThemeData theme,
    RefractionVideoTileStyle? look,
    Widget reaction,
  ) {
    final size = look?.badgeSize ?? _badgeSize;
    return ExcludeSemantics(
      child: Container(
        constraints: BoxConstraints(minWidth: size, minHeight: size),
        decoration: _badgeLook(theme, look, _badgeFill(theme, look)),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: DefaultTextStyle.merge(
            style: _nameStyle(theme, look).copyWith(
              fontSize: size * 4 / 7,
              fontWeight: FontWeight.w400,
              height: 1,
            ),
            child: reaction,
          ),
        ),
      ),
    );
  }

  Widget _nameChip(
    RefractionThemeData theme,
    RefractionVideoTileStyle? look,
    String shown,
  ) {
    final colors = theme.colors;
    final text = _nameStyle(theme, look);
    Widget mark(RefractionIconShape icon, Color color, [String? label]) {
      final drawn = RefractionIcon(
        icon,
        size: look?.iconSize ?? 14,
        color: color,
      );
      return label == null
          ? drawn
          : Semantics(container: true, image: true, label: label, child: drawn);
    }

    return Container(
      constraints: const BoxConstraints(minHeight: _nameHeight),
      decoration: BoxDecoration(
        color: look?.nameBackground ?? theme.overMediaFill,
        borderRadius: look?.nameRadius ?? BorderRadius.circular(theme.radiusSm),
        boxShadow: look?.shadow ?? theme.elevationSm,
      ),
      padding: EdgeInsets.symmetric(horizontal: look?.namePadding ?? 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          if (speaking)
            mark(
              RefractionIcons.tileSpeaking,
              look?.speakingColor ?? colors.successText,
              labels.speaking,
            ),
          if (screenShare)
            mark(
              RefractionIcons.tileScreen,
              text.color!.withValues(alpha: text.color!.a * 0.8),
            ),
          Flexible(
            // The tile is named after it already.
            child: ExcludeSemantics(
              child: Text(
                shown,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                // A name is cut at its own end, whichever way the page runs.
                textDirection: videoTileNameDirection(shown),
                style: text,
              ),
            ),
          ),
          if (micState == RefractionVideoTileMicState.muted)
            mark(
              RefractionIcons.tileMuted,
              look?.mutedColor ?? colors.destructiveText,
              labels.muted,
            ),
        ],
      ),
    );
  }

  /// The menu, where a ghost icon button has a fill.
  Widget _menu(
    RefractionThemeData theme,
    RefractionVideoTileStyle? look,
    Widget menu,
  ) => RefractionTheme(
    data: theme.copyWith(
      componentStyles: [
        ...theme.componentStyles,
        theme.overMediaButton(
          look?.menuButton,
          dimension: _badgeSize,
          iconSize: 16,
        ),
        theme.overMediaGhostButton(),
      ],
    ),
    child: menu,
  );

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final look = RefractionComponentStyle.resolve(context, style);
    final shown = videoTileName(
      name,
      screenShare: screenShare,
      screenShareLabel: labels.screenShare,
    );
    final radius = look?.borderRadius ?? BorderRadius.circular(theme.radiusLg);
    final pinnedEdge = look?.pinnedEdgeColor ?? colors.primary;
    final badges = [
      if (reaction != null) _reaction(theme, look, reaction!),
      if (pinned)
        _badge(
          theme,
          look,
          RefractionIcons.tilePin,
          label: labels.pinned,
          fill: _badgeFill(theme, look),
          ink: look?.badgeForeground ?? colors.primaryText,
        ),
    ];

    final tile = Semantics(
      container: true,
      explicitChildNodes: true,
      label: shown,
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            // Behind the media too: it may be letterboxed or see-through.
            Positioned.fill(
              child: ColoredBox(color: look?.background ?? colors.muted),
            ),
            Positioned.fill(child: mediaSlot ?? _avatar(context, theme, look)),
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedContainer(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : look?.duration ?? theme.motionDuration,
                  curve: theme.motionCurve,
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    border: Border.all(
                      width: look?.edgeWidth ?? 2,
                      color: speaking
                          ? look?.speakingEdgeColor ?? colors.success
                          : pinned
                          ? pinnedEdge
                          : pinnedEdge.withValues(alpha: 0),
                    ),
                  ),
                ),
              ),
            ),
            if (handRaised)
              PositionedDirectional(
                top: _inset,
                start: _inset,
                child: _badge(
                  theme,
                  look,
                  RefractionIcons.tileHand,
                  label: labels.handRaised,
                  fill: look?.handBackground ?? colors.warning,
                  ink: look?.handForeground ?? colors.warningForeground,
                ),
              ),
            if (badges.isNotEmpty || menu != null)
              PositionedDirectional(
                top: _inset,
                end: _inset,
                start: handRaised
                    ? _inset + (look?.badgeSize ?? _badgeSize) + 4
                    : _inset,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    if (badges.isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 4,
                        children: badges,
                      ),
                    if (menu != null)
                      Flexible(child: _menu(theme, look, menu!)),
                  ],
                ),
              ),
            PositionedDirectional(
              bottom: _inset,
              start: _inset,
              end: _inset,
              child: Align(
                alignment: AlignmentDirectional.bottomStart,
                child: _nameChip(theme, look, shown),
              ),
            ),
          ],
        ),
      ),
    );
    return fill ? tile : AspectRatio(aspectRatio: 16 / 9, child: tile);
  }
}
