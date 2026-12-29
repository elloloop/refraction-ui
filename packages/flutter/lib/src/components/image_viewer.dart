import 'dart:ui' show SemanticsRole;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../internal/announce.dart';
import '../internal/focus_ring.dart';
import '../internal/image_view_math.dart';
import '../internal/overlay_surface.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'button.dart';
import 'icon_button.dart';
import 'image_viewer/toolbar_layout.dart';
import 'voice_note/three_quarter_ring.dart';
import '../internal/line_icons.dart';

/// The look of a [RefractionImageViewer].
///
/// What a field leaves out comes from the theme's tokens. The buttons are
/// [RefractionIconButton]s, so the theme's style for those holds here too.
class RefractionImageViewerStyle
    extends RefractionComponentStyle<RefractionImageViewerStyle> {
  /// Behind the image.
  final Color? background;

  /// The bar above the image, and the caption under it.
  final Color? barBackground;

  /// Around the buttons of the bar.
  final EdgeInsetsGeometry? barPadding;

  /// The icons of the bar.
  final Color? foreground;

  /// The lines under the bar and above the caption, and the edge around the
  /// viewer and around the previous and next buttons.
  final Color? borderColor;

  /// The width of the two lines.
  final double? borderWidth;

  /// The width of the edge around a viewer that is placed in a page. One that
  /// [RefractionImageViewer.show] opens has neither edge nor corners.
  final double? outlineWidth;

  /// The corners of a viewer that is placed in a page.
  final BorderRadius? borderRadius;

  /// Which image of how many, the zoom, and the words in place of an image that
  /// did not load. Merged over the default.
  final TextStyle? metaStyle;

  /// The caption's text. Merged over the default.
  final TextStyle? captionStyle;

  /// Around the caption.
  final EdgeInsetsGeometry? captionPadding;

  /// The previous and next buttons, which lie over the image.
  final RefractionIconButtonStyle? moveButton;

  /// Over the page while a viewer that [RefractionImageViewer.show] opens fades
  /// in.
  final Color? scrimColor;

  /// How long a zoom by a button, a key or a double tap takes.
  final Duration? duration;

  /// Creates a style. Everything is optional.
  const RefractionImageViewerStyle({
    this.background,
    this.barBackground,
    this.barPadding,
    this.foreground,
    this.borderColor,
    this.borderWidth,
    this.outlineWidth,
    this.borderRadius,
    this.metaStyle,
    this.captionStyle,
    this.captionPadding,
    this.moveButton,
    this.scrimColor,
    this.duration,
  });

  @override
  RefractionImageViewerStyle merge(RefractionImageViewerStyle? other) {
    if (other == null) return this;
    return RefractionImageViewerStyle(
      background: background ?? other.background,
      barBackground: barBackground ?? other.barBackground,
      barPadding: barPadding ?? other.barPadding,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      outlineWidth: outlineWidth ?? other.outlineWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      metaStyle: other.metaStyle?.merge(metaStyle) ?? metaStyle,
      captionStyle: other.captionStyle?.merge(captionStyle) ?? captionStyle,
      captionPadding: captionPadding ?? other.captionPadding,
      moveButton: moveButton?.merge(other.moveButton) ?? other.moveButton,
      scrimColor: scrimColor ?? other.scrimColor,
      duration: duration ?? other.duration,
    );
  }
}

/// One image of a [RefractionImageViewer].
class RefractionImageViewerImage {
  /// The image.
  final ImageProvider image;

  /// What it shows: its name for a screen reader.
  final String alt;

  /// Shown under it.
  final Widget? caption;

  /// Its own size, when that is known before it loads.
  final Size? size;

  /// Creates an image of the set.
  const RefractionImageViewerImage({
    required this.image,
    required this.alt,
    this.caption,
    this.size,
  });
}

/// The words that a [RefractionImageViewer] shows and says.
class RefractionImageViewerLabels {
  /// The viewer's name.
  final String dialog;

  /// The close button.
  final String close;

