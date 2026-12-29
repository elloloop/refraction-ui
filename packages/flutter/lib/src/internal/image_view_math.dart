import 'dart:math' as math;
import 'dart:ui';

/// The least and the most zoom: fitted to the stage, and eight times that.
const double imageViewerMinZoom = 1;
const double imageViewerMaxZoom = 8;

/// One press of a zoom button or key.
const double imageViewerZoomStep = 1.5;

/// Where a double tap zooms to.
const double imageViewerDoubleTapZoom = 2;

/// How far one arrow key moves a zoomed image.
const double imageViewerPanStep = 48;

/// The zoom, and how far the image's centre is from the stage's centre.
typedef ImageView = ({double scale, Offset offset});

/// The fitted, centred view.
const ImageView fittedView = (scale: 1, offset: Offset.zero);

bool isZoomed(ImageView view) => view.scale > imageViewerMinZoom + 1e-6;

/// The image's size at zoom 1: inside the stage and never over its own size.
Size fitImage(Size natural, Size stage) {
  if (natural.isEmpty || stage.isEmpty) return Size.zero;
  final ratio = math.min(
    1.0,
    math.min(stage.width / natural.width, stage.height / natural.height),
  );
  return natural * ratio;
}

/// [view] held to the zoom's range and so that no edge of an image that is
/// larger than the stage comes inside it.
ImageView clampView(
  ImageView view, {
  required Size image,
  required Size stage,
}) {
  final scale = view.scale.clamp(imageViewerMinZoom, imageViewerMaxZoom);
  double along(double value, double image, double stage) {
    final bound = math.max(0.0, (image * scale - stage) / 2);
    return value.clamp(-bound, bound) + 0;
  }

  return (
    scale: scale,
    offset: Offset(
      along(view.offset.dx, image.width, stage.width),
      along(view.offset.dy, image.height, stage.height),
    ),
  );
}

/// Zooms to [scale], keeping the point of the image under [focal] (from the
/// stage's centre) where it is.
ImageView zoomView(
  ImageView view,
  double scale, {
  required Size image,
  required Size stage,
  Offset focal = Offset.zero,
}) {
  final next = scale.clamp(imageViewerMinZoom, imageViewerMaxZoom);
  return clampView(
    (scale: next, offset: focal - (focal - view.offset) * (next / view.scale)),
    image: image,
    stage: stage,
  );
}

/// The zoom after a wheel moved [delta] pixels; scrolling up zooms in. A
/// [pinch] on a trackpad arrives in much smaller steps, so each counts for more.
double wheelZoom(double scale, double delta, {bool pinch = false}) =>
    scale * math.exp(-delta * (pinch ? 0.01 : 0.002));

/// The image after [by] steps from [index].
int stepIndex(int index, int by, int count, {required bool loop}) =>
    loop ? (index + by) % count : (index + by).clamp(0, count - 1);
