import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:refraction_ui/refraction_ui.dart';

import '../internal/index_by_id.dart';
import '../internal/over_media.dart';
import '../internal/video_stage_logic.dart';
import '../internal/video_tile_name.dart';
import 'video_tile.dart';
import 'video_grid.dart';

/// Which layout a [RefractionVideoStage] may use.
enum RefractionVideoStageLayout {
  /// A grid, until someone is pinned or shares a screen.
  auto,

  /// Always the grid. Nothing can be pinned.
  grid,

  /// Always one participant on the stage with the others in a rail.
  spotlight,
}

/// Where a [RefractionVideoStage] places a tile.
enum RefractionVideoStageRegion {
  /// The grid.
  grid,

  /// The large place of the presentation layout.
  stage,

  /// The row or column of the others.
  rail,

  /// The tile that is maximized over the whole stage.
  zoom,
}

/// A participant, or a shared screen, on a [RefractionVideoStage].
class RefractionVideoStageParticipant extends RefractionVideoTileData {
  /// Whether this is the viewer's own tile. It never becomes the active
  /// speaker, and the spotlight layout prefers someone else.
  final bool local;

  /// Creates a participant of a stage.
  const RefractionVideoStageParticipant({
    required super.id,
    required super.name,
    super.micState,
    super.speaking,
    super.pinned,
    super.avatarUrl,
    super.handRaised,
    super.screenShare,
    this.local = false,
  });
}

/// Who is pinned to and who fills a [RefractionVideoStage].
///
/// Give a stage a controller to read or change these from outside it.
class RefractionVideoStageController extends ChangeNotifier {
  String? _pinnedId;
  String? _zoomedId;

  /// Creates a controller, with a participant pinned or maximized from the
  /// start if wished.
  RefractionVideoStageController({String? pinnedId, String? zoomedId})
    : _pinnedId = pinnedId,
      _zoomedId = zoomedId;

  /// The participant pinned to the stage, or null.
  String? get pinnedId => _pinnedId;

  set pinnedId(String? value) {
    if (value == _pinnedId) return;
    _pinnedId = value;
    notifyListeners();
  }

  /// The participant filling the whole stage, or null.
  String? get zoomedId => _zoomedId;

  set zoomedId(String? value) {
    if (value == _zoomedId) return;
    _zoomedId = value;
    notifyListeners();
  }
}

/// Draws a tile of a [RefractionVideoStage] in the place of `tile`, the stage's
/// own.
typedef RefractionVideoStageTileBuilder = Widget Function(
  BuildContext context,
  RefractionVideoStageParticipant participant,
  RefractionVideoStageRegion region,
  RefractionVideoTile tile,
);

/// Draws more actions in the options of a tile of a [RefractionVideoStage].
/// Call `closeOptions` once one is done.
typedef RefractionVideoStageTileActionsBuilder = List<Widget> Function(
  BuildContext context,
  RefractionVideoStageParticipant participant,
  RefractionVideoStageRegion region,
  VoidCallback closeOptions,
);

/// The words a [RefractionVideoStage] shows and says.
class RefractionVideoStageLabels {
  /// The name of the stage.
  final String stage;

  /// The name of a tile's options button.
  final String Function(String name) tileOptions;

  /// Pins a participant.
  final String Function(String name) spotlight;

  /// Unpins the pinned participant.
  final String Function(String name) unpin;

  /// Fills the stage with a participant.
  final String Function(String name) maximize;

  /// Leaves the maximized view.
  final String minimize;

  /// Scrolls back.
  final String previous;

  /// Scrolls on.
  final String next;

  /// The name of the scroll control.
  final String scroller;

  /// Creates the words of a stage.
  const RefractionVideoStageLabels({
    this.stage = 'Call stage',
    this.tileOptions = _options,
    this.spotlight = _spotlight,
    this.unpin = _unpin,
    this.maximize = _maximize,
    this.minimize = 'Minimize',
    this.previous = 'Previous participants',
    this.next = 'More participants',
    this.scroller = 'Scroll participants',
  });

  static String _options(String name) => 'Options for $name';
  static String _spotlight(String name) => 'Spotlight $name';
  static String _unpin(String name) => 'Unpin $name';
  static String _maximize(String name) => 'Maximize $name';
}