  /// The zoom in button.
  final String zoomIn;

  /// The zoom out button.
  final String zoomOut;

  /// The button that fits the image again.
  final String resetZoom;

  /// The button to the image before.
  final String previous;

  /// The button to the image after.
  final String next;

  /// Which image of how many, counted from 1.
  final String Function(int index, int count) position;

  /// What is said when the zoom changes.
  final String Function(int percent) zoom;

  /// Creates a set of words, English unless said otherwise.
  const RefractionImageViewerLabels({
    this.dialog = 'Image viewer',
    this.close = 'Close',
    this.zoomIn = 'Zoom in',
    this.zoomOut = 'Zoom out',
    this.resetZoom = 'Reset zoom',
    this.previous = 'Previous image',
    this.next = 'Next image',
    this.position = _position,
    this.zoom = _zoom,
  });

  static String _position(int index, int count) => 'Image $index of $count';

  static String _zoom(int percent) => 'Zoom $percent%';
}

/// The old name of [RefractionImageViewerLabels].
@Deprecated('Use RefractionImageViewerLabels')
typedef RefractionImageViewerMessages = RefractionImageViewerLabels;

/// Looks at images: zoom, pan and go through a set of them.
///
/// Zoom from 1 to 8 times with a pinch, the wheel, a double tap, the `+` and
/// `-` keys or the buttons; `0` fits the image again. A drag moves a zoomed
/// image. The arrow keys move it when zoomed and change image when not.
/// [show] opens it over the page.
///
/// ```dart
/// RefractionImageViewer.show(
///   context,
///   images: const [
///     RefractionImageViewerImage(
///       image: AssetImage('assets/engine.png'),
///       alt: 'The engine seen from above',
///     ),
///   ],
/// );
/// ```
class RefractionImageViewer extends StatefulWidget {
  /// The images, at least one.
  final List<RefractionImageViewerImage> images;

  /// The image shown, when the owner keeps it.
  final int? index;

  /// The first image shown, when it does not.
  final int initialIndex;

  /// Called with the image that was gone to.
  final ValueChanged<int>? onIndexChanged;

  /// Called by the close button and by Escape.
  final VoidCallback onClose;

  /// Whether the last image is followed by the first.
  final bool loop;

  /// More controls after the zoom buttons, for the image at an index.
  final List<Widget> Function(BuildContext context, int index)? actions;

  /// The words that it shows and says.
  final RefractionImageViewerLabels labels;

  /// The old name of [labels].
  @Deprecated('Use labels')
  RefractionImageViewerLabels get messages => labels;

  /// The look of this one viewer, before the theme's own image viewer style.
  final RefractionImageViewerStyle? style;

  /// Creates a viewer that fills the space it is given.
  const RefractionImageViewer({
    super.key,
    required this.images,
    required this.onClose,
    this.index,
    this.initialIndex = 0,
    this.onIndexChanged,
    this.loop = false,
    this.actions,
    RefractionImageViewerLabels? labels,
    @Deprecated('Use labels') RefractionImageViewerLabels? messages,
    this.style,
  }) : labels = labels ?? messages ?? const RefractionImageViewerLabels();

