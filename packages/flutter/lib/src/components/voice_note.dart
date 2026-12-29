import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../internal/clock_text.dart';
import '../internal/focus_ring.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'button.dart';
import 'icon_button.dart';
import 'voice_note/three_quarter_ring.dart';
import 'waveform.dart';
import '../internal/line_icons.dart';

/// Where the playback of a [RefractionVoiceNote] is. The app's player says.
enum RefractionVoiceNoteStatus {
  /// Ready, not yet played.
  idle,

  /// Being fetched.
  loading,

  /// Sounding.
  playing,

  /// Stopped part of the way through.
  paused,

  /// Played to the end.
  ended,

  /// Could not be played.
  error,
}

/// The words a [RefractionVoiceNote] shows and says.
class RefractionVoiceNoteLabels {
  /// The name of the whole player.
  final String group;

  /// The name of the button that plays.
  final String play;

  /// The name of the button that pauses.
  final String pause;

  /// The name of the waveform, which seeks.
  final String seek;

  /// The name of the speed button, before the speed.
  final String playbackRate;

  /// Shown while the audio is fetched.
  final String loading;

  /// Shown when the audio cannot be played.
  final String error;

  /// How a screen reader hears the place in the note.
  final String Function(String elapsed, String total) position;

  /// Creates the words of a voice note.
  const RefractionVoiceNoteLabels({
    this.group = 'Voice note',
    this.play = 'Play',
    this.pause = 'Pause',
    this.seek = 'Seek',
    this.playbackRate = 'Playback speed',
    this.loading = 'Loading…',
    this.error = 'This voice note could not be played',
    this.position = _position,
  });

  static String _position(String elapsed, String total) => '$elapsed of $total';
}

/// The look of a [RefractionVoiceNote]. What a field leaves out comes from the
/// theme's tokens.
class RefractionVoiceNoteStyle
    extends RefractionComponentStyle<RefractionVoiceNoteStyle> {
  /// The surface.
  final Color? background;

  /// The text on the surface: the speed, where [speedColor] says nothing.
  final Color? foreground;

  /// The outline.
  final Color? borderColor;

  /// The outline of a note that cannot be played.
  final Color? errorBorderColor;

  /// The outline's width.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The shadows around it. There are none by default.
  final List<BoxShadow>? shadow;

  /// The room around the player. Defaults to 8; the play button is drawn 4
  /// inside the room a finger has for it, so it stands 12 off the edge.
  final EdgeInsetsGeometry? padding;

  /// The room between the buttons and the waveform. Defaults to 8, with those 4
  /// beside it.
  final double? gap;

  /// The width at which it stops growing. Defaults to 384.
  final double? maxWidth;

  /// The part of the waveform already played.
  final Color? playedColor;

  /// The rest of the waveform.
  final Color? unplayedColor;

  /// The line at the place in the note.
  final Color? playheadColor;

  /// That line's width. Defaults to 2.
  final double? playheadWidth;

  /// The ring around the waveform that has the keyboard's focus.
  final Color? focusRingColor;

  /// The time, and the words while the note loads.
  final Color? timeColor;

  /// The words of a note that cannot be played, and their icon.
  final Color? errorColor;

  /// The words of the speed button. Defaults to [foreground], and then to those
  /// of a ghost button.
  final Color? speedColor;

  /// The line under the waveform, on top of the theme's caption. Its color is
  /// [timeColor] or [errorColor].
  final TextStyle? timeStyle;

  /// Creates a style. Everything is optional.
  const RefractionVoiceNoteStyle({
    this.background,
    this.foreground,
    this.borderColor,
    this.errorBorderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.padding,
    this.gap,
    this.maxWidth,
    this.playedColor,
    this.unplayedColor,
    this.playheadColor,
    this.playheadWidth,
    this.focusRingColor,
    this.timeColor,
    this.errorColor,
    this.speedColor,
    this.timeStyle,
  });

  @override
  RefractionVoiceNoteStyle merge(RefractionVoiceNoteStyle? other) {
    if (other == null) return this;
    return RefractionVoiceNoteStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      errorBorderColor: errorBorderColor ?? other.errorBorderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      maxWidth: maxWidth ?? other.maxWidth,
      playedColor: playedColor ?? other.playedColor,
      unplayedColor: unplayedColor ?? other.unplayedColor,
      playheadColor: playheadColor ?? other.playheadColor,
      playheadWidth: playheadWidth ?? other.playheadWidth,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      timeColor: timeColor ?? other.timeColor,
      errorColor: errorColor ?? other.errorColor,
      speedColor: speedColor ?? other.speedColor,
      timeStyle: other.timeStyle?.merge(timeStyle) ?? timeStyle,
    );
  }
}

