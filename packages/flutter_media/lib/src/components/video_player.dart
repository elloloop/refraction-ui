import 'dart:ui' show SemanticsRole;
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import 'package:refraction_ui/refraction_ui.dart';

import '../internal/over_media.dart';

/// The playback state of the video.
enum RefractionVideoState {
  /// It has not played yet.
  idle,

  /// It loads, or waits for more of itself to go on.
  loading,

  /// It plays.
  playing,

  /// It has been stopped where it is.
  paused,

  /// It has come to its end.
  ended,

  /// It cannot be loaded.
  error,
}

/// How wide a [RefractionVideoPlayer] gets. It gives way where there is less
/// room.
enum RefractionVideoPlayerSize {
  /// 384 pixels.
  sm(384),

  /// 672 pixels.
  md(672),

  /// 896 pixels.
  lg(896),

  /// As wide as its parent.
  full(double.infinity);

  const RefractionVideoPlayerSize(this.maxWidth);

  /// The most it gets, in pixels.
  final double maxWidth;
}

String _positionOf(String position, String duration) =>
    '$position of $duration';

/// The words a [RefractionVideoPlayer] shows and says.
class RefractionVideoPlayerLabels {
  /// The name of the player.
  final String player;

  /// Starts the video.
  final String play;

  /// Stops the video where it is.
  final String pause;

  /// Starts a video again that has ended.
  final String replay;

  /// Turns the sound off.
  final String mute;

  /// Turns the sound on.
  final String unmute;

  /// The name of the slider that moves through the video.
  final String position;

  /// What the slider says, from the time so far and the length, such as `0:12`
  /// and `1:40`.
  final String Function(String position, String duration) time;

  /// Said while the video loads.
  final String loading;

  /// Shown for a video that cannot be loaded.
  final String error;

  /// Shown where there is no video yet.
  final String empty;

  /// Creates the words of a player.
  const RefractionVideoPlayerLabels({
    this.player = 'Video player',
    this.play = 'Play',
    this.pause = 'Pause',
    this.replay = 'Replay',
    this.mute = 'Mute',
    this.unmute = 'Unmute',
    this.position = 'Position',
    this.time = _positionOf,
    this.loading = 'Loading',
    this.error = 'This video cannot be played',
    this.empty = 'Coming soon',
  });
}

