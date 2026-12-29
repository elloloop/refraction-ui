import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../internal/selectable_words.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// Stands in for the context menu of the browser in a test.
@visibleForTesting
void Function(bool shown)? debugShowBrowserMenu;

/// How [RefractionContentProtection] covers its content. What is left out
/// comes from the tokens of the theme.
class RefractionContentProtectionStyle
    extends RefractionComponentStyle<RefractionContentProtectionStyle> {
  /// The color of the watermark, before [watermarkOpacity].
  final Color? watermarkColor;

  /// How strong the watermark is. Text below it has to stay readable.
  final double? watermarkOpacity;

  /// The text of the watermark, on top of the theme's body text in semibold.
  /// The room between the words grows with its size.
  final TextStyle? watermarkTextStyle;

  /// What lies between locked content and the overlay, so that the overlay can
  /// be read.
  final Color? scrimColor;

  /// The corners of the content, which nothing is drawn outside of. A wrapper
  /// cannot know them, so they are square without this.
  final BorderRadius? borderRadius;

  const RefractionContentProtectionStyle({
    this.watermarkColor,
    this.watermarkOpacity,
    this.watermarkTextStyle,
    this.scrimColor,
    this.borderRadius,
  });

  @override
  RefractionContentProtectionStyle merge(
    RefractionContentProtectionStyle? other,
  ) {
    if (other == null) return this;
    return RefractionContentProtectionStyle(
      watermarkColor: watermarkColor ?? other.watermarkColor,
      watermarkOpacity: watermarkOpacity ?? other.watermarkOpacity,
      watermarkTextStyle:
          other.watermarkTextStyle?.merge(watermarkTextStyle) ??
          watermarkTextStyle,
      scrimColor: scrimColor ?? other.scrimColor,
      borderRadius: borderRadius ?? other.borderRadius,
    );
  }
}

/// A wrapper component that protects child content by obscuring it with a blur,
/// overlay, or watermark until unlocked, and keeps it from being copied.
///
/// While it is locked or watermarked it takes the full width it is given. It is
/// as high as its child, or as the overlay where that is higher.
/// Blurred content is kept from screen readers too. The child keeps its state
/// as it is locked and unlocked.
class RefractionContentProtection extends StatefulWidget {
  /// The child content to protect.
  final Widget child;

  /// Turns the protection on, a lock too. The watermark shows either way.
  final bool enabled;

  /// Whether the text inside cannot be selected with what is around it, and not
  /// be copied or cut with the keyboard. Without it the text can be selected.
  ///
  /// The copy button that a text field or a [SelectableText] shows by itself
  /// is that widget's own: leave it out there with its `contextMenuBuilder`.
  final bool disableCopy;

  /// Whether the browser's context menu stays away while the pointer is over
  /// the content. Only a web page has one.
  final bool disableContextMenu;

  /// Whether the content is currently locked and obscured.
  final bool isLocked;

  /// Optional widget to display over the locked content (e.g. a paywall prompt).
  final Widget? overlay;

  /// The amount of blur to apply when locked. Set to 0 to disable blurring.
  final double blurSigma;

  /// Whether to absorb all pointer events (taps, scrolls) when locked. The
  /// keyboard cannot reach the content then either.
  final bool absorbPointersWhenLocked;

  /// Optional watermark text to tile over the content.
  final String? watermarkText;

  /// Opacity of the watermark text. Wins over the style's.
  final double? watermarkOpacity;

  /// Angle of the watermark text in degrees.
  final double watermarkAngle;

  /// The look of this one.
  final RefractionContentProtectionStyle? style;

  const RefractionContentProtection({
    super.key,
    required this.child,
    this.enabled = true,
    bool? disableCopy,
    @Deprecated('Use disableCopy') bool? preventSelection,
    this.disableContextMenu = true,
    this.isLocked = false,
    this.overlay,
    this.blurSigma = 4.0,
    this.absorbPointersWhenLocked = true,
    this.watermarkText,
    this.watermarkOpacity,
    this.watermarkAngle = -45.0,
    this.style,
  }) : disableCopy = disableCopy ?? preventSelection ?? true;

  /// Whether the text inside cannot be selected.
  @Deprecated('Use disableCopy')
  bool get preventSelection => disableCopy;

  @override
  State<RefractionContentProtection> createState() =>
      _RefractionContentProtectionState();
}