/// The look of a [RefractionVideoStage]. What a field leaves out comes from the
/// theme's tokens.
class RefractionVideoStageStyle
    extends RefractionComponentStyle<RefractionVideoStageStyle> {
  /// Behind the tile that is maximized. Defaults to
  /// [RefractionColors.background].
  final Color? background;

  /// The room between tiles.
  final double? gap;

  /// The width of a rail beside the stage.
  final double? railWidth;

  /// The tiles, with the buttons of their options.
  final RefractionVideoTileStyle? tile;

  /// The button that makes a maximized tile small again.
  final RefractionButtonStyle? minimizeButton;

  /// The buttons that scroll the tiles.
  final RefractionIconButtonStyle? scrollButton;

  /// The line between those buttons.
  final Color? trackColor;

  /// The part of that line that stands for what is in view.
  final Color? thumbColor;

  /// Creates a style. Everything is optional.
  const RefractionVideoStageStyle({
    this.background,
    this.gap,
    this.railWidth,
    this.tile,
    this.minimizeButton,
    this.scrollButton,
    this.trackColor,
    this.thumbColor,
  });

  @override
  RefractionVideoStageStyle merge(RefractionVideoStageStyle? other) {
    if (other == null) return this;
    return RefractionVideoStageStyle(
      background: background ?? other.background,
      gap: gap ?? other.gap,
      railWidth: railWidth ?? other.railWidth,
      tile: tile?.merge(other.tile) ?? other.tile,
      minimizeButton:
          minimizeButton?.merge(other.minimizeButton) ?? other.minimizeButton,
      scrollButton:
          scrollButton?.merge(other.scrollButton) ?? other.scrollButton,
      trackColor: trackColor ?? other.trackColor,
      thumbColor: thumbColor ?? other.thumbColor,
    );
  }
}

/// The stage of a video call: a grid that pages past four tiles, and a
/// presentation layout, one tile on the stage and the rest in a rail, that
/// takes over when someone is pinned or shares a screen.
///
/// Each tile has options to pin it or to maximize it over the whole stage, and
/// Escape closes them again. The layout follows the stage's own size: a
/// portrait or narrow stage puts the rail below. The stage fills its parent,
/// which must give it a size. The video is the app's: see [renderMedia].
///
/// ```dart
/// RefractionVideoStage(
///   participants: participants,
///   renderMedia: (context, participant, region) => videoOf(participant.id),
/// )
/// ```
class RefractionVideoStage extends StatefulWidget {
  /// The participants and shared screens, one tile each.
  final List<RefractionVideoStageParticipant> participants;

  /// Which layout may be used.
  final RefractionVideoStageLayout layout;

  /// Who is pinned and maximized. The stage keeps its own without one.
  final RefractionVideoStageController? controller;

  /// Whether the active speaker takes the stage in
  /// [RefractionVideoStageLayout.auto] when nobody is pinned or presenting.
  final bool autoSpotlightSpeaker;

  /// Whether a screen share that starts is pinned, so that the newest presenter
  /// takes the stage.
  final bool autoPinScreenShare;

  /// The video of a participant. Returning null, or leaving this out, shows the
  /// avatar.
  final Widget? Function(
    BuildContext context,
    RefractionVideoStageParticipant participant,
    RefractionVideoStageRegion region,
  )?
  renderMedia;

  /// More actions in a tile's options, after pin and maximize. Give each a
  /// name, as a [RefractionIconButton] has. Call `closeOptions` once done.
  final RefractionVideoStageTileActionsBuilder? renderTileActions;

  /// Replaces a whole tile. Return `tile.copyWith(reaction: ...)` to add to the
  /// stage's own.
  final RefractionVideoStageTileBuilder? renderTile;

  /// The words the stage shows and says.
  final RefractionVideoStageLabels labels;

  /// The words the tiles show and say.
  final RefractionVideoTileLabels tileLabels;

  /// The look of this one stage. What it leaves out comes from the
  /// [RefractionVideoStageStyle] of the theme, and then from its tokens.
  final RefractionVideoStageStyle? style;

  /// Called when the viewer pins or unpins, or a pin is dropped.
  final ValueChanged<String?>? onPinnedIdChange;

