import 'package:flutter/material.dart';

import '../internal/announce.dart';
import '../internal/keyboard_scroll_region.dart';
import '../internal/selectable_words.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'button.dart';
import 'jump_to_latest.dart';
import '../internal/line_icons.dart';

/// Which side of a two-party conversation a line belongs to.
enum RefractionTranscriptSide {
  /// The person who uses the app, as a rule their microphone.
  me,

  /// Everyone else, as a rule the sound of the call.
  them,
}

/// A single transcript entry from a speaker.
class RefractionTranscriptEntry {
  /// Unique identifier for this entry.
  final String id;

  /// Display name of the speaker.
  final String speaker;

  /// The spoken text.
  final String text;

  /// Optional formatted timestamp string (e.g. "0:42").
  final String? timestamp;

  /// Optional text color for the speaker's name.
  final Color? speakerColor;

  /// Which side of the conversation spoke. Leave it out for a transcript
  /// without sides.
  final RefractionTranscriptSide? side;

  /// Whether this is a partial result that the recogniser may still revise. It
  /// is drawn softer, and is replaced when its final result arrives (see
  /// [applyTranscriptUpdate]).
  final bool interim;

  /// How far into the session it was said, in milliseconds. It orders the final
  /// lines of both sides by when they were spoken, whatever order they arrive
  /// in.
  final int? startMs;

  /// Creates a [RefractionTranscriptEntry].
  const RefractionTranscriptEntry({
    required this.id,
    required this.speaker,
    required this.text,
    this.timestamp,
    this.speakerColor,
    this.side,
    this.interim = false,
    this.startMs,
  });
}

/// Adds one result of a recogniser to a transcript and returns the next
/// transcript; [entries] stays as it is.
///
/// * Each side has at most one interim line. A new one takes the place of the
///   one before, and a final result removes it and stays.
/// * Final lines stand in the order of [RefractionTranscriptEntry.startMs],
///   whatever order they arrive in; one without it comes last.
/// * Interim lines always stand after the final ones: me, then them.
/// * Text is trimmed. A blank result only removes the interim line of its side.
///
/// Entries without a side are one stream, so a transcript without sides has at
/// most one interim line.
List<RefractionTranscriptEntry> applyTranscriptUpdate(
  List<RefractionTranscriptEntry> entries,
  RefractionTranscriptEntry update,
) {
  final finals = [
    for (final entry in entries)
      if (!entry.interim) entry,
  ];
  final interims = [
    for (final entry in entries)
      if (entry.interim && entry.side != update.side) entry,
  ];
  final text = update.text.trim();
  if (text.isEmpty) return [...finals, ...interims];

  final line = RefractionTranscriptEntry(
    id: update.id,
    speaker: update.speaker,
    text: text,
    timestamp: update.timestamp,
    speakerColor: update.speakerColor,
    side: update.side,
    interim: update.interim,
    startMs: update.startMs,
  );
  if (line.interim) {
    final at = interims.indexWhere((e) => _order(e) > _order(line));
    interims.insert(at < 0 ? interims.length : at, line);
  } else {
    final start = line.startMs;
    final at = start == null
        ? -1
        : finals.indexWhere((e) => (e.startMs ?? start) > start);
    finals.insert(at < 0 ? finals.length : at, line);
  }
  return [...finals, ...interims];
}

/// Interim lines follow the final ones in this order: me, them, without a side.
int _order(RefractionTranscriptEntry entry) =>
    entry.side?.index ?? RefractionTranscriptSide.values.length;

/// Entries in a row of one speaker on one side.
class _TranscriptBlock {
  /// The first of [entries], whose time and color hold for all.
  RefractionTranscriptEntry get first => entries.first;
  final List<RefractionTranscriptEntry> entries;

  _TranscriptBlock(RefractionTranscriptEntry first) : entries = [first];

  static bool same(RefractionTranscriptEntry a, RefractionTranscriptEntry b) =>
      a.speaker == b.speaker && a.side == b.side;

  static List<_TranscriptBlock> of(List<RefractionTranscriptEntry> entries) {
    final blocks = <_TranscriptBlock>[];
    for (final entry in entries) {
      if (blocks.isNotEmpty && same(blocks.last.first, entry)) {
        blocks.last.entries.add(entry);
      } else {
        blocks.add(_TranscriptBlock(entry));
      }
    }
    return blocks;
  }
}