class _RefractionContentProtectionState
    extends State<RefractionContentProtection> {
  /// Moves the child with its state between the open and the locked content.
  final _child = GlobalKey();

  Widget _guarded(Widget content) => widget.enabled && widget.disableContextMenu
      ? _NoBrowserMenu(child: content)
      : content;

  @override
  Widget build(BuildContext context) {
    final isLocked = widget.enabled && widget.isLocked;
    final watermark = widget.watermarkText;

    Widget content = KeyedSubtree(key: _child, child: widget.child);
    content = widget.enabled && widget.disableCopy
        ? Actions(
            actions: {CopySelectionTextIntent: DoNothingAction()},
            child: UnselectableWords(child: content),
          )
        : SelectableWords(child: content);
    if (!isLocked && watermark == null) {
      // As wide as a block of a web page.
      return widget.enabled ? _guarded(_FillWidth(child: content)) : content;
    }

    final theme = RefractionTheme.of(context).data;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final corners = style?.borderRadius ?? BorderRadius.zero;
    final sigma = widget.blurSigma;

    if (isLocked && sigma > 0) {
      // The blur would run out over whatever is beside the content.
      content = ClipRRect(
        borderRadius: corners,
        child: ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: ExcludeSemantics(child: content),
        ),
      );
    }
    if (isLocked && widget.absorbPointersWhenLocked) {
      content = AbsorbPointer(child: ExcludeFocus(child: content));
    }

    final showsOverlay = isLocked && widget.overlay != null;
    final typography = theme.resolvedTypography;
    final covered = _FillWidth(
      child: Stack(
        alignment: Alignment.center,
        fit: StackFit.passthrough,
        children: [
          content,
          if (showsOverlay)
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color:
                        style?.scrimColor ??
                        theme.colors.background.withValues(alpha: 0.6),
                    borderRadius: corners,
                  ),
                ),
              ),
            ),
          if (watermark != null)
            Positioned.fill(
              child: IgnorePointer(
                child: ClipRRect(
                  borderRadius: corners,
                  child: CustomPaint(
                    painter: _WatermarkPainter(
                      text: watermark,
                      angle: widget.watermarkAngle,
                      style: typography.label
                          .copyWith(
                            fontSize: typography.body.fontSize,
                            fontWeight: FontWeight.w600,
                          )
                          .merge(style?.watermarkTextStyle)
                          .copyWith(
                            color: _fade(
                              style?.watermarkColor ?? theme.colors.foreground,
                              widget.watermarkOpacity ??
                                  style?.watermarkOpacity ??
                                  0.08,
                            ),
                          ),
                      textScaler: MediaQuery.textScalerOf(context),
                    ),
                  ),
                ),
              ),
            ),
          if (showsOverlay)
            Center(widthFactor: 1, heightFactor: 1, child: widget.overlay),
        ],
      ),
    );
    return _guarded(covered);
  }

  static Color _fade(Color color, double opacity) =>
      color.withValues(alpha: color.a * opacity);
}