  /// Called when the viewer maximizes or minimizes, or a zoom is dropped.
  final ValueChanged<String?>? onZoomedIdChange;

  /// Creates a stage.
  const RefractionVideoStage({
    super.key,
    required this.participants,
    this.layout = RefractionVideoStageLayout.auto,
    this.controller,
    this.autoSpotlightSpeaker = false,
    this.autoPinScreenShare = true,
    this.onPinnedIdChange,
    this.onZoomedIdChange,
    this.renderMedia,
    RefractionVideoStageTileActionsBuilder? renderTileActions,
    RefractionVideoStageTileBuilder? renderTile,
    @Deprecated('Use renderTileActions')
    RefractionVideoStageTileActionsBuilder? actionsBuilder,
    @Deprecated('Use renderTile') RefractionVideoStageTileBuilder? tileBuilder,
    this.labels = const RefractionVideoStageLabels(),
    this.tileLabels = const RefractionVideoTileLabels(),
    this.style,
  }) : renderTileActions = renderTileActions ?? actionsBuilder,
       renderTile = renderTile ?? tileBuilder;

  /// More actions in a tile's options.
  @Deprecated('Use renderTileActions')
  RefractionVideoStageTileActionsBuilder? get actionsBuilder =>
      renderTileActions;

  /// Replaces a whole tile.
  @Deprecated('Use renderTile')
  RefractionVideoStageTileBuilder? get tileBuilder => renderTile;

  @override
  State<RefractionVideoStage> createState() => _RefractionVideoStageState();
}

typedef _Open = ({String id, RefractionVideoStageRegion region});

class _RefractionVideoStageState extends State<RefractionVideoStage> {
  RefractionVideoStageController? _own;
  late RefractionVideoStageController _controller;
  // One each: while the layout changes, the old list is still attached.
  final _gridScroll = ScrollController();
  final _railScroll = ScrollController();
  final _zoomExit = FocusNode(canRequestFocus: false, skipTraversal: true);

  /// One per participant, so that a tile keeps its state, and so its video,
  /// wherever the layout puts it.
  final _tileKeys = <String, GlobalKey>{};

  /// The tiles each way the scroller lies, to keep the leading one in view.
  ({Axis axis, double step, int across})? _scrolled;

  /// Holds each options button, to give it the focus back.
  final _triggers = <String, FocusNode>{};

  /// The look, set at the start of each build.
  RefractionVideoStageStyle? _look;

  double get _gap => _look?.gap ?? stageGap;

  _Open? _open;
  String? _speaker;
  Set<String> _shares = const {};

  List<StageEntry> get _entries => [
    for (final p in widget.participants)
      (
        id: p.id,
        speaking: p.speaking,
        screenShare: p.screenShare,
        local: p.local,
      ),
  ];

  Set<String> get _shareIds => {
    for (final p in widget.participants)
      if (p.screenShare) p.id,
  };

  bool _present(String? id) => widget.participants.any((p) => p.id == id);

  bool get _canPin => widget.layout != RefractionVideoStageLayout.grid;

  String? get _pinned =>
      _canPin && _present(_controller.pinnedId) ? _controller.pinnedId : null;

  String? get _zoomed =>
      _present(_controller.zoomedId) ? _controller.zoomedId : null;

  @override
  void initState() {
    super.initState();
    _attach();
    _speaker = nextActiveSpeaker(null, _entries);
    _shares = _shareIds;
    HardwareKeyboard.instance.addHandler(_onUnfocusedKey);
  }

  /// Escape also works while nothing has the focus.
  bool _onUnfocusedKey(KeyEvent event) {
    final primary = FocusManager.instance.primaryFocus;
    if (primary != null && primary is! FocusScopeNode) return false;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return false;
    return _onKey(FocusManager.instance.rootScope, event) ==
        KeyEventResult.handled;
  }

  void _attach() {
    _controller =
        widget.controller ?? (_own ??= RefractionVideoStageController());
    _controller.addListener(_changed);
  }

  void _changed() => setState(() {});

  /// Pins for the viewer or for the stage itself, and tells the app.
  void _pin(String? id) {
    if (id == _controller.pinnedId) return;
    _controller.pinnedId = id;
    widget.onPinnedIdChange?.call(id);
  }

