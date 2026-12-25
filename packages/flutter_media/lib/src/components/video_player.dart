import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:refraction_ui/refraction_ui.dart';

import '../internal/over_media.dart';

/// The playback state of the video.
enum RefractionVideoState { idle, loading, playing, paused, ended }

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

  /// The name of the control that moves through the video.
  final String position;

  /// Said while the video loads.
  final String loading;

  /// Shown for a video that cannot be loaded.
  final String error;

  /// Creates the words of a player.
  const RefractionVideoPlayerLabels({
    this.player = 'Video player',
    this.play = 'Play',
    this.pause = 'Pause',
    this.replay = 'Replay',
    this.mute = 'Mute',
    this.unmute = 'Unmute',
    this.position = 'Position',
    this.loading = 'Loading',
    this.error = 'This video cannot be played',
  });
}

/// The look of a [RefractionVideoPlayer]. What a field leaves out comes from the
/// theme's tokens.
///
/// What lies on the picture has a fill of its own by default, so that it reads
/// on a light picture and on a dark one. Keep that when you change it.
class RefractionVideoPlayerStyle
    extends RefractionComponentStyle<RefractionVideoPlayerStyle> {
  /// Behind a video that does not fill the player. Defaults to the darker of
  /// [RefractionColors.background] and [RefractionColors.foreground].
  final Color? background;

  /// The corners.
  final BorderRadius? borderRadius;

  /// Over the picture while it does not play.
  final Color? shade;

  /// The large button in the middle.
  final RefractionIconButtonStyle? playButton;

  /// The fill behind the controls below.
  final Color? barBackground;

  /// The outline around those controls.
  final Color? barBorderColor;

  /// The corners around those controls.
  final BorderRadius? barRadius;

  /// The shadow of those controls. An empty list leaves them flat.
  final List<BoxShadow>? barShadow;

  /// The buttons beside the slider.
  final RefractionIconButtonStyle? barButton;

  /// The slider that moves through the video.
  final RefractionSliderStyle? slider;

  /// The time beside the slider.
  final TextStyle? timeStyle;

  /// The fill while there is no picture yet, and when there will be none.
  /// Defaults to [RefractionColors.muted].
  final Color? emptyBackground;

  /// The words of a player whose video cannot be loaded.
  final TextStyle? errorStyle;

  /// Creates a style. Everything is optional.
  const RefractionVideoPlayerStyle({
    this.background,
    this.borderRadius,
    this.shade,
    this.playButton,
    this.barBackground,
    this.barBorderColor,
    this.barRadius,
    this.barShadow,
    this.barButton,
    this.slider,
    this.timeStyle,
    this.emptyBackground,
    this.errorStyle,
  });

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
      barRadius: barRadius ?? other.barRadius,
      barShadow: barShadow ?? other.barShadow,
      barButton: barButton?.merge(other.barButton) ?? other.barButton,
      slider: slider?.merge(other.slider) ?? other.slider,
      timeStyle: other.timeStyle?.merge(timeStyle) ?? timeStyle,
      emptyBackground: emptyBackground ?? other.emptyBackground,
      errorStyle: other.errorStyle?.merge(errorStyle) ?? errorStyle,
    );
  }
}

/// A video with controls in the look of the theme, on the standard
/// `video_player` plugin.
///
/// The controls hide while the video plays and nobody touches it. They come
/// back with the pointer, a tap or the keyboard. The player has the shape of
/// its video, and 16:9 until that is known.
class RefractionVideoPlayer extends StatefulWidget {
  /// The URL of the video to play.
  final String? src;

  /// The poster image URL (optional) to show when the video is not yet playing.
  final String? poster;

  /// Whether the video should autoplay.
  final bool autoPlay;

  /// Whether the video should start muted.
  final bool muted;

  /// Whether to show the UI controls.
  final bool showControls;

  /// Callback when video state changes.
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
    this.showControls = true,
    this.onStateChanged,
    this.controller,
    this.labels = const RefractionVideoPlayerLabels(),
    this.style,
  }) : assert(
         src != null || controller != null,
         'Either src or controller must be provided.',
       );

  @override
  State<RefractionVideoPlayer> createState() => _RefractionVideoPlayerState();
}

