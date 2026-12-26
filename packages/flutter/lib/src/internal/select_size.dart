import 'package:flutter/widgets.dart';

import '../components/select.dart';
import '../theme/refraction_theme_data.dart';

/// The height and the text of a field of one [size], for every field that
/// opens a list.
(double, TextStyle) selectMeasures(
  RefractionThemeData data,
  RefractionSelectSize? size,
) {
  final type = data.resolvedTypography;
  return switch (size) {
    RefractionSelectSize.sm => (
      data.controlHeightSm,
      type.body.copyWith(fontSize: type.caption.fontSize),
    ),
    RefractionSelectSize.lg => (
      data.controlHeightLg,
      type.body.apply(fontSizeDelta: 2),
    ),
    _ => (data.controlHeightMd, type.body),
  };
}
