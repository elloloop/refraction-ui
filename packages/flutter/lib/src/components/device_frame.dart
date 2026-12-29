import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;

import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The type of device to display.
enum RefractionDeviceType {
  /// iPhone device frame.
  iphone,

  /// iPad device frame.
  ipad,

  /// Generic Android phone frame.
  androidPhone,

  /// Generic Android tablet frame.
  androidTablet,
}

/// The orientation of the device frame.
enum RefractionDeviceOrientation {
  /// Portrait orientation (taller than it is wide).
  portrait,

  /// Landscape orientation (wider than it is tall).
  landscape,
}

class _DeviceSpec {
  final double width;
  final double height;
  final double radius;
  final double borderWidth;
  final bool notch;
  final bool homeIndicator;

  const _DeviceSpec({
    required this.width,
    required this.height,
    required this.radius,
    required this.borderWidth,
    required this.notch,
    required this.homeIndicator,
  });
}

const _deviceSpecs = {
  RefractionDeviceType.iphone: _DeviceSpec(
    width: 375,
    height: 812,
    radius: 44,
    borderWidth: 6,
    notch: true,
    homeIndicator: true,
  ),
  RefractionDeviceType.ipad: _DeviceSpec(
    width: 810,
    height: 1080,
    radius: 18,
    borderWidth: 6,
    notch: false,
    homeIndicator: true,
  ),
  RefractionDeviceType.androidPhone: _DeviceSpec(
    width: 360,
    height: 800,
    radius: 24,
    borderWidth: 4,
    notch: false,
    homeIndicator: false,
  ),
  RefractionDeviceType.androidTablet: _DeviceSpec(
    width: 800,
    height: 1280,
    radius: 16,
    borderWidth: 4,
    notch: false,
    homeIndicator: false,
  ),
};

const _deviceLabels = {
  RefractionDeviceType.iphone: 'iPhone',
  RefractionDeviceType.ipad: 'iPad',
  RefractionDeviceType.androidPhone: 'Android Phone',
  RefractionDeviceType.androidTablet: 'Android Tablet',
};

/// The look of a [RefractionDeviceFrame].
///
/// What a field leaves out comes from the theme's tokens, or from the device
/// that is drawn: its body is black in every theme, as wide and as round as
/// that of a real one.
class RefractionDeviceFrameStyle
    extends RefractionComponentStyle<RefractionDeviceFrameStyle> {
  /// How large the device is drawn, with everything on its screen: `0.5` is
  /// half its size. It is laid out at its real size all the same.
  final double? scale;

  /// The body of the device around the screen, and the notch.
  final Color? borderColor;

  /// How wide the body is around the screen.
  final double? borderWidth;

  /// The line around the body, which tells it from a dark page. It is a pixel
  /// wide at any [scale].
  final Color? edgeColor;

  /// The outer corners. The screen's follow from them.
  final double? radius;

  /// The shadow under the device.
  final List<BoxShadow>? shadow;

  /// The screen.
  final Color? background;

  /// The text and the icons on the screen.
  final Color? foreground;

  /// The bar at the foot of the screen.
  final Color? indicatorBackground;

  /// Corrections for single devices.
  final Map<RefractionDeviceType, RefractionDeviceFrameStyle> devices;

  /// Creates a style. Everything is optional.
  const RefractionDeviceFrameStyle({
    this.scale,
    this.borderColor,
    this.borderWidth,
    this.edgeColor,
    this.radius,
    this.shadow,
    this.background,
    this.foreground,
    this.indicatorBackground,
    this.devices = const {},
  });

  @override
  RefractionDeviceFrameStyle merge(RefractionDeviceFrameStyle? other) {
    if (other == null) return this;
    return RefractionDeviceFrameStyle(
      scale: scale ?? other.scale,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      edgeColor: edgeColor ?? other.edgeColor,
      radius: radius ?? other.radius,
      shadow: shadow ?? other.shadow,
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      indicatorBackground: indicatorBackground ?? other.indicatorBackground,
      devices: devices.isEmpty ? other.devices : devices,
    );
  }

  /// This style with what it says for [device] on top.
  RefractionDeviceFrameStyle of(RefractionDeviceType device) =>
      devices[device]?.merge(this) ?? this;
}

const double _notchDepth = 30;
const double _notchRadius = 16;
const double _indicatorHeight = 5;

/// [width] as a browser draws an outline that wide: on whole device pixels,
/// rounded down, and never gone.
double _onWholePixels(double width, double pixelRatio) => width <= 0
    ? 0
    : math.max(1.0, (width * pixelRatio).floorToDouble()) / pixelRatio;