/// The look of a [RefractionVideoPlayer]. What a field leaves out comes from the
/// theme's tokens.
///
/// What lies on the picture has a fill of its own by default, so that it reads
/// on a light picture and on a dark one. Keep that when you change it.
class RefractionVideoPlayerStyle
    extends RefractionComponentStyle<RefractionVideoPlayerStyle> {
  /// Behind a video that does not fill the player. Defaults to
  /// [RefractionColors.overlay].
  final Color? background;

  /// The corners.
  final BorderRadius? borderRadius;

  /// Over the picture while it does not play.
  final Color? shade;

  /// The large button in the middle, 56 pixels wide with an icon of 28. While
  /// the video loads a spinner stands in it.
  final RefractionIconButtonStyle? playButton;

  /// The fill behind the controls below.
  final Color? barBackground;

  /// The outline around those controls.
  final Color? barBorderColor;

  /// How thick that outline is.
  final double? barBorderWidth;

  /// The corners around those controls.
  final BorderRadius? barRadius;

  /// The shadow of those controls. An empty list leaves them flat.
  final List<BoxShadow>? barShadow;

  /// The height of the bar that holds those controls. Defaults to 40, and more
  /// for large text.
  final double? barHeight;

  /// The room between that bar and the edges of the picture.
  final EdgeInsetsGeometry? barMargin;

  /// The buttons in the bar, 32 pixels wide with an icon of 20.
  final RefractionIconButtonStyle? barButton;

  /// The slider that moves through the video. Its track is 4 pixels high and
  /// its thumb 14 wide.
  final RefractionSliderStyle? slider;

  /// The time beside the slider.
  final TextStyle? timeStyle;

  /// The fill while there is no picture yet, and when there will be none.
  /// Defaults to [RefractionColors.muted].
  final Color? emptyBackground;

  /// The words of a player that has no video, or one that cannot be loaded.
  /// The icon over them has their colour.
  final TextStyle? emptyStyle;

  /// How long the controls take to come and go.
  final Duration? duration;

  /// The words of a player whose video cannot be loaded.
  @Deprecated('Use emptyStyle')
  TextStyle? get errorStyle => emptyStyle;

  /// Creates a style. Everything is optional.
  const RefractionVideoPlayerStyle({
    this.background,
    this.borderRadius,
    this.shade,
    this.playButton,
    this.barBackground,
    this.barBorderColor,
    this.barBorderWidth,
    this.barRadius,
    this.barShadow,
    this.barHeight,
    this.barMargin,
    this.barButton,
    this.slider,
    this.timeStyle,
    this.emptyBackground,
    TextStyle? emptyStyle,
    @Deprecated('Use emptyStyle') TextStyle? errorStyle,
    this.duration,
  }) : emptyStyle = emptyStyle ?? errorStyle;

  @override
  RefractionVideoPlayerStyle merge(RefractionVideoPlayerStyle? other) {
    if (other == null) return this;
    return RefractionVideoPlayerStyle(
      background: background ?? other.background,
      borderRadius: borderRadius ?? other.borderRadius,
      shade: shade ?? other.shade,
      playButton: playButton?.merge(other.playButton) ?? other.playButton,
      barBackground: barBackground ?? other.barBackground,
      barBorderColor: barBorderColor ?? other.barBorderColor,
      barBorderWidth: barBorderWidth ?? other.barBorderWidth,
      barRadius: barRadius ?? other.barRadius,
      barShadow: barShadow ?? other.barShadow,
      barHeight: barHeight ?? other.barHeight,
      barMargin: barMargin ?? other.barMargin,
      barButton: barButton?.merge(other.barButton) ?? other.barButton,
      slider: slider?.merge(other.slider) ?? other.slider,
      timeStyle: other.timeStyle?.merge(timeStyle) ?? timeStyle,
      emptyBackground: emptyBackground ?? other.emptyBackground,
      emptyStyle: other.emptyStyle?.merge(emptyStyle) ?? emptyStyle,
      duration: duration ?? other.duration,
    );
  }
}

/// A video with controls in the look of the theme, on the standard
/// `video_player` plugin: a play button over the picture, and a bar below with
/// play, sound, a slider and the time.
///
/// The controls hide while the video plays and nobody touches it. They come
/// back with the pointer, a tap or the keyboard. The player has the shape of
/// its video, and 16:9 until that is known. Without [src] and [controller] it
/// says that a video is to come.
class RefractionVideoPlayer extends StatefulWidget {
  /// The URL of the video to play.
  final String? src;

  /// The URL of the picture shown until the video first plays.
  final String? poster;

  /// Whether the video starts by itself.
  final bool autoPlay;

  /// Whether the video starts without sound.
  final bool muted;

  /// Whether to show the controls. Without them a tap on the picture is yours
  /// to handle.
  final bool controls;

  /// How wide the player gets.
  final RefractionVideoPlayerSize size;

  /// Called when the video starts, waits, stops, ends or cannot be loaded.
  final ValueChanged<RefractionVideoState>? onStateChanged;

  /// An external controller. If provided, [src], [autoPlay], and [muted] are ignored
  /// and managed by the controller.
  final VideoPlayerController? controller;

  /// The words the player shows and says.
  final RefractionVideoPlayerLabels labels;

  /// The look of this one player. What it leaves out comes from the
  /// [RefractionVideoPlayerStyle] of the theme, and then from its tokens.
  final RefractionVideoPlayerStyle? style;

  /// Creates a [RefractionVideoPlayer].
  const RefractionVideoPlayer({
    super.key,
    this.src,
    this.poster,
    this.autoPlay = false,
    this.muted = false,
    bool? controls,
    @Deprecated('Use controls') bool? showControls,
    this.size = RefractionVideoPlayerSize.full,
    this.onStateChanged,
    this.controller,
    this.labels = const RefractionVideoPlayerLabels(),
    this.style,
  }) : controls = controls ?? showControls ?? true;

