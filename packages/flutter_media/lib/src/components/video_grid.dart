import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import '../internal/centred_last_row.dart';
import '../internal/index_by_id.dart';
import 'video_tile.dart';

/// Layout modes for a [RefractionVideoGrid].
enum RefractionVideoGridLayout {
  /// Choose grid or speaker view based on participant count (<= 1 forces speaker).
  auto,

  /// Always render an even grid of tiles.
  grid,

  /// Render one large spotlight tile + a filmstrip row for the rest.
  speaker,
}

/// Where a [RefractionVideoGrid] places a tile.
enum RefractionVideoGridRegion {
  /// The even grid.
  grid,

  /// The large tile of the speaker view.
  spotlight,

  /// The row under the large tile.
  filmstrip,
}

/// Data describing a video meeting participant tile in the grid.
class RefractionVideoTileData {
  /// Unique participant identifier.
  final String id;

  /// Display name shown in the name chip.
  final String name;

  /// Current microphone state. Defaults to [RefractionVideoTileMicState.on].
  final RefractionVideoTileMicState micState;

  /// Whether the participant is currently speaking.
  final bool speaking;

  /// Whether the tile is pinned in the grid.
  final bool pinned;

  /// URL of the participant's avatar image.
  final String? avatarUrl;

  /// Whether the participant has raised their hand.
  final bool handRaised;

  /// Whether this entry is a shared screen.
  final bool screenShare;

  /// Creates participant data for [RefractionVideoGrid].
  const RefractionVideoTileData({
    required this.id,
    required this.name,
    this.micState = RefractionVideoTileMicState.on,
    this.speaking = false,
    this.pinned = false,
    this.avatarUrl,
    this.handRaised = false,
    this.screenShare = false,
  });
}

/// Draws a tile of a [RefractionVideoGrid] in the place of `tile`, the grid's
/// own.
typedef RefractionVideoGridTileBuilder = Widget Function(
  BuildContext context,
  RefractionVideoTileData participant,
  RefractionVideoGridRegion region,
  RefractionVideoTile tile,
);

/// The look of a [RefractionVideoGrid]. What a field leaves out comes from the
/// theme's tokens.
class RefractionVideoGridStyle
    extends RefractionComponentStyle<RefractionVideoGridStyle> {
  /// The room between tiles.
  final double? gap;

  /// The width of a tile in the filmstrip.
  final double? filmstripWidth;

  /// The tiles.
  final RefractionVideoTileStyle? tile;

  /// Creates a style. Everything is optional.
  const RefractionVideoGridStyle({this.gap, this.filmstripWidth, this.tile});

  @override
  RefractionVideoGridStyle merge(RefractionVideoGridStyle? other) {
    if (other == null) return this;
    return RefractionVideoGridStyle(
      gap: gap ?? other.gap,
      filmstripWidth: filmstripWidth ?? other.filmstripWidth,
      tile: tile?.merge(other.tile) ?? other.tile,
    );
  }
}

/// A component that layouts video tiles dynamically.
///
/// Supports automatic grid column calculation based on the participant count,
/// or a spotlight speaker view with a horizontal filmstrip. A last row that is
/// not full stands in the middle.
///
/// It fills a parent with a height, and the tiles then scroll. Without one, in
/// a list for instance, it is as high as its tiles. While nobody is there the
/// speaker view keeps the place of the large tile.
class RefractionVideoGrid extends StatelessWidget {
  /// List of participant data to render as tiles.
  final List<RefractionVideoTileData> participants;

  /// Grid layout mode. Defaults to [RefractionVideoGridLayout.auto].
  final RefractionVideoGridLayout layout;

  /// Participant `id` to spotlight in speaker view.
  /// Falls back to the first participant when omitted.
  final String? spotlightId;

  /// The video of a participant. Returning null, or leaving this out, shows
  /// the avatar.
  final Widget? Function(
    BuildContext context,
    RefractionVideoTileData participant,
    RefractionVideoGridRegion region,
  )?
  renderMedia;

  /// Replaces a whole tile. Return `tile.copyWith(menu: ...)` to add to the
  /// grid's own.
  final RefractionVideoGridTileBuilder? renderTile;

  /// The words the tiles show and say.
  final RefractionVideoTileLabels tileLabels;

  /// The look of this one grid. What it leaves out comes from the
  /// [RefractionVideoGridStyle] of the theme, and then from its tokens.
  final RefractionVideoGridStyle? style;

  /// Creates a [RefractionVideoGrid].
  const RefractionVideoGrid({
    super.key,
    required this.participants,
    this.layout = RefractionVideoGridLayout.auto,
    this.spotlightId,
    this.renderMedia,
    RefractionVideoGridTileBuilder? renderTile,
    @Deprecated('Use renderTile') RefractionVideoGridTileBuilder? tileBuilder,
    this.tileLabels = const RefractionVideoTileLabels(),
    this.style,
  }) : renderTile = renderTile ?? tileBuilder;

  /// Replaces a whole tile.
  @Deprecated('Use renderTile')
  RefractionVideoGridTileBuilder? get tileBuilder => renderTile;