/// The look of a [RefractionLiveTranscript]. What a field leaves out comes from
/// the theme's tokens.
class RefractionLiveTranscriptStyle
    extends RefractionComponentStyle<RefractionLiveTranscriptStyle> {
  /// The room around the transcript, also a compact one unless
  /// [compactPadding] is set.
  final EdgeInsetsGeometry? padding;

  /// The room between two speakers, also of a compact transcript unless
  /// [compactGap] is set.
  final double? gap;

  /// The room around a compact transcript.
  final EdgeInsetsGeometry? compactPadding;

  /// The room between two speakers of a compact transcript.
  final double? compactGap;

  /// The bubble of your own side.
  final Color? meBackground;

  /// The bubble of the other side.
  final Color? themBackground;

  /// The corners of a bubble.
  final BorderRadius? bubbleRadius;

  /// The room in a bubble.
  final EdgeInsetsGeometry? bubblePadding;

  /// What was said.
  final Color? foreground;

  /// The line that is still being heard.
  final Color? interimColor;

  /// The dots under that line.
  final Color? interimDecorationColor;

  /// The name of a speaker whose entry brings no color.
  final Color? speakerColor;

  /// The time beside the name.
  final Color? timestampColor;

  /// What was said, on top of the theme's body text. Its color is [foreground].
  final TextStyle? textStyle;

  /// The name, on top of the theme's body text. Its color is [speakerColor] or
  /// that of the entry.
  final TextStyle? speakerStyle;

  /// The time, on top of the theme's caption. Its color is [timestampColor].
  final TextStyle? timestampStyle;

  /// The focus ring, inside the edge of the panel.
  final Color? focusRingColor;

  /// Creates a style. Everything is optional.
  const RefractionLiveTranscriptStyle({
    this.padding,
    this.gap,
    this.compactPadding,
    this.compactGap,
    this.meBackground,
    this.themBackground,
    this.bubbleRadius,
    this.bubblePadding,
    this.foreground,
    this.interimColor,
    this.interimDecorationColor,
    this.speakerColor,
    this.timestampColor,
    this.textStyle,
    this.speakerStyle,
    this.timestampStyle,
    this.focusRingColor,
  });

  @override
  RefractionLiveTranscriptStyle merge(RefractionLiveTranscriptStyle? other) {
    if (other == null) return this;
    return RefractionLiveTranscriptStyle(
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      compactPadding: compactPadding ?? other.compactPadding,
      compactGap: compactGap ?? other.compactGap,
      meBackground: meBackground ?? other.meBackground,
      themBackground: themBackground ?? other.themBackground,
      bubbleRadius: bubbleRadius ?? other.bubbleRadius,
      bubblePadding: bubblePadding ?? other.bubblePadding,
      foreground: foreground ?? other.foreground,
      interimColor: interimColor ?? other.interimColor,
      interimDecorationColor:
          interimDecorationColor ?? other.interimDecorationColor,
      speakerColor: speakerColor ?? other.speakerColor,
      timestampColor: timestampColor ?? other.timestampColor,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      speakerStyle: other.speakerStyle?.merge(speakerStyle) ?? speakerStyle,
      timestampStyle:
          other.timestampStyle?.merge(timestampStyle) ?? timestampStyle,
      focusRingColor: focusRingColor ?? other.focusRingColor,
    );
  }
}

/// A speaker-attributed transcript panel for audio rooms and meetings.
///
/// Consecutive entries from the same speaker are merged into a single block
/// (one speaker header followed by all their text lines) so the panel stays
/// readable. With a [RefractionTranscriptEntry.side] each side has its own edge
/// and its own bubble. A line that is still being heard
/// ([RefractionTranscriptEntry.interim]) is muted with dots under it, and a
/// screen reader hears it once it is final.
///
/// While it can scroll it takes the focus of the keyboard, and the arrow keys
/// scroll it.
///
/// ```dart
/// // For each result of the recogniser, interim or final:
/// setState(() => entries = applyTranscriptUpdate(entries, result));
///
/// RefractionLiveTranscript(entries: entries, autoFollow: true)
/// ```
class RefractionLiveTranscript extends StatefulWidget {
  /// The ordered list of transcript entries to display. Build it with
  /// [applyTranscriptUpdate] to replace interim lines with their finals.
  final List<RefractionTranscriptEntry> entries;

