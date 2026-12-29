import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../theme/refraction_component_style.dart';

/// Lifetime of a floating reaction in milliseconds.
const int refractionReactionLifetimeMs = 3000;

/// Data class representing a single transient emoji reaction.
class RefractionFloatingReaction {
  /// Unique identifier for this reaction.
  final String id;

  /// The emoji character to display, e.g. '👋' or '❤️'.
  final String emoji;

  /// Horizontal offset bucket (0-indexed).
  final int lane;

  /// Creates a [RefractionFloatingReaction].
  const RefractionFloatingReaction({
    required this.id,
    required this.emoji,
    this.lane = 0,
  });
}

/// The look of [RefractionFloatingReactions].
///
/// ```dart
/// RefractionFloatingReactionsStyle(size: 56, offset: 40)
/// ```
class RefractionFloatingReactionsStyle
    extends RefractionComponentStyle<RefractionFloatingReactionsStyle> {
  /// The size of an emoji.
  final double? size;

  /// How far above the bottom edge an emoji appears.
  final double? offset;

  /// Creates a style. Everything is optional.
  const RefractionFloatingReactionsStyle({this.size, this.offset});

  @override
  RefractionFloatingReactionsStyle merge(
    RefractionFloatingReactionsStyle? other,
  ) {
    if (other == null) return this;
    return RefractionFloatingReactionsStyle(
      size: size ?? other.size,
      offset: offset ?? other.offset,
    );
  }
}

/// The reactions of a [RefractionFloatingReactions]. [emit] sends one up, and
/// it goes by itself when it has faded.
///
/// ```dart
/// final reactions = RefractionFloatingReactionsController();
///
/// ListenableBuilder(
///   listenable: reactions,
///   builder: (context, _) =>
///       RefractionFloatingReactions(reactions: reactions.reactions),
/// )
///
/// RefractionButton(
///   onPressed: () => reactions.emit('👋', lane: 2),
///   child: const Text('Wave'),
/// )
/// ```
class RefractionFloatingReactionsController extends ChangeNotifier {
  final _reactions = <RefractionFloatingReaction>[];
  final _timers = <String, Timer>{};
  int _sent = 0;

  /// The reactions that can be seen now, the newest last.
  List<RefractionFloatingReaction> get reactions =>
      List.unmodifiable(_reactions);

  /// Sends [emoji] up its [lane]. Give it the [id] that your app has for it, and
  /// a reaction that arrives twice is shown once.
  void emit(String emoji, {String? id, int lane = 0}) {
    final name = id ?? 'reaction-${_sent++}';
    if (_timers.containsKey(name)) return;
    _reactions.add(
      RefractionFloatingReaction(id: name, emoji: emoji, lane: lane),
    );
    _timers[name] = Timer(
      const Duration(milliseconds: refractionReactionLifetimeMs),
      () {
        _timers.remove(name);
        _reactions.removeWhere((reaction) => reaction.id == name);
        notifyListeners();
      },
    );
    notifyListeners();
  }

  /// Removes every reaction at once.
  void clear() {
    if (_reactions.isEmpty) return;
    _stop();
    notifyListeners();
  }

  void _stop() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
    _reactions.clear();
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }
}

/// Emoji that float up over a call or a live stream, and fade away.
///
/// It fills its parent, such as a [Stack] over the video, and lets every press
/// through. For a reader who asked for less motion a reaction stays where it
/// appeared and only fades.
///
/// A [RefractionFloatingReactionsController] keeps the list. To hold a reaction
/// still, use a [RefractionReactionBurst].
class RefractionFloatingReactions extends StatelessWidget {
  /// The reactions that can be seen now. Take one off
  /// [refractionReactionLifetimeMs] after it came.
  final List<RefractionFloatingReaction> reactions;

  /// How many lanes the overlay is divided into, from left to right. 5 by
  /// default.
  final int lanes;

  /// What a screen reader calls the place where reactions arrive.
  final String semanticLabel;

  /// The look of this one overlay. What it leaves out comes from the
  /// [RefractionFloatingReactionsStyle] of the theme.
  final RefractionFloatingReactionsStyle? style;

  /// Creates a [RefractionFloatingReactions] overlay.
  const RefractionFloatingReactions({
    super.key,
    required this.reactions,
    this.lanes = 5,
    this.semanticLabel = 'Reactions',
    this.style,
  });