  /// Whether to show the controls.
  @Deprecated('Use controls')
  bool get showControls => controls;

  @override
  State<RefractionVideoPlayer> createState() => _RefractionVideoPlayerState();
}

class _RefractionVideoPlayerState extends State<RefractionVideoPlayer> {
  /// How long the controls stay over a playing video once nobody touches it.
  static const _rest = Duration(seconds: 3);

  /// How far one press of an arrow key goes.
  static const _step = Duration(seconds: 5);

  static const double _playSize = 56;

  /// How wide the bar is from where the time fits beside the slider.
  static const double _clockFrom = 272;
  static const double _clockWithHoursFrom = 304;

  /// How much the button in the middle grows under the pointer.
  static const double _playHoverScale = 1.05;

  VideoPlayerController? _internalController;
  VideoPlayerController? get _controller =>
      widget.controller ?? _internalController;

  late final _sliderFocus = FocusNode(
    debugLabel: 'RefractionVideoPlayer slider',
    onKeyEvent: _onSliderKey,
  );

  RefractionVideoState _state = RefractionVideoState.idle;

  /// The state the app has heard of.
  RefractionVideoState _told = RefractionVideoState.idle;

  /// Whether a video is being taken up, which happens while Flutter builds.
  bool _takingUp = false;
  bool _initialized = false;

  /// Whether the video has played, or moved, since it was loaded. The poster
  /// is gone from then on.
  bool _started = false;

  /// How loud it was before the sound was turned off.
  double _volume = 1;

  /// Whether the viewer has turned the sound off or on. Null until then.
  bool? _muted;

  /// Whether somebody has just touched the player.
  bool _awake = false;
  Timer? _sleep;
  bool _isDragging = false;

  /// Whether the keyboard, not a pointer, has brought the focus to the bar. It
  /// then stays, or the focus could not be seen.
  bool _focused = false;

  bool get _failed => _state == RefractionVideoState.error;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  void _initController() {
    _takingUp = true;
    _initialized = false;
    _started = false;
    if (widget.controller case final controller?) {
      _initialized = controller.value.isInitialized;
      controller.addListener(_videoListener);
      _updateState();
    } else if (widget.src case final src? when src.isNotEmpty) {
      _loadSource(src);
    } else {
      _setState(RefractionVideoState.idle);
    }
    _takingUp = false;
  }

  Future<void> _loadSource(String src) async {
    final controller = _internalController = VideoPlayerController.networkUrl(
      Uri.parse(src),
    );
    // The player may be gone, or show another video, before this one is loaded.
    bool current() => mounted && controller == _internalController;
    _setState(RefractionVideoState.loading);
    try {
      await controller.initialize();
      if (!current()) return;
      _initialized = true;
      controller.addListener(_videoListener);

      // The viewer's own mute outlives a change of video.
      if (_muted ?? widget.muted) {
        await controller.setVolume(0.0);
        if (!current()) return;
      }

      if (widget.autoPlay) {
        await controller.play();
      } else {
        _setState(RefractionVideoState.idle);
      }
    } catch (_) {
      if (!current()) return;
      _setState(
        _initialized ? RefractionVideoState.idle : RefractionVideoState.error,
      );
    }
  }

