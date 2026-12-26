import 'dart:math' as math;

import 'package:flutter/material.dart';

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

/// A controlled overlay that renders transient emoji reactions floating upward.
///
/// Intended to be positioned absolutely (e.g., in a [Stack]) over a video or
/// meeting surface. For a reader who asked for less motion a reaction stays
/// where it appeared and only fades.
class RefractionFloatingReactions extends StatelessWidget {
  /// Controlled list of reactions currently visible in the overlay.
  final List<RefractionFloatingReaction> reactions;

  /// Total number of horizontal lane buckets used to spread reactions. Defaults to 5.
  final int lanes;

  /// The look of this one overlay. What it leaves out comes from the
  /// [RefractionFloatingReactionsStyle] of the theme.
  final RefractionFloatingReactionsStyle? style;

  /// Creates a [RefractionFloatingReactions] overlay.
  const RefractionFloatingReactions({
    super.key,
    required this.reactions,
    this.lanes = 5,
    this.style,
  });

  /// The middle of a lane, as a share of the width.
  double _laneCentre(int lane) {
    if (lanes <= 0) return 0.5;
    return (lane.clamp(0, lanes - 1) + 0.5) / lanes;
  }

  @override
  Widget build(BuildContext context) {
    final style = RefractionComponentStyle.resolve(context, this.style);
    final size = style?.size ?? 32;
    final offset = style?.offset ?? 16;
    return IgnorePointer(
      child: Semantics(
        container: true,
        label: 'Reactions status',
        liveRegion: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;
            return ClipRect(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  for (final reaction in reactions)
                    Positioned(
                      key: ValueKey(reaction.id),
                      // A lane at the edge of a narrow place would cut it.
                      left: (width * _laneCentre(reaction.lane)).clamp(
                        size / 2,
                        math.max(size / 2, width - size / 2),
                      ),
                      bottom: offset,
                      child: FractionalTranslation(
                        translation: const Offset(-0.5, 0),
                        child: _FloatingReactionItem(
                          emoji: reaction.emoji,
                          size: size,
                          rise: height.isFinite && height > 0
                              ? height * 0.8
                              : 200,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _FloatingReactionItem extends StatefulWidget {
  final String emoji;
  final double size;

  /// How far it goes up.
  final double rise;

  const _FloatingReactionItem({
    required this.emoji,
    required this.size,
    required this.rise,
  });

  @override
  State<_FloatingReactionItem> createState() => _FloatingReactionItemState();
}

class _FloatingReactionItemState extends State<_FloatingReactionItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _life;
  late final CurvedAnimation _rise;
  late final CurvedAnimation _fade;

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
    _fade = CurvedAnimation(
      parent: ReverseAnimation(_life),
      curve: const Interval(0, 0.2),
    );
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
      child: FadeTransition(
        opacity: _fade,
        child: Text(
          widget.emoji,
          style: TextStyle(fontSize: widget.size, height: 1),
        ),
      ),
    );
  }
}
