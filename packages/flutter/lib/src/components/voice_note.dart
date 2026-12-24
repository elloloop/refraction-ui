import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../internal/clock_text.dart';
import '../theme/refraction_theme.dart';
import 'button.dart';
import 'icon_button.dart';
import 'waveform.dart';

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
/// )
/// ```
class RefractionVoiceNote extends StatefulWidget {
  /// The loudness along the note, each from 0 to 1, in any number.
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

  /// The speed, when the app keeps it. Without it the player does.
  final double? rate;

  /// The speeds the speed button goes through.
  final List<double> rates;

  /// Called with the next speed. Set the player to it.
  final ValueChanged<double>? onRateChanged;

  /// The words the player shows and says.
  final RefractionVoiceNoteLabels labels;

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
    this.rate,
    this.rates = const [1, 1.5, 2],
    this.onRateChanged,
    this.labels = const RefractionVoiceNoteLabels(),
  });

  @override
  State<RefractionVoiceNote> createState() => _RefractionVoiceNoteState();
}

class _RefractionVoiceNoteState extends State<RefractionVoiceNote> {
  static const _step = Duration(seconds: 5);

  double? _rate;
  bool _focused = false;

  double get _speed {
    final rate = widget.rate ?? _rate ?? 1;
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
    final rates = widget.rates;
    // A speed that is not in the list starts the list again.
    final next = rates.isEmpty
        ? 1.0
        : rates[(rates.indexOf(_speed) + 1) % rates.length];
    setState(() => _rate = next);
    widget.onRateChanged?.call(next);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || !_seekable) return KeyEventResult.ignored;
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

  Widget _wave(Color color) => RefractionWaveform(
    samples: widget.samples,
    paused: true,
    smoothing: 0,
    color: color,
    height: 32,
  );

  Widget _track(BuildContext context, double progress) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final labels = widget.labels;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final enabled = widget.status != RefractionVoiceNoteStatus.error;
    final at = _within(widget.position);
    String said(Duration time) =>
        labels.position(clockText(_within(time)), clockText(_length));

    return Semantics(
      container: true,
      slider: true,
      label: labels.seek,
      value: said(at),
      increasedValue: _seekable ? said(at + _step) : null,
      decreasedValue: _seekable ? said(at - _step) : null,
      enabled: enabled,
      onIncrease: _seekable ? () => widget.onSeek(_within(at + _step)) : null,
      onDecrease: _seekable ? () => widget.onSeek(_within(at - _step)) : null,
      child: Focus(
        canRequestFocus: enabled,
        includeSemantics: false,
        onFocusChange: (focused) => setState(() => _focused = focused),
        onKeyEvent: _onKey,
        child: MouseRegion(
          cursor: enabled
              ? SystemMouseCursors.click
              : SystemMouseCursors.forbidden,
          child: LayoutBuilder(
            builder: (context, constraints) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTapUp: (details) =>
                  _seekTo(details.localPosition.dx, constraints.maxWidth),
              onHorizontalDragStart: (details) =>
                  _seekTo(details.localPosition.dx, constraints.maxWidth),
              onHorizontalDragUpdate: (details) =>
                  _seekTo(details.localPosition.dx, constraints.maxWidth),
              child: Container(
                height: 44,
                alignment: Alignment.center,
                foregroundDecoration:
                    _focused &&
                        FocusManager.instance.highlightMode ==
                            FocusHighlightMode.traditional
                    ? BoxDecoration(
                        borderRadius: BorderRadius.circular(theme.radiusSm),
                        border: Border.all(color: colors.ring, width: 2),
                      )
                    : null,
                child: Opacity(
                  opacity: enabled ? 1 : 0.5,
                  child: ExcludeSemantics(
                    child: SizedBox(
                      height: 32,
                      // Time runs the way the text does.
                      child: Transform.flip(
                        flipX: rtl,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            _wave(colors.mutedForeground),
                            ClipRect(
                              clipper: _Played(progress),
                              child: _wave(colors.primary),
                            ),
                            // Marks the place without relying on colour.
                            Align(
                              alignment: Alignment(progress * 2 - 1, 0),
                              child: Container(
                                width: 2,
                                color: colors.foreground,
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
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
    final small = theme.textStyle.copyWith(
      fontSize: 12,
      color: failed ? colors.destructive : colors.mutedForeground,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final speed = _speed;
    final speedText =
        '${speed == speed.roundToDouble() ? speed.round() : speed}×';
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: labels.group,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 384),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(theme.radiusLg),
          border: Border.all(
            color: failed ? colors.destructive : colors.border,
          ),
        ),
        // The time and the messages have the width below, where large text in
        // a narrow space still has room.
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              spacing: 8,
              children: [
                RefractionIconButton(
                  icon: Icon(playing ? Icons.pause : Icons.play_arrow),
                  label: playing ? labels.pause : labels.play,
                  variant: RefractionButtonVariant.primary,
                  onPressed: failed
                      ? null
                      : playing
                      ? widget.onPause
                      : widget.onPlay,
                ),
                Expanded(child: _track(context, progress)),
                Semantics(
                  container: true,
                  button: true,
                  enabled: !failed,
                  label: '${labels.playbackRate} $speedText',
                  onTap: failed ? null : _nextRate,
                  excludeSemantics: true,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 44,
                    ),
                    child: RefractionButton(
                      variant: RefractionButtonVariant.ghost,
                      size: RefractionButtonSize.sm,
                      onPressed: failed ? null : _nextRate,
                      child: Text(speedText),
                    ),
                  ),
                ),
              ],
            ),
            if (failed || loading)
              Semantics(
                container: true,
                liveRegion: true,
                child: Row(
                  spacing: 4,
                  children: [
                    if (failed)
                      Icon(
                        Icons.error_outline,
                        size: 12,
                        color: colors.destructive,
                      )
                    else
                      SizedBox.square(
                        dimension: 12,
                        child: ExcludeSemantics(
                          child: CircularProgressIndicator(
                            value: reduceMotion ? 0.75 : null,
                            strokeWidth: 2,
                            color: colors.mutedForeground,
                          ),
                        ),
                      ),
                    Flexible(
                      child: Text(
                        failed ? labels.error : labels.loading,
                        style: small,
                      ),
                    ),
                  ],
                ),
              )
            else
              // The waveform already says where playback is.
              Padding(
                // Under the waveform, past the play button.
                padding: const EdgeInsetsDirectional.only(start: 52),
                child: ExcludeSemantics(
                  child: Text(
                    '${clockText(elapsed)} / ${clockText(length)}',
                    textDirection: TextDirection.ltr,
                    style: small,
                  ),
                ),
              ),
          ],
        ),
      ),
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
