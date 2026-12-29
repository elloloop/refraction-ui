import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../components/dialog.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';

/// The layer that dims what lies under a dialog or a sheet: the darker of the
/// theme's ink and page, so that it dims in a dark theme as well.
Color overlayScrim(RefractionThemeData data) {
  return data.colors.overlay.withValues(alpha: data.overlayOpacity);
}

/// The curve a browser calls ease-out.
const overlayEaseOut = Cubic(0, 0, 0.2, 1);

/// Pushes a surface over the current route, in the theme of [context].
///
/// Escape closes it, unless [closeOnEscape] is false, and so does a press
/// beside it when [barrierDismissible]. A screen reader hears a dialog, named
/// by the title of its [SurfaceHeading] where that is a [Text]. The focus
/// stays inside it and goes back where it was when it closes.
///
/// Without [shade] nothing is drawn beside it and presses there reach the page,
/// which a screen reader still does not: the surface stays a dialog.
///
/// It takes [duration] to appear, or the theme's time by [motionScale], and is
/// there at once when the system asks for less motion. It goes at once.
Future<T?> showOverlaySurface<T>({
  required BuildContext context,
  required Color? scrimColor,
  required bool barrierDismissible,
  required WidgetBuilder builder,
  required Widget Function(Animation<double> animation, Widget child)
  transition,
  bool? closeOnEscape,
  Duration? duration,
  double motionScale = 1,
  bool shade = true,
}) {
  final data = RefractionTheme.of(context).data;
  return Navigator.of(context, rootNavigator: true).push<T>(
    _SurfaceRoute<T>(
      barrierColor: scrimColor ?? overlayScrim(data),
      closeOnPressOutside: barrierDismissible,
      closeOnEscape: closeOnEscape ?? true,
      shade: shade,
      barrierLabel:
          Localizations.of<MaterialLocalizations>(
            context,
            MaterialLocalizations,
          )?.modalBarrierDismissLabel ??
          'Dismiss',
      transitionDuration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : duration ?? data.motionDuration * motionScale,
      pageBuilder: (context, _, _) => RefractionTheme(
        data: data,
        child: _Surface(child: Builder(builder: builder)),
      ),
      transitionBuilder: (context, animation, _, child) =>
          transition(animation, child),
    ),
  );
}

/// A route that Flutter lets Escape close wherever a press on its barrier
/// does: here each is a choice of its own.
class _SurfaceRoute<T> extends RawDialogRoute<T> {
  _SurfaceRoute({
    required super.pageBuilder,
    required super.transitionBuilder,
    required super.transitionDuration,
    required super.barrierColor,
    required super.barrierLabel,
    required this.closeOnPressOutside,
    required bool closeOnEscape,
    required this.shade,
  }) : super(
         barrierDismissible: closeOnEscape,
         traversalEdgeBehavior: TraversalEdgeBehavior.closedLoop,
       );

  final bool closeOnPressOutside;
  final bool shade;

  @override
  Duration get reverseTransitionDuration => Duration.zero;

  @override
  Curve get barrierCurve => overlayEaseOut;

  @override
  Widget buildModalBarrier() => !shade
      // Takes no press, and keeps a screen reader off the page behind.
      ? const BlockSemantics(child: SizedBox.expand())
      : AnimatedModalBarrier(
          color: animation!.drive(
            ColorTween(
              begin: barrierColor!.withValues(alpha: 0),
              end: barrierColor,
            ).chain(CurveTween(curve: barrierCurve)),
          ),
          dismissible: closeOnPressOutside,
          semanticsLabel: barrierLabel,
          barrierSemanticsDismissible: semanticsDismissible,
        );
}

/// The dialog that a screen reader is told of, around what a surface shows.
class _Surface extends StatefulWidget {
  const _Surface({required this.child});

  final Widget child;

  @override
  State<_Surface> createState() => _SurfaceState();
}

class _SurfaceState extends State<_Surface> {
  String? _name;

  /// Takes the name from the heading, which is built inside this widget and so
  /// can only say it once the frame is done.
  void rename(String? name) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && name != _name) setState(() => _name = name);
    });
  }

  @override
  Widget build(BuildContext context) {
    // VoiceOver on iOS lands on the title by itself, and would say it twice if
    // it named the dialog too.
    final name = defaultTargetPlatform == TargetPlatform.iOS ? null : _name;
    return Semantics(
      role: SemanticsRole.dialog,
      scopesRoute: true,
      explicitChildNodes: true,
      namesRoute: name != null,
      label: name,
      child: widget.child,
    );
  }
}

