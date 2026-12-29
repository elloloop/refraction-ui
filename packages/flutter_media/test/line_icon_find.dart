import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

/// The package's own icons of [shape].
Finder findLineIcon(RefractionIconShape shape) => find.byWidgetPredicate(
  (widget) => widget is RefractionIcon && widget.shape == shape,
  description: 'RefractionIcon $shape',
);