  /// Tightens spacing between speaker blocks and text lines. Defaults to false.
  final bool compact;

  /// Keeps the newest line in view as entries arrive. Scrolling up to read
  /// earlier lines pauses it and shows a control that goes back; scrolling to
  /// the end, or the control, resumes it.
  final bool autoFollow;

  /// The words on the control that goes back to the newest line.
  final String jumpToLiveLabel;

  /// What a screen reader says after an interim line.
  final String interimLabel;

  /// What a screen reader calls the panel.
  final String semanticLabel;

  /// The look of this one transcript. What it leaves out comes from the
  /// [RefractionLiveTranscriptStyle] of the theme, and then from its tokens.
  final RefractionLiveTranscriptStyle? style;

  /// Creates a [RefractionLiveTranscript] view.
  const RefractionLiveTranscript({
    super.key,
    required this.entries,
    this.compact = false,
    this.autoFollow = false,
    this.jumpToLiveLabel = 'Jump to live',
    this.interimLabel = 'still listening',
    this.semanticLabel = 'Live transcript',
    this.style,
  });

  @override
  State<RefractionLiveTranscript> createState() =>
      _RefractionLiveTranscriptState();
}

class _RefractionLiveTranscriptState extends State<RefractionLiveTranscript> {
  /// About one line of text: a reader who is only nearly at the end is there.
  static const double _liveEdge = 24;

  final _scroll = ScrollController();
  final _panel = FocusNode(debugLabel: 'RefractionLiveTranscript');
  final _jumpArea = FocusNode(
    debugLabel: 'RefractionLiveTranscript jump',
    canRequestFocus: false,
    skipTraversal: true,
  );

  /// Keeps the list at its end, while [RefractionLiveTranscript.autoFollow].
  RefractionJumpToLatestController? _follow;

  /// Whether a pointer is what presses the control that goes back.
  bool _pressed = false;

  /// Whether the panel is on its way to the newest line.
  bool _jumping = false;

  /// The words of the final lines, by id, that a screen reader has had its
  /// chance to say.
  Map<String, String> _heard = const {};

  /// The last words said, where only a live region can say them.
  String _said = '';

  @override
  void initState() {
    super.initState();
    _heard = _finals;
    if (widget.autoFollow) _startFollowing();
  }

  @override
  void didUpdateWidget(RefractionLiveTranscript old) {
    super.didUpdateWidget(old);
    _sayNewLines();
    if (widget.autoFollow != old.autoFollow) {
      widget.autoFollow ? _startFollowing() : _stopFollowing();
    }
    _follow?.updateKeys(_keys);
  }

  @override
  void dispose() {
    _stopFollowing();
    _scroll.dispose();
    _panel.dispose();
    _jumpArea.dispose();
    super.dispose();
  }

  List<Object> get _keys => [for (final entry in widget.entries) entry.id];

  Map<String, String> get _finals => {
    for (final entry in widget.entries)
      if (!entry.interim) entry.id: entry.text,
  };