/// How a dialog comes in: it fades, and grows by a hair.
Widget dialogTransition(
  RefractionThemeData data,
  Animation<double> animation,
  Widget child,
) {
  final eased = animation.drive(CurveTween(curve: overlayEaseOut));
  return FadeTransition(
    opacity: eased,
    child: ScaleTransition(
      scale: eased.drive(Tween(begin: 0.98, end: 1)),
      child: child,
    ),
  );
}

/// The box of a dialog, in the middle of the room that it is given and clear
/// of the on-screen keyboard and of what the device covers. The first thing in
/// it that can take the focus gets it, unless something asks for it. [style]
/// is a resolved one.
class DialogPanel extends StatelessWidget {
  /// Creates the box around [child].
  const DialogPanel({
    super.key,
    required this.style,
    required this.child,
    this.maxWidth = 512,
  });

  final RefractionDialogStyle? style;

  /// How wide it is where there is room, unless [style] says otherwise.
  final double maxWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final radius = style?.borderRadius ?? BorderRadius.circular(theme.radiusLg);
    final shadow = style?.shadow ?? theme.dialogShadow;
    final outline = style?.borderWidth ?? theme.borderWidth;
    final dialog = Dialog(
      // The surface around it is the dialog a screen reader hears of.
      semanticsRole: SemanticsRole.none,
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: style?.margin ?? EdgeInsets.all(theme.spacingLg),
      insetAnimationDuration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : theme.motionDuration,
      constraints: BoxConstraints.tightFor(width: style?.maxWidth ?? maxWidth),
      child: DecoratedBox(
        decoration: BoxDecoration(borderRadius: radius, boxShadow: shadow),
        child: Material(
          color: style?.background ?? colors.popover,
          surfaceTintColor: Colors.transparent,
          // A theme without shadows of its own still lifts a dialog.
          elevation: shadow == null ? 24 : 0,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: outline == 0
                ? BorderSide.none
                : BorderSide(
                    color: style?.borderColor ?? colors.border,
                    width: outline,
                  ),
          ),
          child: Padding(
            // The edge is part of the box, as a border is on a page.
            padding: (style?.padding ?? EdgeInsets.all(theme.cardPadding)).add(
              EdgeInsets.all(outline),
            ),
            child: child,
          ),
        ),
      ),
    );
    return _FirstFocus(child: SafeArea(child: dialog));
  }
}

/// Gives the focus to the first thing in [child] that can take it.
class _FirstFocus extends StatefulWidget {
  const _FirstFocus({required this.child});

  final Widget child;

  @override
  State<_FirstFocus> createState() => _FirstFocusState();
}

class _FirstFocusState extends State<_FirstFocus> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // After the frame's own focus changes, so that an autofocus wins.
      scheduleMicrotask(() {
        if (!mounted) return;
        final scope = FocusScope.of(context);
        if (scope.focusedChild == null) scope.nextFocus();
      });
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The box of a dialog with a search field. Its top stays put: from the middle
/// the field would move with every row that comes or goes. [child] reaches the
/// edges of the box, and its corners are cut to it.
class TopDialogPanel extends StatelessWidget {
  /// Creates the box around [child].
  const TopDialogPanel({
    super.key,
    required this.style,
    required this.maxWidth,
    required this.share,
    required this.child,
    this.top,
    this.sameBelow = false,
  });

  /// A resolved one.
  final RefractionDialogStyle? style;

  /// How wide it is where there is room, whatever [style] says.
  final double maxWidth;

  /// The room above it, in place of [share].
  final double? top;

  /// The part of the window that is left free above it, of what the on-screen
  /// keyboard leaves.
  final double share;