  @override
  Widget build(BuildContext context) => IgnorePointer(
    // Each reaction is its own live node, so what arrives is heard by itself
    // and what is there already is not said again.
    child: Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.status,
      label: semanticLabel,
      child: _Lanes(
        reactions: reactions,
        lanes: lanes,
        style: style,
        floats: true,
      ),
    ),
  );
}

/// One reaction held still, for a preview or a picture of the moment. Like a
/// [RefractionFloatingReactions], where reactions float away, it fills its
/// parent.
///
/// A screen reader does not read it.
class RefractionReactionBurst extends StatelessWidget {
  /// The emoji to draw.
  final String emoji;

  /// The lane it stands in, counted from 0 at the left.
  final int lane;

  /// How many lanes its parent is divided into. 5 by default.
  final int lanes;

  /// The look of this one reaction. What it leaves out comes from the
  /// [RefractionFloatingReactionsStyle] of the theme.
  final RefractionFloatingReactionsStyle? style;

  /// Creates a reaction that holds still.
  const RefractionReactionBurst({
    super.key,
    required this.emoji,
    this.lane = 0,
    this.lanes = 5,
    this.style,
  });

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: _Lanes(
        reactions: [
          RefractionFloatingReaction(id: '', emoji: emoji, lane: lane),
        ],
        lanes: lanes,
        style: style,
        floats: false,
      ),
    ),
  );
}

/// Every reaction over the middle of its lane.
class _Lanes extends StatelessWidget {
  final List<RefractionFloatingReaction> reactions;
  final int lanes;
  final RefractionFloatingReactionsStyle? style;

  /// Whether they rise and fade.
  final bool floats;

  const _Lanes({
    required this.reactions,
    required this.lanes,
    required this.style,
    required this.floats,
  });

  /// The middle of a lane, as a share of the width.
  double _middle(int lane) {
    if (lanes <= 0) return 0.5;
    return (lane.clamp(0, lanes - 1) + 0.5) / lanes;
  }

  @override
  Widget build(BuildContext context) {
    final style = RefractionComponentStyle.resolve(context, this.style);
    final size = style?.size ?? 32;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        final rise = height.isFinite && height > 0 ? height * 0.8 : 200.0;
        return ClipRect(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (final reaction in reactions)
                Positioned(
                  key: ValueKey(reaction.id),
                  // A lane at the edge of a narrow place would cut it.
                  left: (width * _middle(reaction.lane)).clamp(
                    size / 2,
                    math.max(size / 2, width - size / 2),
                  ),
                  bottom: style?.offset ?? 16,
                  child: FractionalTranslation(
                    translation: const Offset(-0.5, 0),
                    // Heard as it arrives, whether or not it may move.
                    child: Semantics(
                      container: true,
                      liveRegion: true,
                      child: floats
                          ? _Floating(
                              rise: rise,
                              child: _emoji(reaction.emoji, size),
                            )
                          : _emoji(reaction.emoji, size),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _emoji(String emoji, double size) =>
      Text(emoji, style: TextStyle(fontSize: size, height: 1));
}

/// Takes [child] up and lets it fade.
class _Floating extends StatefulWidget {
  /// How far it goes up.
  final double rise;
  final Widget child;

  const _Floating({required this.rise, required this.child});

  @override
  State<_Floating> createState() => _FloatingState();
}

class _FloatingState extends State<_Floating>
    with SingleTickerProviderStateMixin {
  late final AnimationController _life;
  late final CurvedAnimation _rise;
  late final CurvedAnimation _fade;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _life = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: refractionReactionLifetimeMs),
      // It is how long a reaction can be seen. The default runs through it at
      // once where the system asks for less motion, and nobody would see it.
      animationBehavior: AnimationBehavior.preserve,
    )..forward();
    _rise = CurvedAnimation(parent: _life, curve: Curves.easeOut);
    // Over the last fifth of its life, easing out.
    _fade = CurvedAnimation(
      parent: _life,
      curve: const Interval(0.8, 1, curve: Curves.easeOut),
    );
    _opacity = ReverseAnimation(_fade);
  }

  @override
  void dispose() {
    _rise.dispose();
    _fade.dispose();
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return AnimatedBuilder(
      animation: _rise,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, still ? 0 : -widget.rise * _rise.value),
        child: child,
      ),
      child: FadeTransition(opacity: _opacity, child: widget.child),
    );
  }
}