/// A small player for a spoken message: play, a waveform to seek on, the time
/// and the speed.
///
/// It plays nothing itself. The app's audio player gives [status], [position]
/// and [duration], and the callbacks ask it to play, pause and seek. A press at
/// [RefractionVoiceNoteStatus.ended] calls [onPlay], which should start again.
/// On the waveform, a press or drag seeks; so do the arrow keys, five seconds at
/// a time, and Home and End.
///
/// ```dart
/// RefractionVoiceNote(
///   samples: peaks,
///   status: RefractionVoiceNoteStatus.playing,
///   position: player.position,
///   duration: player.duration,
///   onPlay: player.play,
///   onPause: player.pause,
///   onSeek: player.seek,
///   onPlaybackRateChanged: player.setSpeed,
/// )
/// ```
class RefractionVoiceNote extends StatefulWidget {
  /// The loudness along the note, each from 0 to 1, in any number; about 60
  /// look best. Without any the waveform is a row of dots.
  final List<double> samples;

  /// Where playback is.
  final RefractionVoiceNoteStatus status;

  /// How far playback has got.
  final Duration position;

  /// The length of the note. Without it the note cannot be seeked.
  final Duration? duration;

  /// Starts or resumes playback.
  final VoidCallback onPlay;

  /// Pauses playback.
  final VoidCallback onPause;

  /// Moves playback.
  final ValueChanged<Duration> onSeek;

  /// The speed, when the app keeps it. Without it the player does, from
  /// [initialPlaybackRate] on.
  final double? playbackRate;

  /// The speed to start with, when the app does not keep it.
  final double initialPlaybackRate;

  /// The speeds the speed button goes through, and then from the start again.
  final List<double> playbackRates;

  /// Called with the next of [playbackRates]. Set the player to it.
  final ValueChanged<double>? onPlaybackRateChanged;

  /// The speed, when the app keeps it.
  @Deprecated('Use playbackRate')
  double? get rate => playbackRate;

  /// The speeds the speed button goes through.
  @Deprecated('Use playbackRates')
  List<double> get rates => playbackRates;

  /// Called with the next speed.
  @Deprecated('Use onPlaybackRateChanged')
  ValueChanged<double>? get onRateChanged => onPlaybackRateChanged;

  /// The words the player shows and says.
  final RefractionVoiceNoteLabels labels;

  /// The look of this one player. What it leaves out comes from the
  /// [RefractionVoiceNoteStyle] of the theme, and then from its tokens. Its
  /// buttons have the look of a [RefractionIconButton] and a
  /// [RefractionButton].
  final RefractionVoiceNoteStyle? style;

  /// Creates a voice note player.
  const RefractionVoiceNote({
    super.key,
    required this.samples,
    required this.onPlay,
    required this.onPause,
    required this.onSeek,
    this.status = RefractionVoiceNoteStatus.idle,
    this.position = Duration.zero,
    this.duration,
    double? playbackRate,
    this.initialPlaybackRate = 1,
    List<double>? playbackRates,
    ValueChanged<double>? onPlaybackRateChanged,
    @Deprecated('Use playbackRate') double? rate,
    @Deprecated('Use playbackRates') List<double>? rates,
    @Deprecated('Use onPlaybackRateChanged')
    ValueChanged<double>? onRateChanged,
    this.labels = const RefractionVoiceNoteLabels(),
    this.style,
  }) : playbackRate = playbackRate ?? rate,
       playbackRates = playbackRates ?? rates ?? const [1, 1.5, 2],
       onPlaybackRateChanged = onPlaybackRateChanged ?? onRateChanged;

  @override
  State<RefractionVoiceNote> createState() => _RefractionVoiceNoteState();
}

class _RefractionVoiceNoteState extends State<RefractionVoiceNote> {
  static const _step = Duration(seconds: 5);