  /// Whether as much is left free below it.
  final bool sameBelow;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final side = theme.spacingLg;
    final height =
        MediaQuery.sizeOf(context).height -
        MediaQuery.viewInsetsOf(context).bottom;
    final above = top ?? math.max(side, height * share);
    final corners =
        style?.borderRadius ?? BorderRadius.circular(theme.radiusLg);
    final edge = style?.borderWidth ?? theme.borderWidth;
    return SafeArea(
      child: DialogTheme(
        data: DialogTheme.of(context).copyWith(alignment: Alignment.topCenter),
        child: DialogPanel(
          style: RefractionDialogStyle(
            padding: EdgeInsets.zero,
            maxWidth: maxWidth,
            margin: EdgeInsets.fromLTRB(
              side,
              above,
              side,
              sameBelow ? above : side,
            ),
          ).merge(style),
          child: ClipRRect(
            borderRadius: corners - BorderRadius.circular(edge),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Whether the window has room for the buttons of a surface side by side.
bool _isWide(BuildContext context) => MediaQuery.sizeOf(context).width >= 640;

/// What a dialog or a sheet is about: a title, which also names it for a
/// screen reader, and a line that says more. In a narrow window they stand in
/// the middle when [centered].
class SurfaceHeading extends StatelessWidget {
  /// Creates the heading.
  const SurfaceHeading({
    super.key,
    this.title,
    this.description,
    this.foreground,
    this.titleStyle,
    this.descriptionStyle,
    this.gap,
    this.centered = true,
    this.balanced = false,
  });

  final Widget? title;
  final Widget? description;
  final Color? foreground;
  final TextStyle? titleStyle;
  final TextStyle? descriptionStyle;
  final double? gap;
  final bool centered;

  /// Whether the lines of the title are made about as long as each other.
  final bool balanced;

  @override
  Widget build(BuildContext context) {
    final RefractionThemeData(:colors, resolvedTypography: type) =
        context.refractionTheme;
    final middle = centered && !_isWide(context);
    final align = middle ? TextAlign.center : TextAlign.start;
    context.findAncestorStateOfType<_SurfaceState>()?.rename(switch (title) {
      Text(:final data) => data,
      _ => null,
    });
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: middle
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      spacing: gap ?? 6,
      children: [
        if (title case final title?)
          _balancedIf(
            balanced,
            Semantics(
              header: true,
              // VoiceOver on iOS lands on the title by itself, and would say it
              // twice if it named the route too.
              namesRoute: defaultTargetPlatform != TargetPlatform.iOS,
              container: true,
              child: DefaultTextStyle(
                textAlign: align,
                style: type.title
                    .apply(fontSizeFactor: 0.9)
                    .copyWith(
                      color: foreground ?? colors.popoverForeground,
                      height: 1.25,
                    )
                    .merge(titleStyle),
                child: title,
              ),
            ),
          ),
        if (description case final description?)
          DefaultTextStyle(
            textAlign: align,
            style: type.body
                .copyWith(color: colors.mutedForeground)
                .merge(descriptionStyle),
            child: description,
          ),
      ],
    );
  }
}

Widget _balancedIf(bool balanced, Widget child) =>
    balanced ? BalancedLines(child: child) : child;

/// Makes the lines of the text in [child] about as long as each other, as a
/// browser balances a heading: it is laid out as narrow as it can be without
/// becoming higher.
class BalancedLines extends SingleChildRenderObjectWidget {
  /// Balances [child].
  const BalancedLines({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderBalanced();

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    // The words may be aligned another way now, which moves them.
    renderObject.markNeedsLayout();
  }
}

class _RenderBalanced extends RenderShiftedBox {
  _RenderBalanced() : super(null);

  /// What the child is laid out in: [constraints], no wider than it has to be.
  BoxConstraints _balanced(BoxConstraints constraints) {
    final child = this.child!;
    var width = constraints.maxWidth;
    if (width.isFinite) {
      final height = child.getDryLayout(BoxConstraints(maxWidth: width)).height;
      var narrow = 0.0;
      // Down to half a pixel.
      while (width - narrow > 0.5) {
        final middle = (narrow + width) / 2;
        if (child.getDryLayout(BoxConstraints(maxWidth: middle)).height >
            height) {
          narrow = middle;
        } else {
          width = middle;
        }
      }
    }
    return constraints.copyWith(
      minWidth: math.min(constraints.minWidth, width),
      maxWidth: width,
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(child!.getDryLayout(_balanced(constraints)));

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => child!.getDryBaseline(_balanced(constraints), baseline);

  @override
  void performLayout() {
    final child = this.child!;
    child.layout(_balanced(constraints), parentUsesSize: true);
    size = constraints.constrain(child.size);
    // A parent that stretches leaves room beside the narrowed lines. They
    // stand in it where their words are aligned.
    (child.parentData! as BoxParentData).offset = Offset(
      (size.width - child.size.width) * _share(_paragraphIn(child)),
      0,
    );
  }

  static RenderParagraph? _paragraphIn(RenderObject node) {
    if (node is RenderParagraph) return node;
    RenderParagraph? found;
    node.visitChildren((child) => found ??= _paragraphIn(child));
    return found;
  }

  /// How much of the free room is to the left of the lines.
  static double _share(RenderParagraph? words) {
    if (words == null) return 0;
    final rtl = words.textDirection == TextDirection.rtl;
    return switch (words.textAlign) {
      TextAlign.center => 0.5,
      TextAlign.left => 0,
      TextAlign.right => 1,
      TextAlign.start || TextAlign.justify => rtl ? 1 : 0,
      TextAlign.end => rtl ? 0 : 1,
    };
  }
}

/// What scrolls inside a dialog. It is cut off a little outside its own box,
/// so that the focus ring of a field at its edge stays whole.
class SurfaceScroll extends StatelessWidget {
  /// Lets [child] scroll.
  const SurfaceScroll({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRect(
    clipper: const _RoomForRing(),
    child: SingleChildScrollView(clipBehavior: Clip.none, child: child),
  );
}

class _RoomForRing extends CustomClipper<Rect> {
  const _RoomForRing();

  @override
  Rect getClip(Size size) => (Offset.zero & size).inflate(4);

  @override
  bool shouldReclip(_RoomForRing oldClipper) => false;
}

/// The buttons at the end of a dialog or a sheet: side by side, or one above
/// the other with the last one, which is the main one, on top. In a narrow
/// window they are as wide as the surface. Tab goes through them in the order
/// that they are given, as in the web's column, which is reversed only to the
/// eye.
class SurfaceActions extends StatelessWidget {
  /// Creates the row of [children].
  const SurfaceActions({super.key, required this.children, this.gap});

  final List<Widget> children;

  /// The room between the buttons.
  final double? gap;

  @override
  Widget build(BuildContext context) {
    final gap = this.gap ?? context.refractionTheme.spacingSm;
    if (!_isWide(context)) {
      // Drawn from the bottom up, and still tabbed and read in the order they
      // are given, as a web page's are.
      return FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            verticalDirection: VerticalDirection.up,
            spacing: gap,
            children: [
              for (final (index, child) in children.indexed)
                Semantics(
                  container: true,
                  sortKey: OrdinalSortKey(index.toDouble()),
                  child: FocusTraversalOrder(
                    order: NumericFocusOrder(index.toDouble()),
                    child: child,
                  ),
                ),
            ],
          ),
        ),
      );
    }
    return OverflowBar(
      alignment: MainAxisAlignment.end,
      overflowAlignment: OverflowBarAlignment.end,
      overflowDirection: VerticalDirection.up,
      spacing: gap,
      overflowSpacing: gap,
      // A button fills the width it is offered; here it is as wide as its text.
      children: [for (final child in children) IntrinsicWidth(child: child)],
    );
  }
}

/// Puts [child], which floats in an overlay over a page, into the focus of the
/// page that a person is on: Tab comes to it, as to the end of a web page. When
/// it starts [leaving] while it has the focus, the focus goes back to where it
/// came from.
class FloatingFocus extends StatefulWidget {
  /// Creates the focus of [child], shown from a page whose focus is at [from].
  const FloatingFocus({
    super.key,
    required this.from,
    this.leaving = false,
    this.onFocusChange,
    this.onKeyEvent,
    required this.child,
  });

  /// What had the focus when it was shown.
  final FocusNode? from;

  /// Whether it is about to be taken away.
  final bool leaving;

  /// Called as the focus comes into it and goes.
  final ValueChanged<bool>? onFocusChange;

  /// Hears the keys pressed inside it.
  final KeyEventResult Function(FocusNode node, KeyEvent event)? onKeyEvent;

  final Widget child;

  @override
  State<FloatingFocus> createState() => _FloatingFocusState();
}

/// Told apart from the page's own, so that the focus of one floating part is
/// not taken for the page that another goes back to.
class _FloatingNode extends FocusNode {
  _FloatingNode() : super(canRequestFocus: false, skipTraversal: true);
}

class _FloatingFocusState extends State<FloatingFocus> {
  final _node = _FloatingNode();

  /// Where on the page the focus is, or was last.
  late FocusNode? _page = widget.from;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_follow);
  }

  @override
  void didUpdateWidget(FloatingFocus oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.leaving && !oldWidget.leaving && _node.hasFocus) {
      if (_alive(_page)) _page!.requestFocus();
    }
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_follow);
    _node.dispose();
    super.dispose();
  }

  static bool _alive(FocusNode? node) => node?.context?.mounted ?? false;

  void _follow() {
    final at = FocusManager.instance.primaryFocus;
    if (at == null ||
        at == _page ||
        at == FocusManager.instance.rootScope ||
        at is _FloatingNode ||
        at.ancestors.any((above) => above is _FloatingNode)) {
      return;
    }
    // Another page may be in front now.
    setState(() => _page = at);
  }

  /// The scope of the page, whose Tab order this joins.
  FocusScopeNode? get _scope {
    final page = _page;
    if (!_alive(page)) return null;
    return page is FocusScopeNode ? page : page!.enclosingScope;
  }

  @override
  Widget build(BuildContext context) => Focus.withExternalFocusNode(
    // The node's own: the widget's would be ignored.
    focusNode: _node..onKeyEvent = widget.onKeyEvent,
    parentNode: _scope,
    onFocusChange: widget.onFocusChange,
    child: widget.child,
  );
}
