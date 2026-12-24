import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../internal/pressable.dart';
import '../theme/refraction_theme.dart';
import 'avatar.dart';

/// A person who wrote in a thread, for a [RefractionThreadSummary].
@immutable
class RefractionThreadParticipant {
  /// The person's name. Its initials stand in for a missing picture.
  final String name;

  /// The address of the person's picture.
  final String? imageUrl;

  /// Creates a person who wrote in a thread.
  const RefractionThreadParticipant({required this.name, this.imageUrl});

  String get _initials => [
    for (final word in name.trim().split(RegExp(r'\s+')).take(2))
      if (word.isNotEmpty) word.characters.first,
  ].join();
}

/// The line under a message that opens its thread: who answered, how many
/// answers there are, and when the last one came.
///
/// The whole line is one button.
///
/// ```dart
/// RefractionThreadSummary(
///   label: '12 replies',
///   detail: 'Last reply 2 hours ago',
///   participants: [
///     for (final person in thread.people)
///       RefractionThreadParticipant(name: person.name),
///   ],
///   onPressed: openThread,
/// )
/// ```
class RefractionThreadSummary extends StatelessWidget {
  /// The main words, such as "12 replies".
  final String label;

  /// More words after the label. They move to a second line where the first is
  /// full.
  final String? detail;

  /// Who wrote in the thread, the most important first.
  final List<RefractionThreadParticipant> participants;

  /// The most pictures to draw.
  final int maxAvatars;

  /// Opens the thread. Without it the line is disabled.
  final VoidCallback? onPressed;

  /// What a screen reader says in place of [label] and [detail].
  final String? semanticLabel;

  /// Creates the line that opens a thread.
  const RefractionThreadSummary({
    super.key,
    required this.label,
    required this.onPressed,
    this.detail,
    this.participants = const [],
    this.maxAvatars = 3,
    this.semanticLabel,
  }) : assert(maxAvatars >= 0, 'maxAvatars must not be negative');

  static const double _avatarSize = 20;
  static const double _ring = 2;
  static const double _overlap = 6;

  Widget _avatars(Color background) {
    final shown = participants.take(maxAvatars).toList();
    const size = _avatarSize + 2 * _ring;
    const step = size - _overlap;
    return SizedBox(
      width: size + step * (shown.length - 1),
      height: size,
      child: Stack(
        children: [
          for (final (index, person) in shown.indexed)
            PositionedDirectional(
              start: step * index,
              child: Container(
                padding: const EdgeInsets.all(_ring),
                decoration: BoxDecoration(
                  color: background,
                  shape: BoxShape.circle,
                ),
                child: RefractionAvatar(
                  imageUrl: person.imageUrl,
                  fallbackText: person._initials,
                  size: _avatarSize,
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final detail = this.detail?.trim() ?? '';
    final name =
        semanticLabel ??
        [
          for (final part in [label.trim(), detail])
            if (part.isNotEmpty) part,
        ].join(', ');

    return Pressable(
      onPressed: onPressed,
      builder: (context, hovered, focused) => Semantics(
        label: name,
        child: ExcludeSemantics(
          child: Opacity(
            opacity: onPressed == null ? 0.5 : 1,
            child: Container(
              constraints: const BoxConstraints(minHeight: 32),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                color: hovered ? colors.accent : null,
                borderRadius: BorderRadius.circular(theme.radiusMd),
              ),
              foregroundDecoration: BoxDecoration(
                borderRadius: BorderRadius.circular(theme.radiusMd),
                border: focused
                    ? Border.all(color: colors.ring, width: 2)
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  if (math.min(participants.length, maxAvatars) > 0)
                    _avatars(hovered ? colors.accent : colors.background),
                  Flexible(
                    child: Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          label,
                          style: theme.textStyle.copyWith(
                            color: colors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            decoration: hovered
                                ? TextDecoration.underline
                                : null,
                            decorationColor: colors.primary,
                          ),
                        ),
                        if (detail.isNotEmpty)
                          Text(
                            detail,
                            style: theme.textStyle.copyWith(
                              color: colors.mutedForeground,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