  /// The room each control takes, for a finger to hit it.
  static const _button = 44.0;

  /// The width and height of the play button.
  static const _toggle = 40.0;

  /// The least height of the line under the track.
  static const _metaHeight = 16.0;

  /// How high a silent moment is still drawn: as a dot, so that the track runs
  /// on through a pause.
  static const _silence = 0.1;

  late double _rate = widget.initialPlaybackRate;
  bool _focused = false;

  /// Whether a pointer gave the track its focus, which then shows no ring.
  bool _byPointer = false;

  /// The pointer that is seeking.
  int? _pointer;

  final _trackFocus = FocusNode(debugLabel: 'RefractionVoiceNote track');

  @override
  void dispose() {
    _trackFocus.dispose();
    super.dispose();
  }

  double get _speed {
    final rate = widget.playbackRate ?? _rate;
    return rate.isFinite && rate > 0 ? rate : 1;
  }

  Duration get _length {
    final duration = widget.duration ?? Duration.zero;
    return duration.isNegative ? Duration.zero : duration;
  }

  Duration _within(Duration time) {
    if (time.isNegative) return Duration.zero;
    return time > _length ? _length : time;
  }

  bool get _seekable =>
      widget.status != RefractionVoiceNoteStatus.error &&
      _length > Duration.zero;