/// A phone or a tablet around its content.
///
/// It is as large as a real one, and so is what is on its screen;
/// [RefractionDeviceFrameStyle.scale] draws all of it smaller. A screen reader
/// takes it for one picture, and [semanticLabel] says what is on it.
///
/// Mirrors the `@refraction-ui/device-frame` React component.
class RefractionDeviceFrame extends StatelessWidget {
  /// Which device is drawn.
  final RefractionDeviceType device;

  /// How it is held.
  final RefractionDeviceOrientation orientation;

  /// What is on the screen.
  final Widget? child;

  /// What is on the screen, for a screen reader. Without it, it says which
  /// device this is and how it is held.
  final String? semanticLabel;

  /// The look of this one frame. What it leaves out comes from the
  /// [RefractionDeviceFrameStyle] of the theme, and then from its tokens.
  final RefractionDeviceFrameStyle? style;

  /// Creates a [RefractionDeviceFrame].
  const RefractionDeviceFrame({
    super.key,
    this.device = RefractionDeviceType.iphone,
    this.orientation = RefractionDeviceOrientation.portrait,
    this.child,
    this.semanticLabel,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final themed = theme.componentStyle<RefractionDeviceFrameStyle>()?.of(
      device,
    );
    final look = style?.of(device).merge(themed) ?? themed;
    final spec = _deviceSpecs[device]!;
    final isLandscape = orientation == RefractionDeviceOrientation.landscape;

    final frameWidth = isLandscape ? spec.height : spec.width;
    final frameHeight = isLandscape ? spec.width : spec.height;

    // token-check: allow the body of a phone is black in every theme
    final body = look?.borderColor ?? Colors.black;
    final radius = look?.radius ?? spec.radius;
    final scale = look?.scale ?? 1;
    final ownWidth = look?.borderWidth ?? spec.borderWidth;
    final bodyWidth = scale == 1
        ? ownWidth
        : _onWholePixels(
                ownWidth * scale,
                MediaQuery.devicePixelRatioOf(context),
              ) /
              scale;
    final foreground = look?.foreground ?? colors.foreground;
    // The notch and the bar are parts of the screen, not of the whole device.
    final notchLength = (spec.width - bodyWidth * 2) * 0.4;
    const notchCorner = Radius.circular(_notchRadius);

    final frame = Container(
      width: frameWidth,
      height: frameHeight,
      decoration: BoxDecoration(
        color: body,
        border: Border.all(color: body, width: bodyWidth),
        borderRadius: BorderRadius.circular(radius),
        boxShadow: look?.shadow ?? theme.elevationLg,
      ),
      foregroundDecoration: BoxDecoration(
        border: Border.all(
          color: look?.edgeColor ?? colors.foreground.withValues(alpha: 0.2),
          width: 1 / scale,
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(
              (radius - bodyWidth).clamp(0.0, double.infinity),
            ),
            child: Container(
              color: look?.background ?? colors.background,
              child: DefaultTextStyle.merge(
                style: TextStyle(color: foreground),
                child: IconTheme.merge(
                  data: IconThemeData(color: foreground),
                  child: child ?? const SizedBox.shrink(),
                ),
              ),
            ),
          ),
          // The notch stays at the head of a phone that is turned.
          if (spec.notch)
            IgnorePointer(
              child: Align(
                alignment: isLandscape
                    ? Alignment.centerLeft
                    : Alignment.topCenter,
                child: Container(
                  width: isLandscape ? _notchDepth : notchLength,
                  height: isLandscape ? notchLength : _notchDepth,
                  decoration: BoxDecoration(
                    color: body,
                    borderRadius: isLandscape
                        ? const BorderRadius.horizontal(right: notchCorner)
                        : const BorderRadius.vertical(bottom: notchCorner),
                    // It reaches under the body, or a frame that is drawn
                    // smaller shows a seam between the two.
                    boxShadow: [
                      BoxShadow(
                        color: body,
                        offset: isLandscape
                            ? const Offset(-1, 0)
                            : const Offset(0, -1),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (spec.homeIndicator)
            IgnorePointer(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    width: (frameWidth - bodyWidth * 2) * 0.35,
                    height: _indicatorHeight,
                    decoration: BoxDecoration(
                      color:
                          look?.indicatorBackground ??
                          colors.foreground.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(theme.radiusPill),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    return Semantics(
      label:
          semanticLabel ??
          '${_deviceLabels[device]} device frame in ${orientation.name} orientation',
      image: true,
      container: true,
      excludeSemantics: true,
      child: scale == 1
          // As large as a real one also where there is less room.
          ? OverflowBox(
              fit: OverflowBoxFit.deferToChild,
              alignment: AlignmentDirectional.topStart,
              minWidth: 0,
              maxWidth: double.infinity,
              minHeight: 0,
              maxHeight: double.infinity,
              child: frame,
            )
          : SizedBox(
              width: frameWidth * scale,
              height: frameHeight * scale,
              child: FittedBox(child: frame),
            ),
    );
  }
}
