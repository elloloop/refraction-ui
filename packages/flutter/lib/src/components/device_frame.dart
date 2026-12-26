import 'package:flutter/material.dart';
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
  /// The body of the device around the screen, and the notch.
  final Color? bodyColor;

  /// How wide the body is around the screen.
  final double? bodyWidth;

  /// The line around the body, which tells it from a dark page.
  final Color? edgeColor;

  /// The outer corners. The screen's follow from them.
  final double? radius;

  /// The shadow under the device.
  final List<BoxShadow>? shadow;

  /// The screen.
  final Color? screenColor;

  /// The bar at the foot of the screen.
  final Color? indicatorColor;

  /// Creates a style. Everything is optional.
  const RefractionDeviceFrameStyle({
    this.bodyColor,
    this.bodyWidth,
    this.edgeColor,
    this.radius,
    this.shadow,
    this.screenColor,
    this.indicatorColor,
  });

  @override
  RefractionDeviceFrameStyle merge(RefractionDeviceFrameStyle? other) {
    if (other == null) return this;
    return RefractionDeviceFrameStyle(
      bodyColor: bodyColor ?? other.bodyColor,
      bodyWidth: bodyWidth ?? other.bodyWidth,
      edgeColor: edgeColor ?? other.edgeColor,
      radius: radius ?? other.radius,
      shadow: shadow ?? other.shadow,
      screenColor: screenColor ?? other.screenColor,
      indicatorColor: indicatorColor ?? other.indicatorColor,
    );
  }
}

const double _notchDepth = 30;
const double _notchRadius = 16;
const double _indicatorHeight = 5;

/// A phone or a tablet around its content.
///
/// It is as large as a real one, and so is what is on its screen: put it in a
/// [FittedBox] to draw all of it smaller.
///
/// Mirrors the `@refraction-ui/device-frame` React component.
class RefractionDeviceFrame extends StatelessWidget {
  /// The type of device to render.
  final RefractionDeviceType device;

  /// The orientation of the device.
  final RefractionDeviceOrientation orientation;

  /// The content to display inside the device screen.
  final Widget? child;

  /// The look of this one frame. What it leaves out comes from the
  /// [RefractionDeviceFrameStyle] of the theme, and then from its tokens.
  final RefractionDeviceFrameStyle? style;

  /// Creates a [RefractionDeviceFrame].
  const RefractionDeviceFrame({
    super.key,
    this.device = RefractionDeviceType.iphone,
    this.orientation = RefractionDeviceOrientation.portrait,
    this.child,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final look = RefractionComponentStyle.resolve<RefractionDeviceFrameStyle>(
      context,
      style,
    );
    final spec = _deviceSpecs[device]!;
    final isLandscape = orientation == RefractionDeviceOrientation.landscape;

    final frameWidth = isLandscape ? spec.height : spec.width;
    final frameHeight = isLandscape ? spec.width : spec.height;

    // token-check: allow the body of a phone is black in every theme
    final body = look?.bodyColor ?? Colors.black;
    final bodyWidth = look?.bodyWidth ?? spec.borderWidth;
    final radius = look?.radius ?? spec.radius;
    const notchCorner = Radius.circular(_notchRadius);

    return Semantics(
      label:
          '${_deviceLabels[device]} device frame in ${orientation.name} orientation',
      image: true,
      child: Container(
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
                color: look?.screenColor ?? colors.background,
                child: child,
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
                    width: isLandscape ? _notchDepth : spec.width * 0.4,
                    height: isLandscape ? spec.width * 0.4 : _notchDepth,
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
                      width: frameWidth * 0.35,
                      height: _indicatorHeight,
                      decoration: BoxDecoration(
                        color:
                            look?.indicatorColor ??
                            colors.foreground.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(theme.radiusPill),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
