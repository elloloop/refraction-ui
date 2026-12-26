import 'package:flutter/painting.dart';

import '../components/input.dart' show RefractionInputSize;
import '../theme/refraction_theme_data.dart';

/// How high a field is that is typed into, and how large its text, in each of
/// its sizes.
extension FieldSize on RefractionInputSize {
  /// The least height, which grows with larger text.
  double heightIn(RefractionThemeData data) => switch (this) {
    RefractionInputSize.sm => data.controlHeightSm,
    RefractionInputSize.defaultSize => data.controlHeightMd,
    RefractionInputSize.lg => data.controlHeightLg,
  };

  /// The text and the hint.
  TextStyle textIn(RefractionThemeData data) {
    final type = data.resolvedTypography;
    return switch (this) {
      RefractionInputSize.sm => type.body.copyWith(
        fontSize: type.caption.fontSize,
      ),
      RefractionInputSize.defaultSize => type.body,
      RefractionInputSize.lg => type.body.apply(fontSizeDelta: 2),
    };
  }
}