  void _nextRate() {
    final rates = widget.playbackRates;
    // A speed that is not in the list starts the list again.
    final next = rates.isEmpty
        ? 1.0
        : rates[(rates.indexOf(_speed) + 1) % rates.length];
    setState(() => _rate = next);
    widget.onPlaybackRateChanged?.call(next);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    if (_byPointer) setState(() => _byPointer = false);
    final keyboard = HardwareKeyboard.instance;
    // With a modifier the key is the browser's or the system's, such as
    // Alt and an arrow to go back a page.
    if (!_seekable ||
        keyboard.isAltPressed ||
        keyboard.isControlPressed ||
        keyboard.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    final forward = Directionality.of(context) == TextDirection.ltr
        ? LogicalKeyboardKey.arrowRight
        : LogicalKeyboardKey.arrowLeft;
    final key = event.logicalKey;
    final Duration target;
    if (key == forward || key == LogicalKeyboardKey.arrowUp) {
      target = widget.position + _step;
    } else if (key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.arrowRight ||
        key == LogicalKeyboardKey.arrowDown) {
      target = widget.position - _step;
    } else if (key == LogicalKeyboardKey.home) {
      target = Duration.zero;
    } else if (key == LogicalKeyboardKey.end) {
      target = _length;
    } else {
      return KeyEventResult.ignored;
    }
    widget.onSeek(_within(target));
    return KeyEventResult.handled;
  }

  void _seekTo(double x, double width) {
    if (!_seekable || width <= 0) return;
    var share = (x / width).clamp(0.0, 1.0);
    if (Directionality.of(context) == TextDirection.rtl) share = 1 - share;
    widget.onSeek(_length * share);
  }

  /// The bars to draw, against the loudest of them.
  List<double> get _bars {
    if (widget.samples.isEmpty) return const [_silence];
    final bars = [
      for (final sample in widget.samples) sample.isFinite ? sample.abs() : 0.0,
    ];
    final floor = bars.fold(1.0, math.max) * _silence;
    return [for (final bar in bars) math.max(bar, floor)];
  }

  Widget _wave(List<double> bars, Color color) => RefractionWaveform(
    samples: bars,
    paused: true,
    smoothing: 0,
    color: color,
    height: 32,
  );

  Widget _track(
    BuildContext context,
    double progress,
    RefractionVoiceNoteStyle? style,
  ) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final labels = widget.labels;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final enabled = widget.status != RefractionVoiceNoteStatus.error;
    final at = _within(widget.position);
    final bars = _bars;
    String said(Duration time) =>
        labels.position(clockText(_within(time)), clockText(_length));

    return Semantics(
      container: true,
      slider: true,
      label: labels.seek,
      value: said(at),
      // A note that cannot be played keeps its slider, turned off: without an
      // action it would be read as plain words.
      increasedValue: _seekable
          ? said(at + _step)
          : enabled
          ? null
          : said(at),
      decreasedValue: _seekable
          ? said(at - _step)
          : enabled
          ? null
          : said(at),
      enabled: enabled,
      onIncrease: _seekable
          ? () => widget.onSeek(_within(at + _step))
          : enabled
          ? null
          : () {},
      onDecrease: _seekable
          ? () => widget.onSeek(_within(at - _step))
          : enabled
          ? null
          : () {},
      child: Focus(
        focusNode: _trackFocus,
        canRequestFocus: enabled,
        includeSemantics: false,
        onFocusChange: (focused) => setState(() {
          _focused = focused;
          if (!focused) _byPointer = false;
        }),
        onKeyEvent: _onKey,
        child: MouseRegion(
          cursor: enabled
              ? SystemMouseCursors.click
              : SystemMouseCursors.forbidden,
          child: LayoutBuilder(
            builder: (context, constraints) => Listener(
              // At the press itself, as far as the pointer goes.
              onPointerDown: (event) {
                if (!enabled || event.buttons != kPrimaryButton) return;
                _pointer = event.pointer;
                setState(() => _byPointer = true);
                _trackFocus.requestFocus();
                _seekTo(event.localPosition.dx, constraints.maxWidth);
              },
              onPointerMove: (event) {
                if (event.pointer != _pointer) return;
                _seekTo(event.localPosition.dx, constraints.maxWidth);
              },
              onPointerUp: (_) => _pointer = null,
              onPointerCancel: (_) => _pointer = null,
              // A drag on the track seeks; it does not scroll the page.
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onVerticalDragUpdate: enabled ? (_) {} : null,
                onHorizontalDragUpdate: enabled ? (_) {} : null,
                child: Container(
                  height: _button,
                  alignment: Alignment.center,
                  foregroundDecoration: focusRing(
                    shown:
                        _focused &&
                        !_byPointer &&
                        FocusManager.instance.highlightMode ==
                            FocusHighlightMode.traditional,
                    color: style?.focusRingColor ?? colors.ring,
                    width: theme.focusRingWidth,
                    borderRadius: BorderRadius.circular(theme.radiusSm),
                  ),
                  child: Opacity(
                    opacity: enabled ? 1 : theme.disabledOpacity,
                    child: ExcludeSemantics(
                      child: SizedBox(
                        height: 32,
                        // Time runs the way the text does.
                        child: Transform.flip(
                          flipX: rtl,
                          child: Stack(
                            fit: StackFit.expand,
                            // Half the playhead stands outside at either end.
                            clipBehavior: Clip.none,
                            children: [
                              _wave(
                                bars,
                                style?.unplayedColor ??
                                    colors.mutedForeground.withValues(
                                      alpha: 0.45,
                                    ),
                              ),
                              ClipRect(
                                clipper: _Played(progress),
                                child: _wave(
                                  bars,
                                  style?.playedColor ?? colors.primary,
                                ),
                              ),
                              // Marks the place without relying on colour.
                              if (enabled)
                                Positioned(
                                  // Its middle stands on the place.
                                  left:
                                      progress * constraints.maxWidth -
                                      (style?.playheadWidth ?? 2) / 2,
                                  top: 0,
                                  bottom: 0,
                                  width: style?.playheadWidth ?? 2,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color:
                                          style?.playheadColor ??
                                          colors.foreground,
                                      borderRadius: BorderRadius.circular(
                                        theme.radiusPill,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final labels = widget.labels;
    final status = widget.status;
    final failed = status == RefractionVoiceNoteStatus.error;
    final loading = status == RefractionVoiceNoteStatus.loading;
    final playing = status == RefractionVoiceNoteStatus.playing;
    final length = _length;
    final known = length > Duration.zero;
    final progress = known
        ? _within(widget.position).inMicroseconds / length.inMicroseconds
        : 0.0;
    // With no length known, the elapsed time still runs.
    final elapsed = known ? _within(widget.position) : widget.position;
    final timeColor = style?.timeColor ?? colors.mutedForeground;
    final errorColor = style?.errorColor ?? colors.destructiveText;
    final small = theme.resolvedTypography.caption
        .copyWith(fontFeatures: const [FontFeature.tabularFigures()])
        .merge(style?.timeStyle)
        .copyWith(color: failed ? errorColor : timeColor);
    final message = failed
        ? labels.error
        : loading
        ? labels.loading
        : null;
    final borderWidth = style?.borderWidth ?? theme.lineWidth;
    final speed = _speed;
    final speedText =
        '${speed == speed.roundToDouble() ? speed.round() : speed}×';

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: labels.group,
      child: Container(
        constraints: BoxConstraints(maxWidth: style?.maxWidth ?? 384),
        padding:
            style?.padding ??
            EdgeInsetsDirectional.fromSTEB(
              theme.spacingMd,
              theme.spacingSm,
              // The speed button reaches into the end padding.
              theme.spacingMd - theme.spacingXs,
              theme.spacingSm,
            ),
        decoration: BoxDecoration(
          color: style?.background ?? colors.card,
          borderRadius:
              style?.borderRadius ?? BorderRadius.circular(theme.radiusLg),
          border: borderWidth > 0
              ? Border.all(
                  color: failed
                      ? style?.errorBorderColor ??
                            colors.destructiveText.withValues(alpha: 0.5)
                      : style?.borderColor ?? colors.border,
                  width: borderWidth,
                )
              : null,
          boxShadow: style?.shadow,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: style?.gap ?? theme.spacingMd,
          children: [
            Padding(
              // In the middle of the track beside it.
              padding: const EdgeInsets.symmetric(
                vertical: (_button - _toggle) / 2,
              ),
              child: RefractionIconButton(
                icon: RefractionIcon(
                  playing
                      ? RefractionIcons.voicePause
                      : RefractionIcons.voicePlay,
                ),
                label: playing ? labels.pause : labels.play,
                variant: RefractionButtonVariant.primary,
                minTapTarget: _toggle,
                showTooltip: false,
                onPressed: failed
                    ? null
                    : playing
                    ? widget.onPause
                    : widget.onPlay,
              ),
            ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _track(context, progress, style),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: _metaHeight),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: theme.spacingXs,
                      children: [
                        if (message == null)
                          Text(
                            '${clockText(elapsed)} / ${clockText(length)}',
                            textDirection: TextDirection.ltr,
                            style: small,
                          ),
                        // Always there, so that what it comes to say is heard.
                        Flexible(
                          child: Semantics(
                            container: true,
                            liveRegion: true,
                            label: message ?? '',
                            excludeSemantics: true,
                            child: message == null
                                ? const SizedBox.shrink()
                                : _message(context, small, message),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Semantics(
              container: true,
              button: true,
              enabled: !failed,
              label: '${labels.playbackRate} $speedText',
              onTap: failed ? null : _nextRate,
              excludeSemantics: true,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: _button,
                  minHeight: _button,
                ),
                child: RefractionButton(
                  variant: RefractionButtonVariant.ghost,
                  size: RefractionButtonSize.sm,
                  onPressed: failed ? null : _nextRate,
                  style: RefractionButtonStyle(
                    foreground: style?.speedColor ?? style?.foreground,
                  ),
                  child: Text(
                    speedText,
                    textDirection: TextDirection.ltr,
                    // Digits of one width, so the row does not shift.
                    style: const TextStyle(
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The loading or the error words, after their mark.
  Widget _message(BuildContext context, TextStyle small, String message) {
    final theme = context.refractionTheme;
    final failed = widget.status == RefractionVoiceNoteStatus.error;
    final color = small.color!;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: theme.spacingXs,
      children: [
        // As tall as a line, so it stays on the first one when the words wrap.
        SizedBox(
          height:
              MediaQuery.textScalerOf(context).scale(small.fontSize ?? 12) *
              (small.height ?? 1.3),
          child: Center(
            child: failed
                ? RefractionIcon(
                    RefractionIcons.voiceError,
                    size: 12,
                    color: color,
                  )
                : ThreeQuarterRing(size: 12, strokeWidth: 2, color: color),
          ),
        ),
        Flexible(child: Text(message, style: small)),
      ],
    );
  }
}

/// The part of the waveform already played.
class _Played extends CustomClipper<Rect> {
  final double progress;

  const _Played(this.progress);

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width * progress, size.height);

  @override
  bool shouldReclip(_Played oldClipper) => oldClipper.progress != progress;
}
