import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

/// The package's own icons of [shape].
Finder findLineIcon(RefractionIconShape shape) => find.byWidgetPredicate(
  (widget) => widget is RefractionIcon && widget.shape == shape,
  description: 'RefractionIcon $shape',
);

/// An icon by what names it: one of the package's own drawings, or an
/// [IconData] that a user passed.
Finder findIcon(Object icon) => icon is RefractionIconShape
    ? findLineIcon(icon)
    : find.byIcon(icon as IconData);

/// The drawing itself of the icons of [shape], which keeps its size where the
/// icon's box is stretched, as a button does.
Finder drawnLineIcon(RefractionIconShape shape) => find.descendant(
  of: findLineIcon(shape),
  matching: find.byType(CustomPaint),
);
