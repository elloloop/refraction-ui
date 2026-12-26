import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Makes a button the heading of what follows it, so that a screen reader
/// stops at it when it goes from heading to heading.
///
/// In a browser the heading stands around the button, because one element
/// cannot be both. Elsewhere the two are one thing to a screen reader.
class HeadingButton extends StatelessWidget {
  /// The heading's level, from 1 to 6.
  final int level;

  /// The button.
  final Widget child;

  const HeadingButton({super.key, required this.level, required this.child});

  @override
  Widget build(BuildContext context) {
    final heading = Semantics(
      container: kIsWeb,
      explicitChildNodes: kIsWeb,
      header: true,
      headingLevel: level,
      child: child,
    );
    return kIsWeb ? heading : MergeSemantics(child: heading);
  }
}