  void _startFollowing() {
    _follow = RefractionJumpToLatestController(
      scrollController: _scroll,
      keys: _keys,
      threshold: _liveEdge,
      stickToEnd: true,
    )..addListener(_onFollow);
    // It starts at the newest line, once the list knows how long it is.
    _jumping = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _follow == null) return;
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
      setState(() => _jumping = false);
    });
  }

  void _stopFollowing() {
    _follow?.dispose();
    _follow = null;
    _jumping = false;
  }

  void _onFollow() => setState(() {});

  Future<void> _jump(RefractionJumpToLatestController follow) async {
    // The control goes away, and the keyboard stays in the transcript. A
    // pointer leaves no focus behind, so no ring shows round the whole panel.
    if (_jumpArea.hasFocus) {
      _pressed
          ? FocusManager.instance.primaryFocus?.unfocus()
          : _panel.requestFocus();
    }
    _pressed = false;
    setState(() => _jumping = true);
    await follow.jump(animate: !MediaQuery.disableAnimationsOf(context));
    if (mounted && identical(follow, _follow)) {
      setState(() => _jumping = false);
    }
  }

  /// Says the lines that are new, have become final or were corrected. A block that goes on is
  /// not named again.
  void _sayNewLines() {
    final before = _heard;
    _heard = _finals;
    final entries = widget.entries;
    final words = [
      for (final (i, entry) in entries.indexed)
        if (!entry.interim && before[entry.id] != entry.text)
          i > 0 && _TranscriptBlock.same(entries[i - 1], entry)
              ? entry.text
              : '${entry.speaker}: ${entry.text}',
    ].join(' ');
    if (words.isEmpty) return;
    announce(context, words);
    _said = words;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final blocks = _TranscriptBlock.of(widget.entries);
    final look = _Look(theme, style, compact: widget.compact);
    final follow = _follow;

    return KeyboardScrollRegion(
      vertical: _scroll,
      focusNode: _panel,
      semanticLabel: widget.semanticLabel,
      ringColor: style?.focusRingColor,
      // A reader goes to the panel to read it, also before it scrolls.
      keepsTabStop: true,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final room =
                  constraints.maxWidth -
                  look.padding.resolve(Directionality.of(context)).horizontal;
              final list = ListView.separated(
                controller: _scroll,
                shrinkWrap: !constraints.hasBoundedHeight,
                padding: look.padding,
                itemCount: blocks.length,
                separatorBuilder: (context, index) =>
                    SizedBox(height: look.gap),
                itemBuilder: (context, index) => _Block(
                  key: ValueKey('${blocks[index].first.speaker}_$index'),
                  block: blocks[index],
                  look: look,
                  maxWidth: room * 0.85,
                  interimLabel: widget.interimLabel,
                ),
              );
              return SelectableWords(child: list);
            },
          ),
          if (follow != null && !follow.atEnd && !_jumping)
            Positioned(
              left: 0,
              right: 0,
              // Above the room at the end of the lines, as in a web page.
              bottom:
                  look.padding.resolve(Directionality.of(context)).bottom +
                  theme.spacingSm,
              child: Center(
                heightFactor: 1,
                child: Focus(
                  focusNode: _jumpArea,
                  includeSemantics: false,
                  onKeyEvent: (_, _) {
                    _pressed = false;
                    return KeyEventResult.ignored;
                  },
                  child: Listener(
                    onPointerDown: (_) => _pressed = true,
                    child: RefractionButton(
                      variant: RefractionButtonVariant.outline,
                      size: RefractionButtonSize.sm,
                      touchTarget: true,
                      style: RefractionButtonStyle(
                        shadow: theme.dropdownShadow,
                        iconSize: 14,
                      ),
                      onPressed: () => _jump(follow),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 6,
                        children: [
                          const RefractionIcon(RefractionIcons.arrowDown),
                          Flexible(child: Text(widget.jumpToLiveLabel)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (needsLiveRegion(context))
            PositionedDirectional(
              top: 0,
              start: 0,
              child: Semantics(
                container: true,
                liveRegion: true,
                label: _said,
                child: const SizedBox.square(dimension: 1),
              ),
            ),
        ],
      ),
    );
  }
}

/// The measures and colors of a transcript, its style put before the theme.
class _Look {
  final EdgeInsetsGeometry padding;
  final double gap;
  final double lineGap;
  final double nameGap;
  final Color speakerColor;
  final TextStyle speaker;
  final TextStyle timestamp;
  final TextStyle text;
  final TextStyle interim;
  final BorderRadius bubbleRadius;
  final EdgeInsetsGeometry bubblePadding;
  final Map<RefractionTranscriptSide, Color> bubbles;

  factory _Look(
    RefractionThemeData theme,
    RefractionLiveTranscriptStyle? style, {
    required bool compact,
  }) {
    final colors = theme.colors;
    final typography = theme.resolvedTypography;
    final text = typography.body
        .copyWith(height: 1.625)
        .merge(style?.textStyle)
        .copyWith(
          color: style?.foreground ?? colors.foreground.withValues(alpha: 0.85),
        );
    return _Look._(
      padding:
          (compact ? style?.compactPadding : null) ??
          style?.padding ??
          EdgeInsets.all(compact ? theme.spacingMd : theme.spacingLg),
      gap:
          (compact ? style?.compactGap : null) ??
          style?.gap ??
          (compact ? theme.spacingSm : theme.spacingLg),
      lineGap: compact ? theme.spacingXs / 2 : theme.spacingXs,
      nameGap: theme.spacingSm,
      speakerColor: style?.speakerColor ?? colors.foreground,
      speaker: typography.body
          .copyWith(fontWeight: FontWeight.w600, height: 1.375)
          .merge(style?.speakerStyle),
      timestamp: typography.caption
          .copyWith(
            // The body's line, which the time takes on the web.
            height: 1.5,
            fontFeatures: const [FontFeature.tabularFigures()],
          )
          .merge(style?.timestampStyle)
          .copyWith(color: style?.timestampColor ?? colors.mutedForeground),
      text: text,
      // Dots as well as a softer color, which is not the only sign.
      interim: text.copyWith(
        color: style?.interimColor ?? colors.mutedForeground,
        decoration: TextDecoration.underline,
        decorationStyle: TextDecorationStyle.dotted,
        decorationThickness: 2,
        decorationColor:
            style?.interimDecorationColor ??
            colors.primary.withValues(alpha: 0.6),
      ),
      bubbleRadius:
          style?.bubbleRadius ?? BorderRadius.circular(theme.radiusLg),
      bubblePadding:
          style?.bubblePadding ??
          EdgeInsets.symmetric(
            horizontal: theme.spacingMd,
            vertical: theme.spacingSm,
          ),
      bubbles: {
        // Light enough for muted text to be read on it.
        RefractionTranscriptSide.me:
            style?.meBackground ?? colors.primarySoft.withValues(alpha: 0.9),
        RefractionTranscriptSide.them: style?.themBackground ?? colors.muted,
      },
    );
  }

  const _Look._({
    required this.padding,
    required this.gap,
    required this.lineGap,
    required this.nameGap,
    required this.speakerColor,
    required this.speaker,
    required this.timestamp,
    required this.text,
    required this.interim,
    required this.bubbleRadius,
    required this.bubblePadding,
    required this.bubbles,
  });
}

/// One speaker's name with what they said in a row.
class _Block extends StatelessWidget {
  final _TranscriptBlock block;
  final _Look look;
  final double maxWidth;
  final String interimLabel;

  const _Block({
    super.key,
    required this.block,
    required this.look,
    required this.maxWidth,
    required this.interimLabel,
  });

  @override
  Widget build(BuildContext context) {
    final _TranscriptBlock(:first, :entries) = block;
    final side = first.side;
    final words = Column(
      crossAxisAlignment: side == null
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.start,
      spacing: look.lineGap,
      children: [
        SelectableLine(
          child: Semantics(
            container: true,
            child: Row(
              mainAxisSize: side == null ? MainAxisSize.max : MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: look.nameGap,
              children: [
                Flexible(
                  child: Text(
                    first.speaker,
                    style: look.speaker.copyWith(
                      color: first.speakerColor ?? look.speakerColor,
                    ),
                  ),
                ),
                if (first.timestamp case final time?)
                  Text(time, style: look.timestamp),
              ],
            ),
          ),
        ),
        for (final entry in entries)
          SelectableLine(
            child: Semantics(
              container: true,
              child: entry.interim
                  ? Text(
                      entry.text,
                      semanticsLabel: '${entry.text} ($interimLabel)',
                      style: look.interim,
                    )
                  : Text(entry.text, style: look.text),
            ),
          ),
      ],
    );
    if (side == null) return words;
    return Align(
      alignment: switch (side) {
        RefractionTranscriptSide.me => AlignmentDirectional.centerEnd,
        RefractionTranscriptSide.them => AlignmentDirectional.centerStart,
      },
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: look.bubbles[side],
            borderRadius: look.bubbleRadius,
          ),
          child: Padding(padding: look.bubblePadding, child: words),
        ),
      ),
    );
  }
}
