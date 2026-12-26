export {
  ImageViewer,
  type ImageViewerProps,
  type ImageViewerImage,
  type ImageViewerLabels,
} from './image-viewer.js'

// Every custom property it reads, and the headless constants and the looks of
// its parts for consumers that build their own controls.
export {
  imageViewerTokens,
  imageViewerCaptionClass,
  imageViewerFigureClass,
  imageViewerFrameClass,
  imageViewerImageVariants,
  imageViewerNavVariants,
  imageViewerPositionClass,
  imageViewerToolbarClass,
  IMAGE_VIEWER_MIN_ZOOM,
  IMAGE_VIEWER_MAX_ZOOM,
  IMAGE_VIEWER_DEFAULT_LABELS,
  imageViewerStageVariants,
} from '@refraction-ui/image-viewer'