  Widget _tile(
    BuildContext context,
    RefractionVideoTileData p,
    RefractionVideoGridRegion region, {
    required RefractionVideoTileStyle? style,
    bool fill = false,
  }) {
    final tile = RefractionVideoTile(
      name: p.name,
      micState: p.micState,
      speaking: p.speaking,
      pinned: p.pinned,
      handRaised: p.handRaised,
      screenShare: p.screenShare,
      avatarUrl: p.avatarUrl,
      mediaSlot: renderMedia?.call(context, p, region),
      fill: fill,
      labels: tileLabels,
      style: style,
    );
    return KeyedSubtree(
      key: ValueKey(p.id),
      child: renderTile?.call(context, p, region, tile) ?? tile,
    );
  }

  /// Where the tile with [key] is now.
  static int? _indexOf(List<RefractionVideoTileData> people, Key key) =>
      indexById(people.map((p) => p.id), key);

  int _computeGridColumns(int count) {
    if (count <= 1) return 1;
    if (count <= 4) return 2;
    if (count <= 9) return 3;
    if (count <= 16) return 4;
    if (count <= 25) return 5;
    return 6;
  }

  @override
  Widget build(BuildContext context) {
    final count = participants.length;
    final look = RefractionComponentStyle.resolve(context, style);
    final gap = look?.gap ?? context.refractionTheme.spacingSm;

    // Resolve effective layout
    final effectiveLayout = layout == RefractionVideoGridLayout.auto
        ? (count <= 1
              ? RefractionVideoGridLayout.speaker
              : RefractionVideoGridLayout.grid)
        : layout;

    if (effectiveLayout == RefractionVideoGridLayout.grid) {
      return LayoutBuilder(
        builder: (context, constraints) => GridView.builder(
          shrinkWrap: !constraints.hasBoundedHeight,
          // The grid's edges are its own, not the screen's safe area.
          padding: EdgeInsets.zero,
          // A tile that moves keeps its state, and so its video.
          findChildIndexCallback: (key) => _indexOf(participants, key),
          gridDelegate: CentredLastRow(
            count: count,
            crossAxisCount: _computeGridColumns(count),
            crossAxisSpacing: gap,
            mainAxisSpacing: gap,
            childAspectRatio: 16 / 9,
          ),
          itemCount: count,
          itemBuilder: (context, index) => _tile(
            context,
            participants[index],
            RefractionVideoGridRegion.grid,
            style: look?.tile,
          ),
        ),
      );
    }

    if (participants.isEmpty) return _EmptyPlace(style: look?.tile);

    final spotlightParticipant = participants.firstWhere(
      (p) => p.id == spotlightId,
      orElse: () => participants.first,
    );
    final filmstrip = participants
        .where((p) => p.id != spotlightParticipant.id)
        .toList();
    final width = look?.filmstripWidth ?? 144;

    return LayoutBuilder(
      builder: (context, constraints) {
        final fill = constraints.hasBoundedHeight;
        final spotlight = _tile(
          context,
          spotlightParticipant,
          RefractionVideoGridRegion.spotlight,
          style: look?.tile,
          fill: fill,
        );
        return Column(
          mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap,
          children: [
            if (fill) Expanded(child: spotlight) else spotlight,
            if (filmstrip.isNotEmpty)
              SizedBox(
                height: width * 9 / 16,
                child: _Filmstrip(
                  builder: (context, controller) => ListView.builder(
                    controller: controller,
                    padding: EdgeInsets.zero,
                    scrollDirection: Axis.horizontal,
                    itemCount: filmstrip.length,
                    findChildIndexCallback: (key) => _indexOf(filmstrip, key),
                    itemBuilder: (context, index) => Padding(
                      key: ValueKey(filmstrip[index].id),
                      padding: EdgeInsetsDirectional.only(
                        end: index == filmstrip.length - 1 ? 0 : gap,
                      ),
                      child: SizedBox(
                        width: width,
                        child: _tile(
                          context,
                          filmstrip[index],
                          RefractionVideoGridRegion.filmstrip,
                          style: look?.tile,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// The row of small tiles, with a thin bar that a mouse can drag it by.
class _Filmstrip extends StatefulWidget {
  final Widget Function(BuildContext context, ScrollController controller)
  builder;

  const _Filmstrip({required this.builder});

  @override
  State<_Filmstrip> createState() => _FilmstripState();
}

class _FilmstripState extends State<_Filmstrip> {
  static const double _scrollbarThickness = 4;
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.refractionTheme.colors;
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: RawScrollbar(
        controller: _controller,
        thumbVisibility: true,
        thickness: _scrollbarThickness,
        radius: const Radius.circular(_scrollbarThickness / 2),
        thumbColor: colors.border,
        child: widget.builder(context, _controller),
      ),
    );
  }
}

/// The place of the large tile while nobody is in it.
class _EmptyPlace extends StatelessWidget {
  final RefractionVideoTileStyle? style;

  const _EmptyPlace({this.style});

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final look = RefractionComponentStyle.resolve(context, style);
    final box = DecoratedBox(
      decoration: BoxDecoration(
        color: look?.background ?? theme.colors.muted,
        borderRadius:
            look?.borderRadius ?? BorderRadius.circular(theme.radiusLg),
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) => constraints.hasBoundedHeight
          ? SizedBox.expand(child: box)
          : AspectRatio(aspectRatio: 16 / 9, child: box),
    );
  }
}
