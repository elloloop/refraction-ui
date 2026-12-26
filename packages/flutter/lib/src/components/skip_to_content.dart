import 'package:flutter/widgets.dart';

import '../internal/focus_ring.dart';
import '../internal/press_actions.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of a [RefractionSkipToContent]. What a field leaves out comes from
/// the theme's tokens.
class RefractionSkipToContentStyle
    extends RefractionComponentStyle<RefractionSkipToContentStyle> {
  /// The fill.
  final Color? background;

  /// The label.
  final Color? foreground;

  /// The line around it.
  final Color? borderColor;

  /// The width of that line.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The room around the label.
  final EdgeInsetsGeometry? padding;

  /// How far it stands from the edges of the screen.
  final double? inset;

  /// The label, on top of the theme's text.
  final TextStyle? textStyle;

  /// The shadow below it.
  final List<BoxShadow>? shadow;

  /// The focus ring.
  final Color? focusRingColor;

  /// Creates a style. Everything is optional.
  const RefractionSkipToContentStyle({
    this.background,
    this.foreground,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.padding,
    this.inset,
    this.textStyle,
    this.shadow,
    this.focusRingColor,
  });

  @override
  RefractionSkipToContentStyle merge(RefractionSkipToContentStyle? other) {
    if (other == null) return this;
    return RefractionSkipToContentStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      padding: padding ?? other.padding,
      inset: inset ?? other.inset,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      shadow: shadow ?? other.shadow,
      focusRingColor: focusRingColor ?? other.focusRingColor,
    );
  }
}

/// A visually hidden widget that becomes visible at the top of the screen
/// when it receives keyboard focus, allowing keyboard users to bypass
/// repetitive navigation and jump straight to the main content.
class RefractionSkipToContent extends StatefulWidget {
  /// The [FocusNode] of the main content area that should receive focus
  /// when this button is activated.
  final FocusNode targetNode;

  /// The text label for the button. Defaults to 'Skip to main content'.
  final String label;

  /// Optional callback invoked when the skip action is triggered.
  final VoidCallback? onSkip;

  /// The look of this one button, before the theme's own style for it.
  final RefractionSkipToContentStyle? style;

  /// Creates a button that shows only while it has the keyboard's focus.
  const RefractionSkipToContent({
    super.key,
    required this.targetNode,
    this.label = 'Skip to main content',
    this.onSkip,
    this.style,
  });

  @override
  State<RefractionSkipToContent> createState() =>
      _RefractionSkipToContentState();
}

class _RefractionSkipToContentState extends State<RefractionSkipToContent>
    with SingleTickerProviderStateMixin {
  final FocusNode _focusNode = FocusNode(debugLabel: 'SkipToContent');
  final OverlayPortalController _portalController = OverlayPortalController();
  late AnimationController _animationController;
  late Animation<Offset> _offsetAnimation;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(vsync: this);
    _offsetAnimation =
        Tween<Offset>(begin: const Offset(0, -1.5), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutCubic,
          ),
        );

    _animationController.addStatusListener((status) {
      if (status == AnimationStatus.dismissed) {
        _portalController.hide();
      }
    });

    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    setState(() {
      _isFocused = _focusNode.hasFocus;
    });
    _animationController.duration = motionOf(context);
    if (_focusNode.hasFocus) {
      _portalController.show();
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _activate() {
    widget.onSkip?.call();
    widget.targetNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return FocusableActionDetector(
      focusNode: _focusNode,
      actions: pressActions(_activate),
      child: SizedBox(
        width: 0,
        height: 0,
        child: OverlayPortal(
          controller: _portalController,
          overlayChildBuilder: (context) {
            final theme = context.refractionTheme;
            final colors = theme.colors;
            final type = theme.resolvedTypography;
            final style = RefractionComponentStyle.resolve(
              context,
              widget.style,
            );
            final inset = style?.inset ?? theme.spacingLg;
            final corners =
                style?.borderRadius ?? BorderRadius.circular(theme.radiusMd);
            return PositionedDirectional(
              top: inset,
              start: inset,
              end: inset,
              child: SafeArea(
                child: Align(
                  alignment: AlignmentDirectional.topStart,
                  heightFactor: 1,
                  child: SlideTransition(
                    position: _offsetAnimation,
                    child: Semantics(
                      button: true,
                      focused: _isFocused,
                      label: widget.label,
                      onTap: _activate,
                      excludeSemantics: true,
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: _activate,
                          child: Container(
                            padding:
                                style?.padding ??
                                EdgeInsets.symmetric(
                                  horizontal: theme.spacingLg,
                                  vertical: theme.spacingMd,
                                ),
                            decoration: BoxDecoration(
                              color: style?.background ?? colors.popover,
                              border: Border.all(
                                color: style?.borderColor ?? colors.border,
                                width: style?.borderWidth ?? theme.borderWidth,
                              ),
                              borderRadius: corners,
                              boxShadow: style?.shadow ?? theme.elevationMd,
                            ),
                            foregroundDecoration: focusRing(
                              shown: _isFocused,
                              color: style?.focusRingColor ?? colors.ring,
                              width: theme.focusRingWidth,
                              borderRadius: corners,
                            ),
                            child: Text(
                              widget.label,
                              style: type.body
                                  .copyWith(
                                    color:
                                        style?.foreground ??
                                        colors.popoverForeground,
                                    fontWeight: type.label.fontWeight,
                                  )
                                  .merge(style?.textStyle),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
