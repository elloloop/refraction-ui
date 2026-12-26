import 'package:flutter/material.dart';
import '../internal/focus_ring.dart';
import '../internal/pressable.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of a [RefractionCollapsibleTrigger]. What a field leaves out comes
/// from the theme's tokens. Everything else is the look of what is put in it.
class RefractionCollapsibleStyle
    extends RefractionComponentStyle<RefractionCollapsibleStyle> {
  /// The fill behind the trigger under the pointer.
  final Color? hoverBackground;

  /// The corners of that fill and of the focus ring.
  final BorderRadius? borderRadius;

  /// The ring around the trigger while it has the keyboard's focus.
  final Color? focusRingColor;

  /// The opacity of a trigger that is disabled.
  final double? disabledOpacity;

  /// Creates a style. Everything is optional.
  const RefractionCollapsibleStyle({
    this.hoverBackground,
    this.borderRadius,
    this.focusRingColor,
    this.disabledOpacity,
  });

  @override
  RefractionCollapsibleStyle merge(RefractionCollapsibleStyle? other) {
    if (other == null) return this;
    return RefractionCollapsibleStyle(
      hoverBackground: hoverBackground ?? other.hoverBackground,
      borderRadius: borderRadius ?? other.borderRadius,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
    );
  }
}

/// A compound widget that expands and collapses its content.
///
/// `RefractionCollapsible` mirrors the `Collapsible` component from the
/// React and Astro Refraction UI packages. It manages the open state and
/// animation controller, which are accessed by its descendant compound parts:
/// [RefractionCollapsibleTrigger] and [RefractionCollapsibleContent].
///
/// It can be used uncontrolled (with [defaultOpen]) or controlled
/// (passing [isOpen] and [onOpenChange]).
///
/// ```dart
/// RefractionCollapsible(
///   child: Column(
///     crossAxisAlignment: CrossAxisAlignment.stretch,
///     children: [
///       RefractionCollapsibleTrigger(
///         child: Container(
///           padding: const EdgeInsets.all(12),
///           decoration: BoxDecoration(border: Border.all()),
///           child: const Text('Toggle Content'),
///         ),
///       ),
///       RefractionCollapsibleContent(
///         child: Container(
///           padding: const EdgeInsets.all(12),
///           child: const Text('This content is collapsible.'),
///         ),
///       ),
///     ],
///   ),
/// )
/// ```
class RefractionCollapsible extends StatefulWidget {
  /// Whether the collapsible is open. If provided, the collapsible operates
  /// in controlled mode.
  final bool? isOpen;

  /// Whether the collapsible is open by default. Only used if [isOpen] is null.
  final bool defaultOpen;

  /// Callback fired when the open state changes.
  final ValueChanged<bool>? onOpenChange;

  /// Whether the collapsible is disabled, preventing the trigger from working.
  final bool disabled;

  /// The widget below this widget in the tree, typically containing a trigger
  /// and content.
  final Widget child;

  /// The look of the trigger, before the theme's own collapsible style.
  final RefractionCollapsibleStyle? style;

  /// Creates a [RefractionCollapsible] state container.
  const RefractionCollapsible({
    super.key,
    this.isOpen,
    this.defaultOpen = false,
    this.onOpenChange,
    this.disabled = false,
    this.style,
    required this.child,
  });

  /// Retrieves the [RefractionCollapsibleState] from the given [context].
  static RefractionCollapsibleState of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_CollapsibleScope>();
    assert(
      scope != null,
      'RefractionCollapsible parts must be wrapped in a RefractionCollapsible.',
    );
    return scope!.state;
  }

  @override
  State<RefractionCollapsible> createState() => RefractionCollapsibleState();
}

