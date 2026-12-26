import 'package:flutter/material.dart';

import '../components/keycap.dart';
import '../components/shortcut_listener.dart';
import '../theme/refraction_theme.dart';
import 'shortcut_keys.dart';
import 'spinner_ring.dart';

/// What is in a button: its [child], and while it loads a spinner in the place
/// of it.
class ButtonContent extends StatelessWidget {
  final bool isLoading;

  /// The words beside the spinner. Without them a screen reader still says the
  /// [child].
  final String? loadingLabel;

  /// Whether there is no room for words.
  final bool square;

  final double iconSize;

  /// The room between the spinner and the words.
  final double? gap;

  final Color color;
  final Widget child;

  const ButtonContent({
    super.key,
    required this.isLoading,
    required this.color,
    required this.child,
    this.loadingLabel,
    this.square = false,
    this.iconSize = 16,
    this.gap,
  });

  @override
  Widget build(BuildContext context) {
    if (!isLoading) return child;
    final label = loadingLabel;
    final spinner = SpinnerRing(
      size: iconSize,
      color: color,
      trackColor: color.withValues(alpha: color.a * 0.25),
    );
    return Stack(
      alignment: Alignment.center,
      children: [
        // It holds the width.
        Opacity(
          opacity: 0,
          alwaysIncludeSemantics: label == null,
          child: child,
        ),
        ExcludeSemantics(
          child: label == null || square
              ? spinner
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: gap ?? context.refractionTheme.spacingSm,
                  children: [
                    spinner,
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// Lets the keys of a [shortcut] or an [action] press a button, and shows them
/// on it while Alt is held down. Without either it is the [child].
class ButtonShortcut extends StatelessWidget {
  final String? shortcut;
  final RefractionShortcutAction? action;

  /// What the keys do. Without it they do nothing, and are not shown.
  final VoidCallback? onPressed;

  /// How far the keys are from the button's end.
  final double inset;

  final Widget child;

  const ButtonShortcut({
    super.key,
    required this.shortcut,
    required this.action,
    required this.onPressed,
    required this.inset,
    required this.child,
  });

  /// What a screen reader says of the keys after the name of the button.
  static String? hintOf(String? shortcut, [RefractionShortcutAction? action]) {
    final keys = shortcut ?? action?.shortcut;
    if (keys == null) return null;
    return spokenShortcut(
      keysOfShortcut(keys),
      apple: RefractionKeyPlatform.current == RefractionKeyPlatform.apple,
    );
  }

  @override
  Widget build(BuildContext context) {
    final keys = shortcut ?? action?.shortcut;
    if (keys == null) return child;
    return RefractionShortcutListener(
      keys: keysOfShortcut(keys),
      enabled: onPressed != null,
      onTrigger: () => onPressed?.call(),
      description: action?.description,
      group: action?.group,
      child: RefractionShortcutHint(
        shortcut: onPressed == null ? null : keys,
        inset: inset,
        child: child,
      ),
    );
  }
}
