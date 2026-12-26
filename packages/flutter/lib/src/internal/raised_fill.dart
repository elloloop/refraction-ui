import 'package:flutter/painting.dart';

import '../theme/refraction_colors.dart';

const _white = Color(0xFFFFFFFF);

/// Whether the page of [colors] is darker than its text.
bool isDarkPage(RefractionColors colors) =>
    colors.background.computeLuminance() < colors.foreground.computeLuminance();

/// What the chosen one of a row of choices is filled with on its [track].
///
/// In a light theme that is the page. In a dark one the page is darker than the
/// track, and a choice in its colour looks pressed in, so it is the track with
/// some white in it.
Color raisedFill(RefractionColors colors, Color track) => isDarkPage(colors)
    ? Color.alphaBlend(_white.withValues(alpha: 0.14), track)
    : colors.background;

/// The fill of another choice of that row under the pointer: half as light as
/// the chosen one.
Color raisedHoverFill(RefractionColors colors) => isDarkPage(colors)
    ? _white.withValues(alpha: 0.07)
    : colors.background.withValues(alpha: 0.5);