  /// Opens a viewer that fills the window. It closes on Escape and on the close
  /// button, and the focus goes back to what had it.
  static Future<void> show(
    BuildContext context, {
    required List<RefractionImageViewerImage> images,
    int initialIndex = 0,
    ValueChanged<int>? onIndexChanged,
    bool loop = false,
    List<Widget> Function(BuildContext context, int index)? actions,
    RefractionImageViewerLabels? labels,
    @Deprecated('Use labels') RefractionImageViewerLabels? messages,
    RefractionImageViewerStyle? style,
  }) {
    assert(images.isNotEmpty, 'there must be an image to show');
    final words = labels ?? messages ?? const RefractionImageViewerLabels();
    final theme = RefractionTheme.of(context).data;
    final look = RefractionComponentStyle.resolve<RefractionImageViewerStyle>(
      context,
      style,
    );
    return showGeneralDialog<void>(
      context: context,
      barrierColor: look?.scrimColor ?? overlayScrim(theme),
      barrierDismissible: true,
      barrierLabel: words.close,
      transitionDuration: motionOf(context),
      transitionBuilder: (context, animation, _, child) =>
          dialogTransition(theme, animation, child),
      pageBuilder: (context, _, _) => _Opened(
        child: RefractionTheme(
          data: theme,
          // It also lies behind the notch and the home bar.
          child: ColoredBox(
            color: look?.barBackground ?? theme.colors.background,
            child: SafeArea(
              child: Semantics(
                role: SemanticsRole.dialog,
                scopesRoute: true,
                namesRoute: true,
                explicitChildNodes: true,
                label: words.dialog,
                child: RefractionImageViewer(
                  images: images,
                  initialIndex: initialIndex,
                  onIndexChanged: onIndexChanged,
                  onClose: () => Navigator.of(context).pop(),
                  loop: loop,
                  actions: actions,
                  labels: words,
                  style: const RefractionImageViewerStyle(
                    outlineWidth: 0,
                    borderRadius: BorderRadius.zero,
                  ).merge(style),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  State<RefractionImageViewer> createState() => _RefractionImageViewerState();
}

/// Marks a viewer that [RefractionImageViewer.show] opened, which starts with
/// the focus on its close button, as a dialog does.
class _Opened extends InheritedWidget {
  const _Opened({required super.child});

  @override
  bool updateShouldNotify(_Opened old) => false;
}

class _RefractionImageViewerState extends State<RefractionImageViewer> {
  /// What a finger needs, around a button that is drawn smaller.
  static const double _tapTarget = 44;

  /// The room above and below the buttons of the bar.
  static const double _barRoom = 6;

  /// The width and height of the previous and next buttons.
  static const double _moveSize = 40;

  static const double _captionLineHeight = 1.5;

  final _focus = FocusNode(debugLabel: 'RefractionImageViewer');
  late int _ownIndex = widget.initialIndex;

  /// Holds the close button, to give it the first focus.
  final _close = FocusNode(canRequestFocus: false, skipTraversal: true);

  /// Whether the pointer that is down may drag the image.
  bool _primary = true;
  ImageView _view = fittedView;

  /// Whether the last change glides: a button or a key, not a finger.
  bool _glides = false;
  bool _dragging = false;
  Size _stage = Size.zero;
  Size? _loaded;
  bool _broken = false;

  /// What was said last, for a platform that cannot be told to say something.
  String _said = '';
  ImageStream? _stream;
  late final ImageStreamListener _listener = ImageStreamListener(
    (info, _) {
      final size =
          Size(info.image.width.toDouble(), info.image.height.toDouble()) /
          info.scale;
      info.dispose();
      setState(() {
        _loaded = size;
        _broken = false;
      });
    },
    // The image widget shows what stands in for it, and there is no zooming that.
    onError: (_, _) => setState(() {
      _view = fittedView;
      _broken = true;
    }),
  );

  /// The pinch so far, as of the last update.
  double _pinch = 1;

  int get _count => widget.images.length;
  int get _index => (widget.index ?? _ownIndex).clamp(0, _count - 1);
  RefractionImageViewerImage get _image => widget.images[_index];
  Size get _fitted => fitImage(_image.size ?? _loaded ?? Size.zero, _stage);
  ImageView get _shown => clampView(_view, image: _fitted, stage: _stage);
  int get _percent => (_shown.scale * 100).round();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _sayPosition();
      if (context.getInheritedWidgetOfExactType<_Opened>() != null) {
        _close.traversalDescendants.firstOrNull?.requestFocus();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.images.isNotEmpty) _listen();
  }

  @override
  void didUpdateWidget(RefractionImageViewer old) {
    super.didUpdateWidget(old);
    if (widget.images.isEmpty) return;
    if (old.images.isEmpty) {
      _fresh();
      _listen();
      return;
    }
    final before = (old.index ?? _ownIndex).clamp(0, old.images.length - 1);
    final changed =
        before != _index || old.images[before].image != _image.image;
    if (changed) _fresh();
    _listen();
    if (before != _index) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _sayPosition());
    }
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    _focus.dispose();
    _close.dispose();
    super.dispose();
  }

  /// Another image starts fitted.
  void _fresh() {
    _view = fittedView;
    _glides = false;
    _loaded = null;
    _broken = false;
    // Listened to afresh, or an image that was shown before, such as the same
    // one twice in the set, would not tell its size again.
    _stream?.removeListener(_listener);
    _stream = null;
  }

  void _listen() {
    final stream = _image.image.resolve(createLocalImageConfiguration(context));
    if (stream.key == _stream?.key) return;
    _stream?.removeListener(_listener);
    _stream = stream..addListener(_listener);
  }

  void _say(String message) {
    announce(context, message);
    if (needsLiveRegion(context)) setState(() => _said = message);
  }

  void _sayPosition() {
    if (!mounted || _count < 2) return;
    _say(widget.labels.position(_index + 1, _count));
  }

  /// A control that turns off drops the focus, and the keys must still work.
  void _keepFocus() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_focus.hasFocus) _focus.requestFocus();
    });
  }

  void _show(ImageView view, {required bool glides}) {
    final before = _percent;
    setState(() {
      _view = view;
      _glides = glides;
    });
    if (_percent != before) _say(widget.labels.zoom(_percent));
    _keepFocus();
  }

  void _zoomTo(double scale, {Offset focal = Offset.zero, bool glides = true}) {
    if (_broken) return;
    _show(
      zoomView(_shown, scale, image: _fitted, stage: _stage, focal: focal),
      glides: glides,
    );
  }

  void _pan(Offset by) {
    final shown = _shown;
    _show(
      clampView(
        (scale: shown.scale, offset: shown.offset + by),
        image: _fitted,
        stage: _stage,
      ),
      glides: true,
    );
  }

  bool _canGo(int by) =>
      stepIndex(_index, by, _count, loop: widget.loop) != _index;

  void _go(int by) {
    final next = stepIndex(_index, by, _count, loop: widget.loop);
    if (next == _index) return;
    if (widget.index == null) {
      setState(() {
        _ownIndex = next;
        _fresh();
      });
      _listen();
      _sayPosition();
    }
    widget.onIndexChanged?.call(next);
    _keepFocus();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final keys = HardwareKeyboard.instance;
    // A field among the actions keeps its keys, and a browser its zoom.
    final typing =
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorStateOfType<EditableTextState>() !=
        null;
    if (event is KeyUpEvent ||
        typing ||
        keys.isAltPressed ||
        keys.isControlPressed ||
        keys.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final character = event.character;
    final zoomed = isZoomed(_shown);
    // Previous sits at the start, so the arrows follow the reading direction.
    final forward = Directionality.of(context) == TextDirection.ltr ? 1 : -1;
    const step = imageViewerPanStep;

    if (key == LogicalKeyboardKey.escape) {
      widget.onClose();
    } else if (character == '+' ||
        key == LogicalKeyboardKey.equal ||
        key == LogicalKeyboardKey.add ||
        key == LogicalKeyboardKey.numpadAdd) {
      _zoomTo(_shown.scale * imageViewerZoomStep);
    } else if (key == LogicalKeyboardKey.minus ||
        key == LogicalKeyboardKey.underscore ||
        key == LogicalKeyboardKey.numpadSubtract) {
      _zoomTo(_shown.scale / imageViewerZoomStep);
    } else if (key == LogicalKeyboardKey.digit0 ||
        key == LogicalKeyboardKey.numpad0) {
      _show(fittedView, glides: true);
    } else if (key == LogicalKeyboardKey.arrowLeft) {
      // The view goes the arrow's way, so the image goes the other.
      zoomed ? _pan(const Offset(step, 0)) : _go(-forward);
    } else if (key == LogicalKeyboardKey.arrowRight) {
      zoomed ? _pan(const Offset(-step, 0)) : _go(forward);
    } else if (key == LogicalKeyboardKey.arrowUp && zoomed) {
      _pan(const Offset(0, step));
    } else if (key == LogicalKeyboardKey.arrowDown && zoomed) {
      _pan(const Offset(0, -step));
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  Offset _fromCentre(Offset local) => local - _stage.center(Offset.zero);

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent && event is! PointerScaleEvent) return;
    // Claimed, so that nothing around the viewer scrolls too.
    GestureBinding.instance.pointerSignalResolver.register(event, (_) {
      final scale = event is PointerScaleEvent
          ? _shown.scale * event.scale
          : wheelZoom(
              _shown.scale,
              (event as PointerScrollEvent).scrollDelta.dy,
              // A trackpad pinch comes as a wheel with Control held.
              pinch: HardwareKeyboard.instance.isControlPressed,
            );
      _zoomTo(scale, focal: _fromCentre(event.localPosition), glides: false);
    });
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    if (_broken || !_primary) return;
    final shown = _shown;
    final factor = details.scale / _pinch;
    _pinch = details.scale;
    final moved = (
      scale: shown.scale,
      offset: shown.offset + details.focalPointDelta,
    );
    _show(
      zoomView(
        moved,
        shown.scale * factor,
        image: _fitted,
        stage: _stage,
        focal: _fromCentre(details.localFocalPoint),
      ),
      glides: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.images.isEmpty) return const SizedBox.shrink();
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final look = RefractionComponentStyle.resolve<RefractionImageViewerStyle>(
      context,
      widget.style,
    );
    final caption = _image.caption;
    final outline = look?.outlineWidth ?? theme.lineWidth;
    final edge = look?.borderColor ?? colors.border;
    final line = SizedBox(
      height: look?.borderWidth ?? theme.lineWidth,
      child: ColoredBox(color: edge),
    );

    return Focus(
      focusNode: _focus,
      autofocus: true,
      skipTraversal: true,
      onKeyEvent: _onKey,
      child: Material(
        color: look?.barBackground ?? colors.background,
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius:
              look?.borderRadius ?? BorderRadius.circular(theme.radiusLg),
          side: outline == 0
              ? BorderSide.none
              : BorderSide(color: edge, width: outline),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final roomy = constraints.maxWidth >= _roomyWidth;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _toolbar(context, look, roomy: roomy),
                line,
                Expanded(child: _frame(context, look, roomy: roomy)),
                if (caption != null) ...[
                  line,
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: constraints.maxHeight / 4,
                    ),
                    child: SingleChildScrollView(
                      primary: false,
                      padding:
                          look?.captionPadding ??
                          EdgeInsets.symmetric(
                            horizontal: theme.spacingXl,
                            vertical: theme.spacingMd,
                          ),
                      child: DefaultTextStyle.merge(
                        style: theme.textStyle
                            .copyWith(
                              color: colors.foreground,
                              height: _captionLineHeight,
                              letterSpacing: 0,
                            )
                            .merge(look?.captionStyle),
                        textAlign: TextAlign.center,
                        child: Center(heightFactor: 1, child: caption),
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  TextStyle _metaStyle(BuildContext context, RefractionImageViewerStyle? look) {
    final theme = context.refractionTheme;
    return theme.textStyle
        .copyWith(
          color: theme.colors.mutedForeground,
          letterSpacing: 0,
          fontFeatures: const [FontFeature.tabularFigures()],
        )
        .merge(look?.metaStyle);
  }

  Widget _toolbar(
    BuildContext context,
    RefractionImageViewerStyle? look, {
    required bool roomy,
  }) {
    final theme = context.refractionTheme;
    final labels = widget.labels;
    final meta = _metaStyle(context, look);
    final scale = _shown.scale;
    final zoomed = isZoomed(_shown);

    Widget button(
      RefractionIconShape icon,
      String label,
      VoidCallback? onPressed,
    ) => RefractionIconButton(
      icon: RefractionIcon(icon),
      label: label,
      onPressed: onPressed,
      // A step or a zoom that reaches its end must not lose the focus.
      focusableWhenDisabled: true,
      style: look?.foreground == null
          ? null
          : RefractionIconButtonStyle(
              button: RefractionButtonStyle(
                foreground: look!.foreground,
                hoverForeground: look.foreground,
              ),
            ),
    );

    return Padding(
      padding:
          look?.barPadding ??
          EdgeInsets.symmetric(horizontal: theme.spacingSm, vertical: _barRoom),
      child: ToolbarLayout(
        gap: theme.spacingSm,
        lineGap: theme.spacingXs,
        start: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: theme.spacingSm,
          children: [
            Focus(
              focusNode: _close,
              child: button(
                RefractionIcons.close,
                labels.close,
                widget.onClose,
              ),
            ),
            if (_count > 1)
              Flexible(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: theme.spacingXs),
                  child: Text(labels.position(_index + 1, _count), style: meta),
                ),
              ),
          ],
        ),
        end: Wrap(
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: theme.spacingSm,
          runSpacing: theme.spacingSm,
          children: [
            button(
              RefractionIcons.zoomOut,
              labels.zoomOut,
              zoomed ? () => _zoomTo(scale / imageViewerZoomStep) : null,
            ),
            // Said when it changes, so not read a second time. Its room holds
            // three figures, so that the buttons beside it stay in place. It
            // gives way on a narrow screen.
            if (roomy)
              ExcludeSemantics(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 44),
                  child: Text(
                    '$_percent%',
                    textAlign: TextAlign.center,
                    style: meta,
                  ),
                ),
              ),
            button(
              RefractionIcons.zoomIn,
              labels.zoomIn,
              scale < imageViewerMaxZoom && !_broken
                  ? () => _zoomTo(scale * imageViewerZoomStep)
                  : null,
            ),
            button(
              RefractionIcons.resetZoom,
              labels.resetZoom,
              zoomed ? () => _show(fittedView, glides: true) : null,
            ),
            ...?widget.actions?.call(context, _index),
          ],
        ),
      ),
    );
  }

  Widget _frame(
    BuildContext context,
    RefractionImageViewerStyle? look, {
    required bool roomy,
  }) {
    final theme = context.refractionTheme;
    final labels = widget.labels;
    final usual = RefractionIconButtonStyle(
      button: RefractionButtonStyle(
        background: theme.colors.background.withValues(alpha: 0.9),
        borderColor: look?.borderColor ?? theme.colors.border,
        shadow: theme.elevationSm,
      ),
      dimension: _moveSize,
    );
    final style = look?.moveButton?.merge(usual) ?? usual;

    final edge = roomy ? theme.spacingLg : theme.spacingSm;
    Widget move(RefractionIconShape icon, String label, int by) => Padding(
      padding: EdgeInsets.all(edge),
      child: RefractionIconButton(
        icon: RefractionIcon(icon, mirrorsInRtl: true),
        label: label,
        variant: RefractionButtonVariant.outline,
        minTapTarget: _tapTarget,
        style: style,
        focusableWhenDisabled: true,
        onPressed: _canGo(by) ? () => _go(by) : null,
      ),
    );

    return ColoredBox(
      color: look?.background ?? theme.colors.muted,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _stageArea(context, look),
          if (_count > 1) ...[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: move(RefractionIcons.chevronLeft, labels.previous, -1),
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: move(RefractionIcons.chevronRight, labels.next, 1),
            ),
          ],
          if (needsLiveRegion(context))
            Align(
              alignment: AlignmentDirectional.topStart,
              child: Semantics(
                container: true,
                liveRegion: true,
                label: _said,
                child: const SizedBox.square(dimension: 1),
              ),
            ),
        ],
      ),
    );
  }

  Widget _stageArea(BuildContext context, RefractionImageViewerStyle? look) {
    final theme = context.refractionTheme;
    final still = MediaQuery.disableAnimationsOf(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        _stage = constraints.biggest;
        final view = _shown;
        // Until its size is known an image is fitted by the image itself.
        final box = _fitted.isEmpty || _broken ? _stage : _fitted;
        final zoomed = isZoomed(view);
        var at = Offset.zero;

        return Listener(
          // The right and the middle button do not drag.
          onPointerDown: (event) => _primary = event.buttons == kPrimaryButton,
          onPointerSignal: _onPointerSignal,
          child: MouseRegion(
            cursor: switch ((zoomed, _dragging)) {
              _ when _broken => MouseCursor.defer,
              (false, _) => SystemMouseCursors.zoomIn,
              (true, true) => SystemMouseCursors.grabbing,
              (true, false) => SystemMouseCursors.grab,
            },
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (_) => _focus.requestFocus(),
              onDoubleTapDown: (details) =>
                  at = _fromCentre(details.localPosition),
              onDoubleTap: () => zoomed
                  ? _show(fittedView, glides: true)
                  : _zoomTo(imageViewerDoubleTapZoom, focal: at),
              onScaleStart: (_) => setState(() {
                _pinch = 1;
                _dragging = true;
              }),
              onScaleUpdate: _onScaleUpdate,
              onScaleEnd: (_) => setState(() => _dragging = false),
              child: ClipRect(
                child: OverflowBox(
                  minWidth: 0,
                  minHeight: 0,
                  child: AnimatedContainer(
                    key: ValueKey(_index),
                    duration: _glides && !still
                        ? look?.duration ?? theme.motionDuration
                        : Duration.zero,
                    curve: theme.motionCurve,
                    width: box.width,
                    height: box.height,
                    transformAlignment: Alignment.center,
                    transform: Matrix4.diagonal3Values(
                      view.scale,
                      view.scale,
                      1,
                    )..setTranslationRaw(view.offset.dx, view.offset.dy, 0),
                    child: Image(
                      image: _image.image,
                      semanticLabel: _image.alt,
                      fit: BoxFit.contain,
                      frameBuilder: (context, child, frame, atOnce) =>
                          atOnce || frame != null
                          ? child
                          : Stack(
                              fit: StackFit.expand,
                              children: [
                                child,
                                _Loading(
                                  color:
                                      _metaStyle(context, look).color ??
                                      theme.colors.mutedForeground,
                                ),
                              ],
                            ),
                      errorBuilder: (context, _, _) =>
                          _Broken(_image.alt, style: _metaStyle(context, look)),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// From this width on the zoom is written out, and the previous and next
/// buttons keep farther from the sides.
const double _roomyWidth = 640;

/// A ring that turns while an image loads. It waits a little, so that an image
/// that is there almost at once does not flash it.
class _Loading extends StatelessWidget {
  const _Loading({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: const Duration(milliseconds: 450),
    curve: const Interval(2 / 3, 1),
    builder: (context, opacity, child) =>
        Opacity(opacity: opacity, child: child),
    child: Center(
      child: ThreeQuarterRing(size: 24, strokeWidth: 2, color: color),
    ),
  );
}

/// In place of an image that did not load: a sign, and what it would have shown.
class _Broken extends StatelessWidget {
  const _Broken(this.alt, {required this.style});

  final String alt;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      primary: false,
      // Clear of the previous and next buttons.
      padding: const EdgeInsets.symmetric(horizontal: 64),
      child: Semantics(
        image: true,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 256),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: context.refractionTheme.spacingMd,
            children: [
              ExcludeSemantics(
                child: RefractionIcon(
                  RefractionIcons.brokenPicture,
                  size: 32,
                  color: style.color,
                ),
              ),
              Text(alt, textAlign: TextAlign.center, style: style),
            ],
          ),
        ),
      ),
    ),
  );
}