class _RefractionVideoPlayerState extends State<RefractionVideoPlayer> {
  VideoPlayerController? _internalController;
  VideoPlayerController get _controller =>
      widget.controller ?? _internalController!;

  RefractionVideoState _state = RefractionVideoState.idle;
  bool _showControlsOverlay = true;
  Timer? _hideControlsTimer;
  bool _isDragging = false;
  bool _initialized = false;
  bool _failed = false;

  /// Whether the keyboard, not a pointer, has brought the focus to a control.
  /// The controls then stay, or the focus could not be seen.
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  void _initController() {
    _initialized = false;
    _failed = false;
    if (widget.controller == null) {
      _loadSource();
    } else {
      _initialized = widget.controller!.value.isInitialized;
      _controller.addListener(_videoListener);
      _updateState();
    }
  }

  Future<void> _loadSource() async {
    final controller = _internalController = VideoPlayerController.networkUrl(
      Uri.parse(widget.src!),
    );
    // The player may be gone, or show another video, before this one is loaded.
    bool current() => mounted && controller == _internalController;
    _setState(RefractionVideoState.loading);
    try {
      await controller.initialize();
      if (!current()) return;
      _initialized = true;
      controller.addListener(_videoListener);

      if (widget.muted) {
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
      _failed = !_initialized;
      _setState(RefractionVideoState.idle);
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
    if (!_initialized && _controller.value.isInitialized) {
      _initialized = true;
    }
    _updateState();
    setState(() {}); // Re-build for progress updates
  }

  void _updateState() {
    final value = _controller.value;
    _failed = value.hasError;
    RefractionVideoState newState;

    if (value.hasError) {
      newState = RefractionVideoState.idle;
    } else if (!value.isInitialized) {
      newState = RefractionVideoState.loading;
    } else if (value.isBuffering) {
      newState = RefractionVideoState.loading;
    } else if (value.position >= value.duration &&
        value.duration != Duration.zero) {
      newState = RefractionVideoState.ended;
    } else if (value.isPlaying) {
      newState = RefractionVideoState.playing;
    } else {
      newState =
          _state == RefractionVideoState.idle && value.position == Duration.zero
          ? RefractionVideoState.idle
          : RefractionVideoState.paused;
    }

    _setState(newState);
  }

  void _setState(RefractionVideoState newState) {
    if (_state != newState) {
      setState(() {
        _state = newState;
      });
      widget.onStateChanged?.call(newState);

      if (newState == RefractionVideoState.playing && !_isDragging) {
        _startHideControlsTimer();
      } else {
        _cancelHideControlsTimer();
        setState(() {
          _showControlsOverlay = true;
        });
      }
    }
  }

  void _startHideControlsTimer() {
    _cancelHideControlsTimer();
    _hideControlsTimer = Timer(const Duration(seconds: 3), () {
      if (mounted && _state == RefractionVideoState.playing && !_isDragging) {
        setState(() {
          _showControlsOverlay = false;
        });
      }
    });
  }

  void _cancelHideControlsTimer() {
    _hideControlsTimer?.cancel();
  }

  @override
  void dispose() {
    _cancelHideControlsTimer();
    _controller.removeListener(_videoListener);
    _internalController?.dispose();
    super.dispose();
  }

  void _togglePlay() {
    if (_controller.value.isPlaying) {
      _controller.pause();
    } else {
      if (_state == RefractionVideoState.ended) {
        _controller.seekTo(Duration.zero);
      }
      _controller.play();
    }
  }

  void _toggleMute() {
    if (_controller.value.volume == 0) {
      _controller.setVolume(1.0);
    } else {
      _controller.setVolume(0.0);
    }
  }

  void _onInteraction() {
    setState(() {
      _showControlsOverlay = true;
    });
    if (_state == RefractionVideoState.playing) {
      _startHideControlsTimer();
    }
  }

  /// A tap on the picture plays and pauses. A finger has no way to call the
  /// controls back but a tap, so its first one does only that.
  void _onTap(TapUpDetails details) {
    final hidden = !_visible;
    _onInteraction();
    if (hidden && details.kind != PointerDeviceKind.mouse) return;
    _togglePlay();
  }

  bool get _visible =>
      _showControlsOverlay ||
      _focused ||
      MediaQuery.accessibleNavigationOf(context);

  void _drag(bool dragging) {
    _isDragging = dragging;
    _focused = false;
    if (dragging) {
      _cancelHideControlsTimer();
    } else {
      _onInteraction();
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60).abs());
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60).abs());
    if (duration.inHours > 0) {
      return "${duration.inHours}:$twoDigitMinutes:$twoDigitSeconds";
    }
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final look = RefractionComponentStyle.resolve(context, widget.style);
    final controls = widget.showControls && _initialized && !_failed;
    final loading = _state == RefractionVideoState.loading;
    final waiting =
        _state == RefractionVideoState.idle ||
        _state == RefractionVideoState.loading;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.labels.player,
      child: MouseRegion(
        onHover: (_) => _onInteraction(),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius:
                look?.borderRadius ?? BorderRadius.circular(theme.radiusLg),
            color: _initialized && !_failed
                ? look?.background ?? theme.mediaShade
                : look?.emptyBackground ?? theme.colors.muted,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (_failed)
                AspectRatio(aspectRatio: 16 / 9, child: _error(theme, look))
              else if (_initialized)
                AspectRatio(
                  aspectRatio: _controller.value.aspectRatio,
                  child: VideoPlayer(_controller),
                )
              else
                const AspectRatio(aspectRatio: 16 / 9),
              if (widget.poster != null && waiting && !_failed)
                Positioned.fill(
                  child: Image.network(
                    widget.poster!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              if (controls) ...[
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    excludeFromSemantics: true,
                    onTapUp: _onTap,
                    child: _fade(
                      theme,
                      shown: _state != RefractionVideoState.playing,
                      child: ColoredBox(
                        color:
                            look?.shade ??
                            theme.mediaShade.withValues(alpha: 0.25),
                      ),
                    ),
                  ),
                ),
                Positioned.fill(child: _overControls(theme, look, loading)),
              ] else if (loading && !_failed)
                _spinner(theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fade(
    RefractionThemeData theme, {
    required bool shown,
    required Widget child,
  }) => IgnorePointer(
    ignoring: !shown,
    child: AnimatedOpacity(
      opacity: shown ? 1 : 0,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : theme.motionDuration,
      curve: theme.motionCurve,
      child: child,
    ),
  );

  Widget _error(RefractionThemeData theme, RefractionVideoPlayerStyle? look) {
    final colors = theme.colors;
    final style = theme.resolvedTypography.body
        .copyWith(color: colors.mutedForeground)
        .merge(look?.errorStyle);
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: EdgeInsets.all(theme.spacingMd),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: theme.spacingSm,
            children: [
              Icon(Icons.videocam_off_outlined, size: 24, color: style.color),
              Text(widget.labels.error, style: style),
            ],
          ),
        ),
      ),
    );
  }

  /// It has the disc of the play button, to be seen on any picture.
  Widget _spinner(RefractionThemeData theme) => Container(
    width: _playSize,
    height: _playSize,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: theme.overMediaFill,
      borderRadius: BorderRadius.circular(theme.radiusPill),
      border: Border.all(
        color: theme.overMediaEdge,
        width: theme.overMediaEdgeWidth,
      ),
    ),
    child: SizedBox.square(
      dimension: 24,
      child: CircularProgressIndicator(
        strokeWidth: 2.5,
        color: theme.colors.foreground,
        semanticsLabel: widget.labels.loading,
      ),
    ),
  );

  static const double _playSize = 56;

  /// The controls, with one place for the keyboard's focus to be seen in.
  Widget _overControls(
    RefractionThemeData theme,
    RefractionVideoPlayerStyle? look,
    bool loading,
  ) {
    final labels = widget.labels;
    final (icon, label) = switch (_state) {
      RefractionVideoState.playing => (Icons.pause, labels.pause),
      RefractionVideoState.ended => (Icons.replay, labels.replay),
      _ => (Icons.play_arrow, labels.play),
    };
    final time = theme.resolvedTypography.caption
        .copyWith(
          color: theme.colors.foreground,
          fontFeatures: const [FontFeature.tabularFigures()],
        )
        .merge(look?.timeStyle);
    final scaler = MediaQuery.textScalerOf(context);
    final barHeight = math.max(
      40.0,
      scaler.scale(time.fontSize!) * (time.height ?? 1.4) + theme.spacingSm,
    );
    final margin = theme.spacingSm;

    return Focus(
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
        _onInteraction();
        return KeyEventResult.ignored;
      },
      child: _fade(
        theme,
        shown: _visible,
        child: Stack(
          children: [
            // Centred on the picture, and smaller where the bar is close. The bar
            // has the same button for the keyboard and for a screen reader.
            Positioned.fill(
              top: barHeight + margin,
              bottom: barHeight + margin,
              child: LayoutBuilder(
                builder: (context, constraints) => Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: loading
                        ? _spinner(theme)
                        : constraints.maxHeight < _playSize / 2
                        ? null
                        : ExcludeFocus(
                            child: ExcludeSemantics(
                              child: RefractionIconButton(
                                icon: Icon(icon),
                                label: label,
                                showTooltip: false,
                                onPressed: _togglePlay,
                                style: theme.overMediaButton(
                                  look?.playButton,
                                  dimension: _playSize,
                                  iconSize: 32,
                                ),
                              ),
                            ),
                          ),
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              start: margin,
              end: margin,
              bottom: margin,
              height: barHeight,
              child: _bar(theme, look, time, scaler, icon, label),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bar(
    RefractionThemeData theme,
    RefractionVideoPlayerStyle? look,
    TextStyle time,
    TextScaler scaler,
    IconData playIcon,
    String playLabel,
  ) {
    final value = _controller.value;
    final muted = value.volume == 0;
    Widget button(IconData icon, String label, VoidCallback onPressed) =>
        RefractionIconButton(
          icon: Icon(icon),
          label: label,
          size: RefractionIconButtonSize.sm,
          minTapTarget: 40,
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
          width: theme.overMediaEdgeWidth,
        ),
        boxShadow: look?.barShadow ?? theme.elevationSm,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // The time goes first where the room is short, then the slider.
          final clock =
              '${_formatDuration(value.position)} / '
              '${_formatDuration(value.duration)}';
          final clockWidth =
              scaler.scale(time.fontSize!) * clock.length * 0.62 +
              theme.spacingMd * 2;
          final left = constraints.maxWidth - 2 * 40;
          return Row(
            children: [
              button(playIcon, playLabel, _togglePlay),
              button(
                muted ? Icons.volume_off : Icons.volume_up,
                muted ? widget.labels.unmute : widget.labels.mute,
                _toggleMute,
              ),
              Expanded(
                child: left < 64
                    ? const SizedBox.shrink()
                    : _buildProgressBar(theme, look),
              ),
              if (left - clockWidth >= 64)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: theme.spacingMd),
                  child: Text(clock, maxLines: 1, style: time),
                )
              else
                SizedBox(width: theme.spacingMd),
            ],
          );
        },
      ),
    );
  }

  Widget _buildProgressBar(
    RefractionThemeData theme,
    RefractionVideoPlayerStyle? look,
  ) {
    final position = _controller.value.position.inMilliseconds.toDouble();
    final duration = _controller.value.duration.inMilliseconds.toDouble();

    return Listener(
      onPointerDown: (_) => _drag(true),
      onPointerUp: (_) => _drag(false),
      onPointerCancel: (_) => _drag(false),
      child: MergeSemantics(
        child: Semantics(
          label: widget.labels.position,
          child: RefractionSlider(
            value: position.clamp(0.0, duration > 0 ? duration : 0.0),
            max: duration > 0 ? duration : 1.0,
            onChanged: (value) =>
                _controller.seekTo(Duration(milliseconds: value.toInt())),
            style: (look?.slider ?? const RefractionSliderStyle())
                .merge(theme.componentStyle<RefractionSliderStyle>())
                .merge(
                  const RefractionSliderStyle(trackHeight: 4, thumbSize: 14),
                ),
          ),
        ),
      ),
    );
  }
}