  @override
  void didUpdateWidget(RefractionVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller ||
        (widget.controller == null && widget.src != oldWidget.src)) {
      oldWidget.controller?.removeListener(_videoListener);
      _internalController?.dispose();
      _internalController = null;
      _initController();
    }
  }

  void _videoListener() {
    if (!mounted) return;
    if (!_initialized && _controller!.value.isInitialized) {
      _initialized = true;
    }
    _updateState();
    setState(() {}); // Re-build for progress updates
  }

  void _updateState() {
    final value = _controller!.value;
    _started |= value.isPlaying || value.position > Duration.zero;
    RefractionVideoState newState;

    if (value.hasError) {
      newState = RefractionVideoState.error;
    } else if (!value.isInitialized) {
      newState = RefractionVideoState.loading;
    } else if (value.isBuffering && value.isPlaying) {
      newState = RefractionVideoState.loading;
    } else if (value.duration > Duration.zero &&
        value.position >= value.duration) {
      newState = RefractionVideoState.ended;
    } else if (value.isPlaying) {
      newState = RefractionVideoState.playing;
    } else {
      newState = _started
          ? RefractionVideoState.paused
          : RefractionVideoState.idle;
    }

    _setState(newState);
  }

  void _setState(RefractionVideoState newState) {
    if (_state == newState) return;
    setState(() => _state = newState);
    if (_takingUp) {
      // The app can build again only after the frame.
      WidgetsBinding.instance.addPostFrameCallback((_) => _tell());
    } else {
      _tell();
    }
    if (newState == RefractionVideoState.playing) {
      _wake();
    } else {
      _sleep?.cancel();
    }
  }

  /// Tells the app of a new state, once.
  void _tell() {
    if (!mounted || _told == _state) return;
    // The first load is not news: nothing has been asked to play yet.
    if (_state == RefractionVideoState.loading && !_started) return;
    _told = _state;
    widget.onStateChanged?.call(_state);
  }

  /// Shows the controls, and hides them again once nobody touches the player.
  void _wake() {
    _sleep?.cancel();
    if (!_awake) setState(() => _awake = true);
    if (_state == RefractionVideoState.playing && !_isDragging) {
      _sleep = Timer(_rest, _hide);
    }
  }

  void _hide() {
    if (!mounted || _isDragging) return;
    _sleep?.cancel();
    setState(() => _awake = false);
  }

  @override
  void dispose() {
    _sleep?.cancel();
    _controller?.removeListener(_videoListener);
    _internalController?.dispose();
    _sliderFocus.dispose();
    super.dispose();
  }

  void _togglePlay() {
    final controller = _controller!;
    if (controller.value.isPlaying) {
      controller.pause();
    } else {
      if (_state == RefractionVideoState.ended) {
        controller.seekTo(Duration.zero);
      }
      controller.play();
    }
  }

  void _toggleMute() {
    final controller = _controller!;
    final volume = controller.value.volume;
    if (volume > 0) _volume = volume;
    _muted = volume > 0;
    controller.setVolume(volume > 0 ? 0 : _volume);
  }

  /// An arrow on the slider moves the thumb the way it points, by five seconds.
  /// The other keys stay with the slider.
  KeyEventResult _onSliderKey(FocusNode _, KeyEvent event) {
    final keyboard = HardwareKeyboard.instance;
    if (event is KeyUpEvent ||
        keyboard.isAltPressed ||
        keyboard.isControlPressed ||
        keyboard.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    final right = Directionality.of(context) == TextDirection.ltr
        ? _step
        : -_step;
    // With a remote control, up and down lead to another widget.
    final upAndDown =
        MediaQuery.navigationModeOf(context) == NavigationMode.traditional;
    final by = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowRight => right,
      LogicalKeyboardKey.arrowLeft => -right,
      LogicalKeyboardKey.arrowUp when upAndDown => _step,
      LogicalKeyboardKey.arrowDown when upAndDown => -_step,
      _ => null,
    };
    final value = _controller!.value;
    if (by == null || value.duration <= Duration.zero) {
      return KeyEventResult.ignored;
    }
    _wake();
    final to = value.position + by;
    _controller!.seekTo(
      to < Duration.zero
          ? Duration.zero
          : to > value.duration
          ? value.duration
          : to,
    );
    return KeyEventResult.handled;
  }

  /// A tap on the picture plays and pauses. A finger has no way to call the
  /// controls back but a tap, so its first one does only that.
  void _onTap(TapUpDetails details) {
    final hidden = !_visible;
    _wake();
    if (hidden && details.kind != PointerDeviceKind.mouse) return;
    _togglePlay();
  }

  bool get _visible =>
      _state != RefractionVideoState.playing ||
      _awake ||
      MediaQuery.accessibleNavigationOf(context);

  void _drag(bool dragging) {
    _isDragging = dragging;
    _focused = false;
    _wake();
  }

  /// `m:ss`, or `h:mm:ss` from one hour. A video without an end may say that it
  /// is less than nothing long.
  String _clock(Duration time) {
    if (time.isNegative) return '0:00';
    String two(int n) => n.toString().padLeft(2, '0');
    final seconds = two(time.inSeconds % 60);
    final minutes = time.inMinutes % 60;
    return time.inHours > 0
        ? '${time.inHours}:${two(minutes)}:$seconds'
        : '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final look = RefractionComponentStyle.resolve(context, widget.style);
    final labels = widget.labels;
    final video = _controller;
    final loaded = _initialized && !_failed;
    // Over the dark player from the start, while the video still loads.
    final shown = video != null && !_failed;
    final controls = widget.controls && shown;
    final poster = widget.poster;

    final player = Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.region,
      label: labels.player,
      child: MouseRegion(
        onHover: (_) => _wake(),
        onExit: (_) => _hide(),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius:
                look?.borderRadius ?? BorderRadius.circular(theme.radiusLg),
            color: shown
                ? look?.background ?? theme.colors.overlay
                : look?.emptyBackground ?? theme.colors.muted,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Always 16:9: a video of another shape stands inside it.
              AspectRatio(
                aspectRatio: 16 / 9,
                child: loaded
                    ? Center(
                        child: AspectRatio(
                          aspectRatio: video!.value.aspectRatio,
                          // The picture is nothing to Tab to.
                          child: ExcludeFocus(child: VideoPlayer(video)),
                        ),
                      )
                    : null,
              ),
              if (poster != null && video != null && !_started && !_failed)
                Positioned.fill(
                  child: Image.network(
                    poster,
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              if (_failed)
                Positioned.fill(
                  // Said as soon as it is there.
                  child: Semantics(
                    container: true,
                    // An alert is live by itself.
                    role: SemanticsRole.alert,
                    child: _message(
                      theme,
                      look,
                      RefractionIcons.cameraOff,
                      labels.error,
                    ),
                  ),
                )
              else if (video == null)
                Positioned.fill(
                  child: _message(
                    theme,
                    look,
                    RefractionIcons.noVideo,
                    labels.empty,
                  ),
                ),
              if (controls || _state == RefractionVideoState.loading)
                ..._overPicture(theme, look, controls: controls),
            ],
          ),
        ),
      ),
    );
    if (widget.size == RefractionVideoPlayerSize.full) return player;
    // A parent that gives it a width of its own leaves the rest of it free.
    return Align(
      alignment: AlignmentDirectional.topStart,
      widthFactor: 1,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: widget.size.maxWidth),
        child: player,
      ),
    );
  }

  Widget _fade(
    RefractionThemeData theme,
    RefractionVideoPlayerStyle? look, {
    required bool shown,
    required Widget child,
  }) => IgnorePointer(
    ignoring: !shown,
    child: AnimatedOpacity(
      opacity: shown ? 1 : 0,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : look?.duration ?? theme.motionDuration,
      curve: theme.motionCurve,
      child: child,
    ),
  );

  /// What stands where the video would be: an icon over a few words.
  Widget _message(
    RefractionThemeData theme,
    RefractionVideoPlayerStyle? look,
    RefractionIconShape icon,
    String words,
  ) {
    final style = theme.resolvedTypography.body
        .copyWith(
          color: theme.colors.mutedForeground,
          fontWeight: FontWeight.w500,
          height: 20 / 14,
        )
        .merge(look?.emptyStyle);
    return LayoutBuilder(
      builder: (context, constraints) => Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Container(
            width: constraints.maxWidth,
            padding: EdgeInsets.symmetric(horizontal: theme.spacingLg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: theme.spacingSm,
              children: [
                RefractionIcon(icon, size: 24, color: style.color),
                Text(words, textAlign: TextAlign.center, style: style),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// What lies on the picture: the shade, the button in the middle and the bar,
  /// or only a spinner where there are no [controls].
  List<Widget> _overPicture(
    RefractionThemeData theme,
    RefractionVideoPlayerStyle? look, {
    required bool controls,
  }) {
    final labels = widget.labels;
    final (icon, label) = switch (_state) {
      RefractionVideoState.playing ||
      RefractionVideoState.loading => (RefractionIcons.pause, labels.pause),
      RefractionVideoState.ended => (RefractionIcons.replay, labels.replay),
      _ => (RefractionIcons.play, labels.play),
    };
    final time = theme.resolvedTypography.caption
        .copyWith(
          color: theme.colors.foreground,
          fontFeatures: const [FontFeature.tabularFigures()],
        )
        .merge(look?.timeStyle);
    final scaler = MediaQuery.textScalerOf(context);
    final barHeight =
        look?.barHeight ??
        math.max(
          40.0,
          scaler.scale(time.fontSize!) * (time.height ?? 1.4) + theme.spacingSm,
        );
    final margin = (look?.barMargin ?? EdgeInsets.all(theme.spacingSm)).resolve(
      Directionality.of(context),
    );
    // The middle of the picture, clear of the bar.
    final clear = barHeight + margin.bottom;
    final middle = Positioned.fill(
      top: clear,
      bottom: clear,
      child: _fade(
        theme,
        look,
        shown: _visible,
        child: IgnorePointer(
          ignoring: !controls,
          child: _middle(theme, look, icon, label),
        ),
      ),
    );
    if (!controls) return [middle];

    return [
      Positioned.fill(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapUp: _onTap,
          child: _fade(
            theme,
            look,
            shown: _state != RefractionVideoState.playing,
            child: ColoredBox(
              color:
                  look?.shade ?? theme.colors.overlay.withValues(alpha: 0.25),
            ),
          ),
        ),
      ),
      middle,
      Positioned(
        left: margin.left,
        right: margin.right,
        bottom: margin.bottom,
        height: barHeight,
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,
          onFocusChange: (focused) => setState(
            () => _focused =
                focused &&
                !_isDragging &&
                FocusManager.instance.highlightMode ==
                    FocusHighlightMode.traditional,
          ),
          onKeyEvent: (_, _) {
            _wake();
            return KeyEventResult.ignored;
          },
          child: _fade(
            theme,
            look,
            shown: _visible || _focused,
            child: _bar(theme, look, time, scaler, icon, label),
          ),
        ),
      ),
    ];
  }

  /// The play button, or a spinner on the same disc. It gets smaller where the
  /// bar is close, and the button goes where only a dot of it would be left. The
  /// bar has the same button for the keyboard and for a screen reader.
  Widget _middle(
    RefractionThemeData theme,
    RefractionVideoPlayerStyle? look,
    RefractionIconShape icon,
    String label,
  ) {
    final loading = _state == RefractionVideoState.loading;
    final size = look?.playButton?.dimension ?? _playSize;
    final grown = ExcludeFocus(
      child: ExcludeSemantics(
        child: RefractionIconButton(
          icon: loading
              ? Builder(
                  builder: (context) => RefractionSpinner(
                    label: '',
                    color: IconTheme.of(context).color,
                  ),
                )
              : RefractionIcon(icon),
          label: label,
          showTooltip: false,
          onPressed: _togglePlay,
          style: theme.overMediaButton(
            look?.playButton,
            dimension: size,
            // Half of what is inside the edge, as the web sizes it.
            iconSize: (size - 2 * theme.overMediaEdgeWidth) / 2,
            hover: (theme.colors.background, theme.colors.foreground),
          ),
        ),
      ),
    );
    final button = _HoverScale(
      scale: _playHoverScale,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : look?.duration ?? theme.motionDuration,
      curve: theme.motionCurve,
      child: grown,
    );
    return LayoutBuilder(
      builder: (context, constraints) => Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: loading
              ? Semantics(
                  container: true,
                  liveRegion: true,
                  label: widget.labels.loading,
                  child: button,
                )
              : constraints.maxHeight < _playSize / 2
              ? null
              : button,
        ),
      ),
    );
  }

  Widget _bar(
    RefractionThemeData theme,
    RefractionVideoPlayerStyle? look,
    TextStyle time,
    TextScaler scaler,
    RefractionIconShape playIcon,
    String playLabel,
  ) {
    final value = _controller!.value;
    final muted = value.volume == 0;
    Widget button(
      RefractionIconShape icon,
      String label,
      VoidCallback onPressed,
    ) => RefractionIconButton(
      icon: RefractionIcon(icon),
      label: label,
      size: RefractionIconButtonSize.sm,
      minTapTarget: 40,
      showTooltip: false,
      onPressed: onPressed,
      style: (look?.barButton ?? const RefractionIconButtonStyle()).merge(
        const RefractionIconButtonStyle(iconSize: 20),
      ),
    );
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: look?.barBackground ?? theme.overMediaFill,
        borderRadius: look?.barRadius ?? BorderRadius.circular(theme.radiusMd),
        border: Border.all(
          color: look?.barBorderColor ?? theme.overMediaEdge,
          width: look?.barBorderWidth ?? theme.overMediaEdgeWidth,
        ),
        boxShadow: look?.barShadow ?? theme.elevationSm,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final length = value.duration;
          final known = length > Duration.zero;
          String clock(Duration position) => known
              ? '${_clock(position)} / ${_clock(length)}'
              : _clock(position);
          // The time goes first where the room is short, then the slider.
          // The time shows from a bar of 17rem, and of 19rem with hours.
          final clockFrom = scaler.scale(
            length.inHours > 0 ? _clockWithHoursFrom : _clockFrom,
          );
          final left = constraints.maxWidth - 2 * 40 - theme.spacingLg;
          return Row(
            children: [
              button(playIcon, playLabel, _togglePlay),
              button(
                muted ? RefractionIcons.soundOff : RefractionIcons.sound,
                muted ? widget.labels.unmute : widget.labels.mute,
                _toggleMute,
              ),
              if (left >= 48)
                Expanded(
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(end: theme.spacingLg),
                    child: _slider(theme, look),
                  ),
                ),
              if (constraints.maxWidth + 2 * theme.overMediaEdgeWidth >=
                  clockFrom)
                Padding(
                  padding: EdgeInsetsDirectional.only(end: theme.spacingLg),
                  child: Text(clock(value.position), maxLines: 1, style: time),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _slider(RefractionThemeData theme, RefractionVideoPlayerStyle? look) {
    final value = _controller!.value;
    final duration = value.duration.inMilliseconds.toDouble();
    final known = duration > 0;

    // One node, so that the slider itself has the name.
    return MergeSemantics(
      child: Listener(
        onPointerDown: known ? (_) => _drag(true) : null,
        onPointerUp: known ? (_) => _drag(false) : null,
        onPointerCancel: known ? (_) => _drag(false) : null,
        child: RefractionSlider(
          value: known
              ? value.position.inMilliseconds.toDouble().clamp(0.0, duration)
              : 0,
          max: known ? duration : 1.0,
          // Any place in the video, not whole steps.
          step: null,
          semanticLabel: widget.labels.position,
          semanticFormatterCallback: (position) => widget.labels.time(
            _clock(Duration(milliseconds: position.round())),
            _clock(value.duration),
          ),
          focusNode: _sliderFocus,
          onChanged: known
              ? (position) => _controller!.seekTo(
                  Duration(milliseconds: position.round()),
                )
              : null,
          style: (look?.slider ?? const RefractionSliderStyle())
              .merge(theme.componentStyle<RefractionSliderStyle>())
              .merge(
                const RefractionSliderStyle(trackHeight: 4, thumbSize: 14),
              ),
        ),
      ),
    );
  }
}

/// [child] a little larger while the pointer is over it.
class _HoverScale extends StatefulWidget {
  final double scale;
  final Duration duration;
  final Curve curve;
  final Widget child;

  const _HoverScale({
    required this.scale,
    required this.duration,
    required this.curve,
    required this.child,
  });

  @override
  State<_HoverScale> createState() => _HoverScaleState();
}

class _HoverScaleState extends State<_HoverScale> {
  bool _over = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _over = true),
    onExit: (_) => setState(() => _over = false),
    child: AnimatedScale(
      scale: _over ? widget.scale : 1,
      duration: widget.duration,
      curve: widget.curve,
      child: widget.child,
    ),
  );
}