/// As wide as the room there is, where that has an end.
class _FillWidth extends SingleChildRenderObjectWidget {
  const _FillWidth({required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderFillWidth();
}

class _RenderFillWidth extends RenderProxyBox {
  BoxConstraints _fill(BoxConstraints constraints) =>
      constraints.hasBoundedWidth
      ? constraints.tighten(width: constraints.maxWidth)
      : constraints;

  @override
  void performLayout() {
    child!.layout(_fill(constraints), parentUsesSize: true);
    size = child!.size;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      child!.getDryLayout(_fill(constraints));
}

/// Wide scripts and emoji take a full square.
final _fullWidth = RegExp(
  r'[\u1100-\u115F\u2E80-\uA4CF\uAC00-\uD7A3\uF900-\uFAFF\uFE30-\uFE4F\uFF00-\uFF60\p{Extended_Pictographic}]',
  unicode: true,
);

/// Capitals and figures take more room than small letters.
final _wide = RegExp(r'[\p{Lu}\p{Nd}@%&—–mw]', unicode: true);

/// How wide one tile of the watermark is, in units of its text size: an upper
/// estimate of its text and the room after it. The same estimate everywhere, so
/// that the words lie in the same places.
double _tileWidth(String text) {
  var width = 0.0;
  for (final rune in text.runes) {
    final letter = String.fromCharCode(rune);
    width += _fullWidth.hasMatch(letter)
        ? 1.3
        : _wide.hasMatch(letter)
        ? 0.8
        : 0.6;
  }
  return (width + _wordGap).ceilToDouble();
}

/// The room after a word, and the height of a tile, in units of the text size.
const double _wordGap = 4;
const double _tileHeight = 8;

/// Where the base lines of a tile's two rows lie, from its top.
const double _firstRow = 2.5;
const double _secondRow = 6.5;

/// Repeats a text all over its box, in rows of which every second one is moved
/// by half, so that no line through the content stays free of it. The tiles
/// start at the top left corner and are turned around it.
class _WatermarkPainter extends CustomPainter {
  final String text;
  final double angle;
  final TextStyle style;
  final TextScaler textScaler;

  _WatermarkPainter({
    required this.text,
    required this.angle,
    required this.style,
    required this.textScaler,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      // Left to right, so that each copy starts where its tile says.
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
      maxLines: 1,
    )..layout();
    final baseline = painter.computeDistanceToActualBaseline(
      TextBaseline.alphabetic,
    );

    final em = textScaler.scale(style.fontSize!);
    final width = _tileWidth(text) * em;
    final height = _tileHeight * em;
    final turn = angle * math.pi / 180;
    // The box as the turned tiles see it.
    final cos = math.cos(turn);
    final sin = math.sin(turn);
    final corners = [
      for (final corner in [
        Offset.zero,
        size.topRight(Offset.zero),
        size.bottomLeft(Offset.zero),
        size.bottomRight(Offset.zero),
      ])
        Offset(
          corner.dx * cos + corner.dy * sin,
          corner.dy * cos - corner.dx * sin,
        ),
    ];
    final left = corners.map((c) => c.dx).reduce(math.min);
    final right = corners.map((c) => c.dx).reduce(math.max);
    final top = corners.map((c) => c.dy).reduce(math.min);
    final bottom = corners.map((c) => c.dy).reduce(math.max);

    canvas.rotate(turn);
    for (var y = (top / height).floor() * height; y < bottom; y += height) {
      for (var x = (left / width).floor() * width; x < right; x += width) {
        for (final (dx, row) in [
          (0.0, _firstRow),
          (width / 2, _secondRow),
          (-width / 2, _secondRow),
        ]) {
          // A word lies within its tile, as in a pattern.
          canvas
            ..save()
            ..clipRect(Rect.fromLTWH(x, y, width, height));
          painter.paint(canvas, Offset(x + dx, y + row * em - baseline));
          canvas.restore();
        }
      }
    }
    painter.dispose();
  }

  @override
  bool shouldRepaint(_WatermarkPainter old) =>
      text != old.text ||
      angle != old.angle ||
      style != old.style ||
      textScaler != old.textScaler;
}

/// Keeps the browser's context menu away while the pointer is over [child].
class _NoBrowserMenu extends StatefulWidget {
  final Widget child;

  const _NoBrowserMenu({required this.child});

  @override
  State<_NoBrowserMenu> createState() => _NoBrowserMenuState();
}

class _NoBrowserMenuState extends State<_NoBrowserMenu> {
  /// How many protections the pointer is over, nested or side by side.
  static int _holders = 0;

  /// Whether they have taken the menu away, and so owe it back.
  static bool _taken = false;

  /// Whether the pointer is over this one.
  bool _held = false;

  static void _show(bool shown) {
    final stand = debugShowBrowserMenu;
    if (stand != null) return stand(shown);
    if (!kIsWeb) return;
    shown
        ? BrowserContextMenu.enableContextMenu()
        : BrowserContextMenu.disableContextMenu();
  }

  void _hold(bool held) {
    if (held == _held) return;
    _held = held;
    _holders += held ? 1 : -1;
    if (held) {
      if (_taken) return;
      // An app that has taken the menu away itself keeps it that way.
      if (debugShowBrowserMenu == null &&
          (!kIsWeb || !BrowserContextMenu.enabled)) {
        return;
      }
      _taken = true;
      _show(false);
    } else {
      // A pointer that goes from one to the next enters it right away, and
      // the browser is slow to say that its menu is back.
      scheduleMicrotask(() {
        if (_holders > 0 || !_taken) return;
        _taken = false;
        _show(true);
      });
    }
  }

  @override
  void dispose() {
    _hold(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    opaque: false,
    onEnter: (_) => _hold(true),
    onExit: (_) => _hold(false),
    child: widget.child,
  );
}
