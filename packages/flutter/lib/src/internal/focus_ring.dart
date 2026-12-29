import 'package:flutter/widgets.dart';

import '../theme/refraction_theme.dart';

/// The focus ring of a small control, to draw over it: a line that stands
/// [gap] off its edge, so that the ring and the control are told apart. It
/// takes no room, and its corners are round about those of the control.
///
/// With a [gap] of `-width` the line lies inside the edge, for a row that fills
/// a list and would have its ring cut off.
///
/// Null while it is not [shown], or in a theme without a ring.
BoxDecoration? focusRing({
  required bool shown,
  required Color color,
  required double width,
  BorderRadius? borderRadius,
  BoxShape shape = BoxShape.rectangle,
  double gap = 2,
}) {
  if (!shown || width <= 0) return null;
  return BoxDecoration(
    shape: shape,
    // Square corners stay square: a rounded rectangle without a radius would
    // be given one as it is made larger.
    borderRadius: borderRadius == BorderRadius.zero ? null : borderRadius,
    border: Border.all(
      color: color,
      width: width,
      strokeAlign: BorderSide.strokeAlignOutside + 2 * gap / width,
    ),
  );
}

/// The [focusRing] gap of a text field or a select: half of the ring lies over
/// the field's outline and half outside of it, so the outline seems to grow.
const double fieldRingGap = -1;

/// How long a control takes from one state to another, which is [own] where its
/// style says so; no time at all for a person who asked for less motion.
Duration motionOf(BuildContext context, [Duration? own]) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : own ?? RefractionTheme.of(context).data.motionDuration;
