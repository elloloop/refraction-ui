import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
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

  /// Controls at the top end corner, such as a menu button.
  final Widget? menu;

  /// Fills the parent instead of keeping a 16:9 shape.
  final bool fill;

  /// The words the tile shows and says.
  final RefractionVideoTileLabels labels;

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
      );

  String get _initials => name
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .take(2)
      .map((w) => w.characters.first.toUpperCase())
      .join();

  Widget _avatar(RefractionThemeData theme) {
    final colors = theme.colors;
    final initials = Padding(
      padding: const EdgeInsets.all(8),
      child: FittedBox(
        child: Text(
          _initials,
          style: theme.textStyle.copyWith(
            color: colors.foreground,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
    // Stops above the name, so the two never overlap on a short tile.
    return ColoredBox(
      color: colors.muted,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 32),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final side = math.min(64.0, constraints.biggest.shortestSide);
            return Center(
              child: ExcludeSemantics(
                child: Container(
                  width: side,
                  height: side,
                  clipBehavior: Clip.antiAlias,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.background,
                  ),
                  child: avatarUrl == null
                      ? initials
                      : Image.network(
                          avatarUrl!,
                          width: side,
                          height: side,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => initials,
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _badge(RefractionThemeData theme, IconData icon, Color color) =>
      Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: theme.colors.background.withValues(alpha: 0.8),
          border: Border.all(color: color),
        ),
        child: Icon(icon, size: 14, color: color),
      );

  Widget _nameChip(RefractionThemeData theme, String shown) {
    final colors = theme.colors;
    Widget mark(IconData icon, Color color) => Padding(
      padding: const EdgeInsetsDirectional.only(end: 6),
      child: Icon(icon, size: 12, color: color),
    );
    return Container(
      decoration: BoxDecoration(
        color: colors.background.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(theme.borderRadius / 2),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (speaking) mark(Icons.graphic_eq, colors.success),
          if (screenShare)
            mark(Icons.screen_share_outlined, colors.mutedForeground),
          Flexible(
            child: Text(
              shown,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textStyle.copyWith(
                color: colors.foreground,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (micState == RefractionVideoTileMicState.muted)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 6),
              child: Icon(Icons.mic_off, size: 12, color: colors.destructive),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final shown = videoTileName(
      name,
      screenShare: screenShare,
      screenShareLabel: labels.screenShare,
    );
    final said = [
      shown,
      if (speaking) labels.speaking,
      if (micState == RefractionVideoTileMicState.muted) labels.muted,
      if (handRaised) labels.handRaised,
      if (pinned) labels.pinned,
    ].join(', ');
    final radius = BorderRadius.circular(theme.borderRadius);
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    final tile = Semantics(
      container: true,
      explicitChildNodes: true,
      label: said,
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            Positioned.fill(child: mediaSlot ?? _avatar(theme)),
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedContainer(
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    border: Border.all(
                      width: 2,
                      color: speaking
                          ? colors.success
                          : pinned
                          ? colors.primary
                          : colors.primary.withValues(alpha: 0),
                    ),
                  ),
                ),
              ),
            ),
            if (handRaised)
              PositionedDirectional(
                top: 8,
                start: 8,
                child: ExcludeSemantics(
                  child: _badge(
                    theme,
                    Icons.back_hand_outlined,
                    colors.warning,
                  ),
                ),
              ),
            if (reaction != null || pinned || menu != null)
              PositionedDirectional(
                top: 8,
                end: 8,
                start: handRaised ? 40 : 8,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    if (reaction != null)
                      ExcludeSemantics(
                        child: Container(
                          decoration: BoxDecoration(
                            color: colors.background.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          child: reaction,
                        ),
                      ),
                    if (pinned)
                      ExcludeSemantics(
                        child: _badge(
                          theme,
                          Icons.push_pin_outlined,
                          colors.primary,
                        ),
                      ),
                    if (menu != null) Flexible(child: menu!),
                  ],
                ),
              ),
            PositionedDirectional(
              bottom: 8,
              start: 8,
              end: 8,
              child: Align(
                alignment: AlignmentDirectional.bottomStart,
                child: ExcludeSemantics(child: _nameChip(theme, shown)),
              ),
            ),
          ],
        ),
      ),
    );
    return fill ? tile : AspectRatio(aspectRatio: 16 / 9, child: tile);
  }
}