  /// Maximizes or restores, and tells the app.
  void _zoom(String? id) {
    if (id == _controller.zoomedId) return;
    _controller.zoomedId = id;
    widget.onZoomedIdChange?.call(id);
  }

  @override
  void didUpdateWidget(RefractionVideoStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Somebody who has left needs no place kept.
    final here = {for (final p in widget.participants) p.id};
    _tileKeys.removeWhere((id, _) => !here.contains(id));
    if (widget.controller != oldWidget.controller) {
      _controller.removeListener(_changed);
      _attach();
    }
    _speaker = nextActiveSpeaker(_speaker, _entries);
    final fresh = _shareIds.difference(_shares);
    _shares = _shareIds;
    if (!_present(_open?.id)) _open = null;
    // The controller's listeners may rebuild their own widgets, which they
    // cannot do during this build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!_present(_controller.pinnedId)) _pin(null);
      if (!_present(_controller.zoomedId)) _zoom(null);
      if (widget.autoPinScreenShare && _canPin && fresh.isNotEmpty) {
        _pin(fresh.first);
      }
    });
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onUnfocusedKey);
    _controller.removeListener(_changed);
    _own?.dispose();
    _gridScroll.dispose();
    _railScroll.dispose();
    _zoomExit.dispose();
    for (final node in _triggers.values) {
      node.dispose();
    }
    super.dispose();
  }

  FocusNode _trigger(String id, {required bool zoom}) => _triggers.putIfAbsent(
    '$zoom $id',
    () => FocusNode(canRequestFocus: false, skipTraversal: true),
  );

  void _focusAfterBuild(FocusNode Function() node) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      node().traversalDescendants.firstOrNull?.requestFocus();
    });
  }

  void _toggleOptions(String id, RefractionVideoStageRegion region) {
    final open = _open == (id: id, region: region);
    setState(() => _open = open ? null : (id: id, region: region));
    // A tap leaves the focus where it was, out of Escape's reach.
    _focusAfterBuild(
      () => _trigger(id, zoom: region == RefractionVideoStageRegion.zoom),
    );
  }

  void _closeOptions() {
    if (_open != null) setState(() => _open = null);
  }

  void _exitZoom() {
    final id = _zoomed!;
    setState(() => _open = null);
    _zoom(null);
    _focusAfterBuild(() => _trigger(id, zoom: false));
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    final open = _open;
    if (open != null) {
      _toggleOptions(open.id, open.region);
    } else if (_zoomed != null) {
      _exitZoom();
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  Widget _tile(
    BuildContext context,
    RefractionVideoStageParticipant p,
    RefractionVideoStageRegion region,
  ) {
    final zoom = region == RefractionVideoStageRegion.zoom;
    final hasOptions = _canPin || !zoom || widget.renderTileActions != null;
    final tile = RefractionVideoTile(
      name: p.name,
      micState: p.micState,
      speaking: p.speaking,
      pinned: p.id == _pinned,
      handRaised: p.handRaised,
      screenShare: p.screenShare,
      avatarUrl: p.avatarUrl,
      mediaSlot: widget.renderMedia?.call(context, p, region),
      menu: hasOptions ? _options(context, p, region) : null,
      fill: true,
      labels: widget.tileLabels,
      style: _look?.tile,
    );
    final drawn = widget.renderTile?.call(context, p, region, tile) ?? tile;
    // A maximized tile stands over its own, and a second entry with the same
    // id cannot share its key.
    final first =
        !zoom &&
        identical(widget.participants.firstWhere((o) => o.id == p.id), p);
    return KeyedSubtree(
      key: ValueKey(p.id),
      child: first
          ? KeyedSubtree(
              key: _tileKeys.putIfAbsent(p.id, GlobalKey.new),
              child: drawn,
            )
          : drawn,
    );
  }

  Widget _options(
    BuildContext context,
    RefractionVideoStageParticipant p,
    RefractionVideoStageRegion region,
  ) {
    final theme = context.refractionTheme;
    final labels = widget.labels;
    final name = videoTileName(
      p.name,
      screenShare: p.screenShare,
      screenShareLabel: widget.tileLabels.screenShare,
    );
    final zoom = region == RefractionVideoStageRegion.zoom;
    final open = _open == (id: p.id, region: region);
    final pinned = p.id == _pinned;

    Widget button(
      int order,
      RefractionIconShape icon,
      String label,
      VoidCallback onPressed, {
      bool filled = false,
    }) => FocusTraversalOrder(
      order: NumericFocusOrder(order.toDouble()),
      // The tile gives it a fill, to be seen on any video.
      child: Builder(
        builder: (context) => RefractionIconButton(
          icon: RefractionIcon(icon, size: 14),
          label: label,
          minTapTarget: 36,
          // A drawn tooltip would cover the actions beside it.
          showTooltip: false,
          style: filled ? _filled(context) : null,
          onPressed: onPressed,
        ),
      ),
    );

    final direction = Directionality.of(context);
    final reversed = direction == TextDirection.ltr
        ? TextDirection.rtl
        : TextDirection.ltr;
    // Laid out from the corner: the trigger stays there and the actions open
    // towards the start, though Tab goes from the trigger into them. Actions
    // that wrap stay beside the trigger.
    final menu = FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        textDirection: reversed,
        children: [
          Focus(
            focusNode: _trigger(p.id, zoom: zoom),
            child: Semantics(
              expanded: open,
              child: button(
                0,
                open ? RefractionIcons.close : RefractionIcons.moreTile,
                labels.tileOptions(name),
                () => _toggleOptions(p.id, region),
                filled: open,
              ),
            ),
          ),
          if (open)
            Flexible(
              child: Semantics(
                container: true,
                explicitChildNodes: true,
                label: labels.tileOptions(name),
                child: Wrap(
                  textDirection: reversed,
                  children: [
                    if (_canPin)
                      button(
                        1,
                        pinned
                            ? RefractionIcons.videoPinOff
                            : RefractionIcons.videoPin,
                        pinned ? labels.unpin(name) : labels.spotlight(name),
                        () {
                          setState(() => _open = null);
                          _pin(pinned ? null : p.id);
                          _focusAfterBuild(() => _trigger(p.id, zoom: zoom));
                        },
                      ),
                    if (!zoom)
                      button(
                        2,
                        RefractionIcons.maximize,
                        labels.maximize(name),
                        () {
                          setState(() => _open = null);
                          _zoom(p.id);
                          _focusAfterBuild(() => _zoomExit);
                        },
                      ),
                    ...?widget.renderTileActions?.call(
                      context,
                      p,
                      region,
                      _closeOptions,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
    return DefaultTextStyle.merge(
      style: theme.textStyle,
      child: open
          ? TapRegion(onTapOutside: (_) => _closeOptions(), child: menu)
          : menu,
    );
  }

  /// The options button while its options are open: as under the pointer.
  RefractionIconButtonStyle? _filled(BuildContext context) {
    final look = context.refractionTheme
        .componentStyle<RefractionIconButtonStyle>()
        ?.button
        ?.of(RefractionButtonVariant.ghost, RefractionButtonSize.icon);
    return RefractionIconButtonStyle(
      button: RefractionButtonStyle(
        background: look?.hoverBackground,
        foreground: look?.hoverForeground,
      ),
    );
  }

  Widget _grid(BuildContext context, Size size) {
    final people = widget.participants;
    Widget cell(int i) => Expanded(
      child: i < people.length
          ? _tile(context, people[i], RefractionVideoStageRegion.grid)
          : const SizedBox.shrink(),
    );
    Widget row(List<Widget> cells) => Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _gap,
      children: cells,
    );
    Widget column(List<Widget> cells) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _gap,
      children: cells,
    );

    final shape = stageGridShape(people.length, size);
    switch (shape) {
      case StageGridShape.single:
        return column([cell(0)]);
      case StageGridShape.pairStacked:
        return column([cell(0), cell(1)]);
      case StageGridShape.pairSide:
        return row([cell(0), cell(1)]);
      case StageGridShape.quad:
        return column([
          Expanded(child: row([cell(0), cell(1)])),
          Expanded(child: row([cell(2), cell(3)])),
        ]);
      case StageGridShape.pagedVertical:
      case StageGridShape.pagedHorizontal:
      case StageGridShape.pagedStrip:
        final vertical = shape == StageGridShape.pagedVertical;
        final across = shape == StageGridShape.pagedStrip ? 1 : 2;
        final lines = (people.length / across).ceil();
        return _scroller(
          context,
          axis: vertical ? Axis.vertical : Axis.horizontal,
          lines: lines,
          across: across,
          controller: _gridScroll,
          extent: (viewport) => (viewport - _gap) / 2,
          list: (extent) => GridView.builder(
            controller: _gridScroll,
            scrollDirection: vertical ? Axis.vertical : Axis.horizontal,
            physics: _SnapPhysics(extent + _gap),
            padding: EdgeInsets.zero,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: across,
              mainAxisExtent: extent,
              mainAxisSpacing: _gap,
              crossAxisSpacing: _gap,
            ),
            itemCount: people.length,
            findChildIndexCallback: (key) => _indexOf(people, key),
            itemBuilder: (context, i) =>
                _tile(context, people[i], RefractionVideoStageRegion.grid),
          ),
        );
    }
  }

  /// A scrolling list with, where it overflows, the control that scrolls it:
  /// below a row and beside a column.
  Widget _scroller(
    BuildContext context, {
    required Axis axis,
    required int lines,
    int across = 1,
    required ScrollController controller,
    required double Function(double viewport) extent,
    required Widget Function(double extent) list,
  }) {
    final vertical = axis == Axis.vertical;
    return LayoutBuilder(
      builder: (context, constraints) {
        // The control is beside or below the list, so it takes none of the
        // list's length.
        final viewport = vertical
            ? constraints.maxHeight
            : constraints.maxWidth;
        final length = extent(viewport);
        final content = _length(lines, length);
        final scrolls = stageScrollThumb(0, viewport, content) != null;
        _keepLeading(controller, (
          axis: axis,
          step: length + _gap,
          across: across,
        ));
        return Flex(
          direction: vertical ? Axis.horizontal : Axis.vertical,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            Expanded(
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context)
                    .copyWith(scrollbars: false),
                child: list(length),
              ),
            ),
            if (scrolls)
              _ScrollControl(
                controller: controller,
                axis: axis,
                viewport: viewport,
                content: content,
                step: length + _gap,
                labels: widget.labels,
                look: _look,
              ),
          ],
        );
      },
    );
  }

  /// After the tiles change shape, the one that led the view still does.
  void _keepLeading(
    ScrollController controller,
    ({Axis axis, double step, int across}) now,
  ) {
    final was = _scrolled;
    _scrolled = now;
    if (was == null || was == now || !controller.hasClients) return;
    if (was.step <= 0 || controller.positions.length != 1) return;
    final leading = (controller.offset / was.step).round() * was.across;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !controller.hasClients) return;
      controller.jumpTo(
        ((leading ~/ now.across) * now.step).clamp(
          0.0,
          controller.position.maxScrollExtent,
        ),
      );
    });
  }

  /// Where the tile with [key] is now.
  static int? _indexOf(List<RefractionVideoStageParticipant> people, Key key) =>
      indexById(people.map((p) => p.id), key);

  double _length(int lines, double extent) => lines * (extent + _gap) - _gap;

  Widget _presentation(BuildContext context, Size size, String focus) {
    final focused = widget.participants.firstWhere((p) => p.id == focus);
    final others = [
      for (final p in widget.participants)
        if (p.id != focus) p,
    ];
    final side = stageRailAtSide(size);
    // The rail never takes more than a third of a short stage.
    final railHeight = math.min(
      stageIsNarrow(size) ? 80.0 : 96.0,
      size.height / 3,
    );
    final railWidth = side ? _look?.railWidth ?? 192.0 : railHeight * 16 / 9;
    final tileLength = side ? railWidth * 9 / 16 : railWidth;
    // The control adds to the rail's thickness where it shows.
    final overflows =
        stageScrollThumb(
          0,
          side ? size.height : size.width,
          _length(others.length, tileLength),
        ) !=
        null;
    final control = overflows ? _ScrollControl.thickness + 4 : 0.0;

    return Flex(
      direction: side ? Axis.horizontal : Axis.vertical,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _gap,
      children: [
        Expanded(
          child: _tile(context, focused, RefractionVideoStageRegion.stage),
        ),
        if (others.isNotEmpty)
          SizedBox(
            width: side ? railWidth + control : null,
            height: side ? null : railHeight + control,
            child: _scroller(
              context,
              axis: side ? Axis.vertical : Axis.horizontal,
              lines: others.length,
              controller: _railScroll,
              extent: (_) => tileLength,
              list: (extent) => ListView.builder(
                controller: _railScroll,
                scrollDirection: side ? Axis.vertical : Axis.horizontal,
                physics: _SnapPhysics(extent + _gap),
                padding: EdgeInsets.zero,
                itemCount: others.length,
                findChildIndexCallback: (key) => _indexOf(others, key),
                itemBuilder: (context, i) {
                  final gap = i == others.length - 1 ? 0.0 : _gap;
                  return Padding(
                    key: ValueKey(others[i].id),
                    padding: EdgeInsetsDirectional.only(
                      end: side ? 0 : gap,
                      bottom: side ? gap : 0,
                    ),
                    child: SizedBox(
                      width: side ? null : extent,
                      height: side ? extent : null,
                      child: _tile(
                        context,
                        others[i],
                        RefractionVideoStageRegion.rail,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }

  static const double _minimizeHeight = 36;

  /// Like the other controls on the picture, which it stands on.
  RefractionButtonStyle _minimizeStyle(RefractionThemeData theme) {
    final colors = theme.colors;
    return (_look?.minimizeButton ?? const RefractionButtonStyle()).merge(
      RefractionButtonStyle(
        background: theme.overMediaFill,
        hoverBackground: colors.accent,
        foreground: colors.foreground,
        hoverForeground: colors.accentForeground,
        borderColor: theme.overMediaEdge,
        borderWidth: theme.overMediaEdgeWidth,
        borderRadius: BorderRadius.circular(theme.radiusPill),
        shadow: theme.elevationSm,
        // Lower than a button of its own.
        height: _minimizeHeight,
        padding: const EdgeInsetsDirectional.only(start: 12, end: 16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    _look = RefractionComponentStyle.resolve(context, widget.style);
    final zoomed = _zoomed;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.labels.stage,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onKeyEvent: _onKey,
        child: LayoutBuilder(
          builder: (context, constraints) {
            assert(
              constraints.hasBoundedWidth && constraints.hasBoundedHeight,
              'a video stage fills its parent, which must give it a size',
            );
            final size = constraints.biggest;
            final focus = widget.layout == RefractionVideoStageLayout.grid
                ? null
                : stageFocus(
                    _entries,
                    alwaysStage:
                        widget.layout == RefractionVideoStageLayout.spotlight,
                    followSpeaker: widget.autoSpotlightSpeaker,
                    pinned: _pinned,
                    speaker: _speaker,
                  );
            return Stack(
              fit: StackFit.expand,
              children: [
                // Out of reach while a tile covers it.
                ExcludeFocus(
                  excluding: zoomed != null,
                  child: ExcludeSemantics(
                    excluding: zoomed != null,
                    child: focus == null
                        ? _grid(context, size)
                        : _presentation(context, size, focus),
                  ),
                ),
                if (zoomed != null)
                  ColoredBox(
                    color: _look?.background ?? theme.colors.background,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        _tile(
                          context,
                          widget.participants.firstWhere((p) => p.id == zoomed),
                          RefractionVideoStageRegion.zoom,
                        ),
                        PositionedDirectional(
                          end: 12,
                          bottom: 12,
                          child: Focus(
                            focusNode: _zoomExit,
                            child: RefractionButton(
                              variant: RefractionButtonVariant.secondary,
                              onPressed: _exitZoom,
                              style: _minimizeStyle(theme),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                spacing: 8,
                                children: [
                                  const RefractionIcon(
                                    RefractionIcons.minimize,
                                    size: 14,
                                  ),
                                  Text(widget.labels.minimize),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Previous and next buttons around a thin track that shows the visible part.
class _ScrollControl extends StatelessWidget {
  /// The buttons, with the room around them for their focus ring.
  static const double thickness = 32;

  final ScrollController controller;
  final Axis axis;
  final double viewport;
  final double content;

  /// From the start of one line of tiles to the start of the next.
  final double step;
  final RefractionVideoStageLabels labels;
  final RefractionVideoStageStyle? look;

  const _ScrollControl({
    required this.controller,
    required this.axis,
    required this.viewport,
    required this.content,
    required this.step,
    required this.labels,
    required this.look,
  });

  /// Goes on by as many lines as are in view, to the start of one.
  void _page(BuildContext context, int direction) {
    final position = controller.position;
    final page = stagePage(viewport, step, look?.gap ?? stageGap);
    final line = (position.pixels / step).round() + direction * page;
    final to = (line * step).clamp(0.0, position.maxScrollExtent);
    final theme = context.refractionTheme;
    if (MediaQuery.disableAnimationsOf(context)) {
      controller.jumpTo(to);
    } else {
      controller.animateTo(
        to,
        // A page is a long way for the time that a hover takes.
        duration: theme.motionDuration * 2,
        curve: theme.motionCurve,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final vertical = axis == Axis.vertical;
    final buttonStyle =
        (look?.scrollButton ?? const RefractionIconButtonStyle()).merge(
          RefractionIconButtonStyle(
            button: RefractionButtonStyle(
              borderColor: colors.border,
              borderRadius: BorderRadius.circular(theme.radiusPill),
            ),
            dimension: 24,
          ),
        );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: labels.scroller,
      child: SizedBox(
        width: vertical ? thickness : null,
        height: vertical ? null : thickness,
        child: AnimatedBuilder(
          animation: controller,
          builder: (context, _) {
            final thumb = stageScrollThumb(
              controller.hasClients ? controller.offset : 0,
              viewport,
              content,
            )!;
            Widget button(
              RefractionIconShape icon,
              String label,
              int direction, {
              required bool enabled,
            }) => RefractionIconButton(
              icon: RefractionIcon(icon, size: 14),
              label: label,
              size: RefractionIconButtonSize.xs,
              minTapTarget: thickness,
              variant: RefractionButtonVariant.outline,
              style: buttonStyle,
              onPressed: enabled ? () => _page(context, direction) : null,
            );
            return Flex(
              direction: axis,
              spacing: 4,
              children: [
                button(
                  vertical
                      ? RefractionIcons.chevronUp
                      : RefractionIcons.chevronLeft,
                  labels.previous,
                  -1,
                  enabled: thumb.back,
                ),
                Expanded(
                  child: ExcludeSemantics(
                    child: Center(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(theme.radiusPill),
                        child: SizedBox(
                          width: vertical ? 3 : double.infinity,
                          height: vertical ? double.infinity : 3,
                          child: ColoredBox(
                            color: look?.trackColor ?? colors.border,
                            child: FractionallySizedBox(
                              alignment: vertical
                                  ? Alignment(0, _align(thumb))
                                  : AlignmentDirectional(_align(thumb), 0),
                              widthFactor: vertical ? 1 : thumb.size,
                              heightFactor: vertical ? thumb.size : 1,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color:
                                      look?.thumbColor ??
                                      colors.mutedForeground,
                                  borderRadius: BorderRadius.circular(
                                    theme.radiusPill,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                button(
                  vertical
                      ? RefractionIcons.chevronDown
                      : RefractionIcons.chevronRight,
                  labels.next,
                  1,
                  enabled: thumb.forward,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// The alignment, -1 to 1, that puts a thumb at its offset along the track.
  double _align(({double offset, double size, bool back, bool forward}) t) =>
      t.offset / (1 - t.size) * 2 - 1;
}

/// Comes to rest with a tile at the start of the view.
class _SnapPhysics extends ScrollPhysics {
  final double step;

  const _SnapPhysics(this.step, {super.parent});

  @override
  _SnapPhysics applyTo(ScrollPhysics? ancestor) =>
      _SnapPhysics(step, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    if (position.outOfRange) {
      return super.createBallisticSimulation(position, velocity);
    }
    final tolerance = toleranceFor(position);
    // A fling carries to the next tile in its direction.
    var line = position.pixels / step;
    if (velocity.abs() > tolerance.velocity) line += velocity.sign / 2;
    final target = (line.round() * step).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if ((target - position.pixels).abs() < tolerance.distance) return null;
    return ScrollSpringSimulation(
      spring,
      position.pixels,
      target,
      velocity,
      tolerance: tolerance,
    );
  }
}
