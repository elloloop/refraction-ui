import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../internal/image_view_math.dart';
import '../theme/refraction_theme.dart';
import 'icon_button.dart';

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
class RefractionImageViewerMessages {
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
  const RefractionImageViewerMessages({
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

  /// The words that it shows.
  final RefractionImageViewerMessages messages;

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
    this.messages = const RefractionImageViewerMessages(),
  });

  /// Opens a viewer over the page. It closes on Escape, on the close button
  /// and, where the window has room around it, on a press outside; the focus
  /// goes back to what had it.
  static Future<void> show(
    BuildContext context, {
    required List<RefractionImageViewerImage> images,
    int initialIndex = 0,
    ValueChanged<int>? onIndexChanged,
    bool loop = false,
    List<Widget> Function(BuildContext context, int index)? actions,
    RefractionImageViewerMessages messages =
        const RefractionImageViewerMessages(),
  }) {
    assert(images.isNotEmpty, 'there must be an image to show');
    final theme = RefractionTheme.of(context).data;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return showGeneralDialog<void>(
      context: context,
      barrierColor: Colors.black54,
      barrierDismissible: true,
      barrierLabel: messages.close,
      transitionDuration: still
          ? Duration.zero
          : const Duration(milliseconds: 150),
      transitionBuilder: (context, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
      pageBuilder: (context, _, _) {
        final roomy = MediaQuery.sizeOf(context).shortestSide >= 600;
        return RefractionTheme(
          data: theme,
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(roomy ? 32 : 0),
              child: Semantics(
                scopesRoute: true,
                namesRoute: true,
                explicitChildNodes: true,
                label: messages.dialog,
                child: RefractionImageViewer(
                  images: images,
                  initialIndex: initialIndex,
                  onIndexChanged: onIndexChanged,
                  onClose: () => Navigator.of(context).pop(),
                  loop: loop,
                  actions: actions,
                  messages: messages,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  State<RefractionImageViewer> createState() => _RefractionImageViewerState();
}

class _RefractionImageViewerState extends State<RefractionImageViewer> {
  final _focus = FocusNode(debugLabel: 'RefractionImageViewer');
  late int _ownIndex = widget.initialIndex;
  ImageView _view = fittedView;

  /// Whether the last change glides: a button or a key, not a finger.
  bool _glides = false;
  bool _dragging = false;
  Size _stage = Size.zero;
  Size? _loaded;
  ImageStream? _stream;
  late final ImageStreamListener _listener = ImageStreamListener(
    (info, _) {
      final size =
          Size(info.image.width.toDouble(), info.image.height.toDouble()) /
          info.scale;
      info.dispose();
      setState(() => _loaded = size);
    },
    // The image widget shows what stands in for it.
    onError: (_, _) {},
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
    WidgetsBinding.instance.addPostFrameCallback((_) => _sayPosition());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _listen();
  }

  @override
  void didUpdateWidget(RefractionImageViewer old) {
    super.didUpdateWidget(old);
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
    super.dispose();
  }

  /// Another image starts fitted.
  void _fresh() {
    _view = fittedView;
    _glides = false;
    _loaded = null;
  }

  void _listen() {
    final stream = _image.image.resolve(createLocalImageConfiguration(context));
    if (stream.key == _stream?.key) return;
    _stream?.removeListener(_listener);
    _stream = stream..addListener(_listener);
  }

  void _say(String message) => SemanticsService.sendAnnouncement(
    View.of(context),
    message,
    Directionality.of(context),
  );

  void _sayPosition() {
    if (!mounted || _count < 2) return;
    _say(widget.messages.position(_index + 1, _count));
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
    if (_percent != before) _say(widget.messages.zoom(_percent));
    _keepFocus();
  }

  void _zoomTo(double scale, {Offset focal = Offset.zero, bool glides = true}) {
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
            );
      _zoomTo(scale, focal: _fromCentre(event.localPosition), glides: false);
    });
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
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
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final caption = _image.caption;

    return Focus(
      focusNode: _focus,
      autofocus: true,
      skipTraversal: true,
      onKeyEvent: _onKey,
      child: Material(
        color: colors.background,
        clipBehavior: Clip.antiAlias,
        borderRadius: BorderRadius.circular(theme.radiusMd),
        child: LayoutBuilder(
          builder: (context, constraints) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _toolbar(context),
              Divider(height: 1, color: colors.border),
              Expanded(child: _frame(context)),
              if (caption != null) ...[
                Divider(height: 1, color: colors.border),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: constraints.maxHeight / 4,
                  ),
                  child: SingleChildScrollView(
                    primary: false,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: DefaultTextStyle.merge(
                      style: theme.textStyle.copyWith(color: colors.foreground),
                      child: caption,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _toolbar(BuildContext context) {
    final theme = context.refractionTheme;
    final messages = widget.messages;
    final muted = theme.textStyle.copyWith(
      color: theme.colors.mutedForeground,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final scale = _shown.scale;
    final zoomed = isZoomed(_shown);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              RefractionIconButton(
                icon: const Icon(Icons.close),
                label: messages.close,
                onPressed: widget.onClose,
              ),
              if (_count > 1)
                Flexible(
                  child: Text(
                    messages.position(_index + 1, _count),
                    style: muted,
                  ),
                ),
            ],
          ),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              RefractionIconButton(
                icon: const Icon(Icons.zoom_out),
                label: messages.zoomOut,
                onPressed: zoomed
                    ? () => _zoomTo(scale / imageViewerZoomStep)
                    : null,
              ),
              // Said when it changes, so not read a second time.
              ExcludeSemantics(child: Text('$_percent%', style: muted)),
              RefractionIconButton(
                icon: const Icon(Icons.zoom_in),
                label: messages.zoomIn,
                onPressed: scale < imageViewerMaxZoom
                    ? () => _zoomTo(scale * imageViewerZoomStep)
                    : null,
              ),
              RefractionIconButton(
                icon: const Icon(Icons.restart_alt),
                label: messages.resetZoom,
                onPressed: zoomed
                    ? () => _show(fittedView, glides: true)
                    : null,
              ),
              ...?widget.actions?.call(context, _index),
            ],
          ),
        ],
      ),
    );
  }

  Widget _frame(BuildContext context) {
    final colors = context.refractionColors;
    final messages = widget.messages;

    Widget move(IconData icon, String label, int by) => Padding(
      padding: const EdgeInsets.all(8),
      child: Material(
        color: colors.background.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(context.refractionTheme.radiusMd),
        child: RefractionIconButton(
          icon: Icon(icon),
          label: label,
          onPressed: _canGo(by) ? () => _go(by) : null,
        ),
      ),
    );

    return ColoredBox(
      color: colors.muted,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _stageArea(context),
          if (_count > 1) ...[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: move(Icons.chevron_left, messages.previous, -1),
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: move(Icons.chevron_right, messages.next, 1),
            ),
          ],
        ],
      ),
    );
  }

  Widget _stageArea(BuildContext context) {
    final colors = context.refractionColors;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    return LayoutBuilder(
      builder: (context, constraints) {
        _stage = constraints.biggest;
        final view = _shown;
        final fitted = _fitted;
        final zoomed = isZoomed(view);
        var at = Offset.zero;

        return Listener(
          onPointerSignal: _onPointerSignal,
          child: MouseRegion(
            cursor: switch ((zoomed, _dragging)) {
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
                        ? const Duration(milliseconds: 200)
                        : Duration.zero,
                    curve: Curves.easeOut,
                    // Until its size is known it is fitted by the image itself.
                    width: fitted.isEmpty ? _stage.width : fitted.width,
                    height: fitted.isEmpty ? _stage.height : fitted.height,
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
                      errorBuilder: (context, _, _) => Center(
                        child: Semantics(
                          image: true,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ExcludeSemantics(
                                child: Icon(
                                  Icons.broken_image_outlined,
                                  color: colors.mutedForeground,
                                ),
                              ),
                              Text(
                                _image.alt,
                                textAlign: TextAlign.center,
                                style: context.refractionTheme.textStyle
                                    .copyWith(color: colors.mutedForeground),
                              ),
                            ],
                          ),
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
    );
  }
}