/// The state of a [RefractionCollapsible], for its parts.
class RefractionCollapsibleState extends State<RefractionCollapsible>
    with SingleTickerProviderStateMixin {
  late bool _isOpen;

  /// Runs from 0, closed, to 1, open.
  late AnimationController animationController;

  /// Whether the collapsible is currently open.
  bool get isOpen => widget.isOpen ?? _isOpen;

  @override
  void initState() {
    super.initState();
    _isOpen = widget.isOpen ?? widget.defaultOpen;
    animationController = AnimationController(
      vsync: this,
      value: _isOpen ? 1.0 : 0.0,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    animationController.duration = motionOf(context);
  }

  @override
  void didUpdateWidget(RefractionCollapsible oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isOpen != null && widget.isOpen != oldWidget.isOpen) {
      if (widget.isOpen!) {
        animationController.forward();
      } else {
        animationController.reverse();
      }
    }
  }

  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }

  /// Toggles the open state of the collapsible.
  void toggle() {
    if (widget.disabled) return;

    final newValue = !isOpen;

    if (widget.isOpen == null) {
      setState(() {
        _isOpen = newValue;
      });
      if (_isOpen) {
        animationController.forward();
      } else {
        animationController.reverse();
      }
    }

    widget.onOpenChange?.call(newValue);
  }

  @override
  Widget build(BuildContext context) {
    return _CollapsibleScope(
      state: this,
      isOpen: isOpen,
      disabled: widget.disabled,
      style: widget.style,
      child: widget.child,
    );
  }
}

class _CollapsibleScope extends InheritedWidget {
  final RefractionCollapsibleState state;
  final bool isOpen;
  final bool disabled;
  final RefractionCollapsibleStyle? style;

  const _CollapsibleScope({
    required this.state,
    required this.isOpen,
    required this.disabled,
    required this.style,
    required super.child,
  });

  @override
  bool updateShouldNotify(_CollapsibleScope oldWidget) {
    return isOpen != oldWidget.isOpen ||
        disabled != oldWidget.disabled ||
        style != oldWidget.style;
  }
}

/// The button that toggles the collapsible open or closed.
class RefractionCollapsibleTrigger extends StatelessWidget {
  /// The widget to display as the trigger button.
  final Widget child;

  /// Optional callback to run alongside the default toggle behavior.
  final VoidCallback? onTap;

  /// Creates a [RefractionCollapsibleTrigger].
  const RefractionCollapsibleTrigger({
    super.key,
    required this.child,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final state = RefractionCollapsible.of(context);
    final theme = context.refractionTheme;
    final style = RefractionComponentStyle.resolve(context, state.widget.style);
    final disabled = state.widget.disabled;
    final radius = style?.borderRadius ?? BorderRadius.circular(theme.radiusMd);
    final hoverFill =
        style?.hoverBackground ?? theme.colors.accent.withValues(alpha: 0.5);

    return Opacity(
      opacity: disabled ? style?.disabledOpacity ?? theme.disabledOpacity : 1,
      child: Pressable(
        onPressed: disabled
            ? null
            : () {
                state.toggle();
                onTap?.call();
              },
        builder: (context, hovered, focused) => Semantics(
          expanded: state.isOpen,
          child: AnimatedContainer(
            duration: motionOf(context),
            curve: theme.motionCurve,
            decoration: BoxDecoration(
              color: hovered ? hoverFill : hoverFill.withValues(alpha: 0),
              borderRadius: radius,
            ),
            foregroundDecoration: focusRing(
              shown: focused,
              color: style?.focusRingColor ?? theme.colors.ring,
              width: theme.focusRingWidth,
              borderRadius: radius,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// The content that is revealed or hidden by the [RefractionCollapsible].
class RefractionCollapsibleContent extends StatelessWidget {
  /// The content widget.
  final Widget child;

  /// The curve used for the size animation.
  final Curve curve;

  /// Creates a [RefractionCollapsibleContent].
  const RefractionCollapsibleContent({
    super.key,
    required this.child,
    this.curve = Curves.easeInOut,
  });

  @override
  Widget build(BuildContext context) {
    final state = RefractionCollapsible.of(context);

    // What is closed has no height but is still there: neither the keyboard nor
    // a screen reader may find it.
    return ExcludeFocus(
      excluding: !state.isOpen,
      child: ExcludeSemantics(
        excluding: !state.isOpen,
        child: SizeTransition(
          sizeFactor: state.animationController.drive(CurveTween(curve: curve)),
          // The content stays where it is and is uncovered from the top.
          alignment: AlignmentDirectional.topStart,
          child: child,
        ),
      ),
    );
  }
}
