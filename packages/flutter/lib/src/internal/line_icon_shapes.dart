part of 'line_icons.dart';

/// The package's own icons: line drawings for a [RefractionIcon].
abstract final class RefractionIcons {
  /// Opens what is below.
  static const chevronDown = RefractionIconShape._(
    'chevronDown',
    strokes: ['m6 9 6 6 6-6'],
  );

  /// Opens what is above.
  static const chevronUp = RefractionIconShape._(
    'chevronUp',
    strokes: ['m18 15-6-6-6 6'],
  );

  /// Back, to the left.
  static const chevronLeft = RefractionIconShape._(
    'chevronLeft',
    strokes: ['m15 18-6-6 6-6'],
  );

  /// On, to the right.
  static const chevronRight = RefractionIconShape._(
    'chevronRight',
    strokes: ['m9 18 6-6-6-6'],
  );

  /// The thinner arrow of a tree row.
  static const treeChevron = RefractionIconShape._(
    'treeChevron',
    strokes: ['m9 6 6 6-6 6'],
    strokeWidth: 1.75,
  );

  /// The arrow of a floating panel that is open.
  static const panelChevronDown = RefractionIconShape._(
    'panelChevronDown',
    strokes: ['M4 6l4 4 4-4'],
    strokeWidth: 1.75,
    box: 16,
  );

  /// The arrow of a floating panel that is shut.
  static const panelChevronUp = RefractionIconShape._(
    'panelChevronUp',
    strokes: ['M4 10l4-4 4 4'],
    strokeWidth: 1.75,
    box: 16,
  );

  /// Opens a rail.
  static const railForward = RefractionIconShape._(
    'railForward',
    strokes: ['M3.5 1.5 7 5 3.5 8.5'],
    strokeWidth: 1.5,
    box: 10,
  );

  /// Shuts a rail.
  static const railBack = RefractionIconShape._(
    'railBack',
    strokes: ['M6.5 1.5 3 5l3.5 3.5'],
    strokeWidth: 1.5,
    box: 10,
  );

  /// Sends.
  static const arrowUp = RefractionIconShape._(
    'arrowUp',
    strokes: ['M12 19V5', 'm5 12 7-7 7 7'],
  );

  /// Down to the newest.
  static const arrowDown = RefractionIconShape._(
    'arrowDown',
    strokes: ['M12 5v14', 'm19 12-7 7-7-7'],
  );

  /// The order of a column.
  static const sortAscending = RefractionIconShape._(
    'sortAscending',
    strokes: ['M12 19V5m-6 6 6-6 6 6'],
  );

  /// Chosen or done.
  static const check = RefractionIconShape._(
    'check',
    strokes: ['M20 6 9 17l-5-5'],
  );

  /// A tick inside a small round or square mark.
  static const checkBold = RefractionIconShape._(
    'checkBold',
    strokes: ['M20 6 9 17l-5-5'],
    strokeWidth: 3,
  );

  /// A step that is done.
  static const stepCheck = RefractionIconShape._(
    'stepCheck',
    strokes: ['M20 6 9 17l-5-5'],
    strokeWidth: 2.5,
  );

  /// The tick of a chosen pill.
  static const pillCheck = RefractionIconShape._(
    'pillCheck',
    strokes: ['m5 12 5 5L20 7'],
    strokeWidth: 3,
  );

  /// What a plan includes.
  static const priceTick = RefractionIconShape._(
    'priceTick',
    strokes: ['M3 8l3.5 3.5L13 4.5'],
    strokeWidth: 1.75,
    box: 16,
  );

  /// Shuts or takes away.
  static const close = RefractionIconShape._(
    'close',
    strokes: ['M18 6 6 18M6 6l12 12'],
  );

  /// Stops the sending of a file.
  static const closeThin = RefractionIconShape._(
    'closeThin',
    strokes: ['M18 6 6 18M6 6l12 12'],
    strokeWidth: 1.75,
  );

  /// Shuts a snackbar.
  static const snackbarClose = RefractionIconShape._(
    'snackbarClose',
    strokes: ['M3 3l8 8M11 3l-8 8'],
    strokeWidth: 1.6,
    box: 14,
  );

  /// Takes a file out of the list.
  static const removeThin = RefractionIconShape._(
    'removeThin',
    strokes: ['M6.5 6.5l11 11', 'M17.5 6.5l-11 11'],
    strokeWidth: 1.75,
  );

  /// Adds.
  static const plus = RefractionIconShape._(
    'plus',
    strokes: ['M12 5v14M5 12h14'],
  );

  /// The one chosen of a group.
  static const dot = RefractionIconShape._(
    'dot',
    fills: ['M0 4a4 4 0 1 0 8 0a4 4 0 1 0 -8 0z'],
    box: 8,
  );

  /// Further actions.
  static const more = RefractionIconShape._(
    'more',
    fills: [
      'M3 12a2 2 0 1 0 4 0a2 2 0 1 0 -4 0z',
      'M10 12a2 2 0 1 0 4 0a2 2 0 1 0 -4 0z',
      'M17 12a2 2 0 1 0 4 0a2 2 0 1 0 -4 0z',
    ],
  );

  /// Further actions of a call.
  static const moreSmall = RefractionIconShape._(
    'moreSmall',
    fills: [
      'M3.75 12a1.25 1.25 0 1 0 2.5 0a1.25 1.25 0 1 0 -2.5 0z',
      'M10.75 12a1.25 1.25 0 1 0 2.5 0a1.25 1.25 0 1 0 -2.5 0z',
      'M17.75 12a1.25 1.25 0 1 0 2.5 0a1.25 1.25 0 1 0 -2.5 0z',
    ],
  );

  /// The options of a video.
  static const moreTile = RefractionIconShape._(
    'moreTile',
    fills: [
      'M3.5 12a1.5 1.5 0 1 0 3 0a1.5 1.5 0 1 0 -3 0z',
      'M10.5 12a1.5 1.5 0 1 0 3 0a1.5 1.5 0 1 0 -3 0z',
      'M17.5 12a1.5 1.5 0 1 0 3 0a1.5 1.5 0 1 0 -3 0z',
    ],
  );

  /// Opens a menu.
  static const menu = RefractionIconShape._(
    'menu',
    strokes: ['M4 6h16M4 12h16M4 18h16'],
  );

  /// Opens the navigation of an app.
  static const menuWide = RefractionIconShape._(
    'menuWide',
    strokes: ['M3 6h18M3 12h18M3 18h18'],
  );

  /// Where a floating panel is taken hold of.
  static const panelGrip = RefractionIconShape._(
    'panelGrip',
    fills: [
      'M4.25 3.5a1.25 1.25 0 1 0 2.5 0a1.25 1.25 0 1 0 -2.5 0z',
      'M4.25 8a1.25 1.25 0 1 0 2.5 0a1.25 1.25 0 1 0 -2.5 0z',
      'M4.25 12.5a1.25 1.25 0 1 0 2.5 0a1.25 1.25 0 1 0 -2.5 0z',
      'M9.25 3.5a1.25 1.25 0 1 0 2.5 0a1.25 1.25 0 1 0 -2.5 0z',
      'M9.25 8a1.25 1.25 0 1 0 2.5 0a1.25 1.25 0 1 0 -2.5 0z',
      'M9.25 12.5a1.25 1.25 0 1 0 2.5 0a1.25 1.25 0 1 0 -2.5 0z',
    ],
    box: 16,
  );

  /// Where a card is taken hold of.
  static const cardGrip = RefractionIconShape._(
    'cardGrip',
    strokes: ['M9 5h.01M9 12h.01M9 19h.01M15 5h.01M15 12h.01M15 19h.01'],
    strokeWidth: 3,
  );

  /// Looks through a list.
  static const search = RefractionIconShape._(
    'search',
    strokes: ['M3 11a8 8 0 1 0 16 0a8 8 0 1 0 -16 0z', 'm21 21-4.35-4.35'],
  );

  /// Looks through emoji or pictures.
  static const pickerSearch = RefractionIconShape._(
    'pickerSearch',
    strokes: ['M3 11a8 8 0 1 0 16 0a8 8 0 1 0 -16 0z', 'm21 21-4.3-4.3'],
  );

  /// Looks through commands.
  static const commandSearch = RefractionIconShape._(
    'commandSearch',
    strokes: ['M4 11a7 7 0 1 0 14 0a7 7 0 1 0 -14 0z', 'm20 20-3.5-3.5'],
  );

  /// Draws nearer.
  static const zoomIn = RefractionIconShape._(
    'zoomIn',
    strokes: [
      'M4 11a7 7 0 1 0 14 0a7 7 0 1 0 -14 0z',
      'm20 20-3.5-3.5M11 8v6M8 11h6',
    ],
  );

  /// Draws further.
  static const zoomOut = RefractionIconShape._(
    'zoomOut',
    strokes: ['M4 11a7 7 0 1 0 14 0a7 7 0 1 0 -14 0z', 'm20 20-3.5-3.5M8 11h6'],
  );

  /// Back to the whole picture.
  static const resetZoom = RefractionIconShape._(
    'resetZoom',
    strokes: ['M3 12a9 9 0 1 0 3-6.7L3 8', 'M3 3v5h5'],
  );

  /// Draws a canvas nearer.
  static const canvasZoomIn = RefractionIconShape._(
    'canvasZoomIn',
    strokes: ['M12 5.5v13M5.5 12h13'],
    strokeWidth: 1.75,
  );

  /// Draws a canvas further.
  static const canvasZoomOut = RefractionIconShape._(
    'canvasZoomOut',
    strokes: ['M5.5 12h13'],
    strokeWidth: 1.75,
  );

  /// Shows all of a canvas.
  static const canvasFit = RefractionIconShape._(
    'canvasFit',
    strokes: [
      'M4 9V6a2 2 0 0 1 2-2h3M15 4h3a2 2 0 0 1 2 2v3M20 15v3a2 2 0 0 1-2 2h-3M9 20H6a2 2 0 0 1-2-2v-3',
    ],
    strokeWidth: 1.75,
  );

  /// A time.
  static const clock = RefractionIconShape._(
    'clock',
    strokes: ['M2 12a10 10 0 1 0 20 0a10 10 0 1 0 -20 0z', 'M12 6v6l4 2'],
  );

  /// Something searched before.
  static const recent = RefractionIconShape._(
    'recent',
    strokes: ['M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0z', 'M12 7v5l3 2'],
  );

  /// Still waiting.
  static const pending = RefractionIconShape._(
    'pending',
    strokes: ['M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM12 7v5l3 2'],
    strokeWidth: 1.75,
  );

  /// Still waiting, beside its words.
  static const pendingLabelled = RefractionIconShape._(
    'pendingLabelled',
    strokes: ['M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM12 7v5l3 2'],
  );

  /// A date.
  static const calendar = RefractionIconShape._(
    'calendar',
    strokes: [
      'M8 2v4M16 2v4M3 10h18',
      'M5 4h14a2 2 0 0 1 2 2v14a2 2 0 0 1 -2 2h-14a2 2 0 0 1 -2 -2v-14a2 2 0 0 1 2 -2z',
    ],
  );

  /// Something failed.
  static const errorCircle = RefractionIconShape._(
    'errorCircle',
    strokes: ['M2 12a10 10 0 1 0 20 0a10 10 0 1 0 -20 0zM15 9l-6 6M9 9l6 6'],
  );

  /// Something went well.
  static const successCircle = RefractionIconShape._(
    'successCircle',
    strokes: [
      'M2 12a10 10 0 1 0 20 0a10 10 0 1 0 -20 0zM8 12.5l2.75 2.75L16 9.5',
    ],
  );

  /// Take care.
  static const warningTriangle = RefractionIconShape._(
    'warningTriangle',
    strokes: [
      'M10.27 4 2.27 17.99a2 2 0 0 0 1.73 3h16a2 2 0 0 0 1.73-3L13.73 4a2 2 0 0 0-3.46 0ZM12 9v4M12 17h.01',
    ],
  );

  /// Worth knowing.
  static const infoCircle = RefractionIconShape._(
    'infoCircle',
    strokes: ['M2 12a10 10 0 1 0 20 0a10 10 0 1 0 -20 0zM12 16v-4M12 8h.01'],
  );

  /// What is wrong with a field or a file.
  static const alertCircle = RefractionIconShape._(
    'alertCircle',
    strokes: ['M2 12a10 10 0 1 0 20 0a10 10 0 1 0 -20 0z', 'M12 8v4M12 16h.01'],
  );

  /// A step that is needed.
  static const stepAlert = RefractionIconShape._(
    'stepAlert',
    strokes: ['M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0z', 'M12 8v4', 'M12 16h.01'],
  );

  /// A file that could not be sent.
  static const chipError = RefractionIconShape._(
    'chipError',
    strokes: [
      'M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0z',
      'M12 7.5v5',
      'M12 16.5h.01',
    ],
  );

  /// More than the limit.
  static const overLimit = RefractionIconShape._(
    'overLimit',
    strokes: [
      'm21.73 18-8-14a2 2 0 0 0-3.48 0l-8 14A2 2 0 0 0 4 21h16a2 2 0 0 0 1.73-3M12 9v4M12 17h.01',
    ],
  );

  /// What was sent has arrived.
  static const feedbackSuccess = RefractionIconShape._(
    'feedbackSuccess',
    strokes: [
      'M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0z',
      'm8.5 12.25 2.5 2.5 4.5-5',
    ],
    strokeWidth: 1.75,
  );

  /// A file that arrived.
  static const uploadComplete = RefractionIconShape._(
    'uploadComplete',
    strokes: ['m5 12.5 4.5 4.5L19 7.5'],
    strokeWidth: 1.75,
  );

  /// A file that did not arrive.
  static const uploadError = RefractionIconShape._(
    'uploadError',
    strokes: [
      'M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18z',
      'M12 7.75v5',
      'M12 16.25h.01',
    ],
    strokeWidth: 1.75,
  );

  /// A recording that cannot be played.
  static const voiceError = RefractionIconShape._(
    'voiceError',
    fills: [
      'M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20zm-1 5h2v7h-2zm0 9h2v2h-2z',
    ],
  );

  /// Looking, in a turning ring.
  static const searching = RefractionIconShape._(
    'searching',
    strokes: ['M21 12a9 9 0 0 0-9-9'],
    faint: ['M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0z'],
  );

  /// Loading, as a turning arc.
  static const loading = RefractionIconShape._(
    'loading',
    strokes: ['M21 12a9 9 0 1 1-6.22-8.56'],
  );

  /// Takes a file.
  static const upload = RefractionIconShape._(
    'upload',
    strokes: [
      'M12 15.5V4',
      'm7.5 8.5 4.5-4.5 4.5 4.5',
      'M4 15v3a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-3',
    ],
    strokeWidth: 1.75,
  );

  /// A file of no known kind.
  static const uploadFile = RefractionIconShape._(
    'uploadFile',
    strokes: [
      'M14 3H7a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V8z',
      'M14 3v5h5',
    ],
    strokeWidth: 1.75,
  );

  /// Sends a file once more.
  static const uploadRetry = RefractionIconShape._(
    'uploadRetry',
    strokes: [
      'M4 12a8 8 0 0 1 13.4-5.9L20 8.5',
      'M20 4v4.5h-4.5',
      'M20 12a8 8 0 0 1-13.4 5.9L4 15.5',
      'M4 20v-4.5h4.5',
    ],
    strokeWidth: 1.75,
  );

  /// Tries once more.
  static const retry = RefractionIconShape._(
    'retry',
    strokes: [
      'M3 12a9 9 0 0 1 15-6.7L21 8',
      'M21 3v5h-5',
      'M21 12a9 9 0 0 1-15 6.7L3 16',
      'M8 16H3v5',
    ],
    strokeWidth: 1.75,
  );

  /// Saves a file.
  static const download = RefractionIconShape._(
    'download',
    strokes: ['M12 3v12M7 10l5 5 5-5M5 21h14'],
    strokeWidth: 1.75,
  );

  /// What is wrong with a file.
  static const fileAlert = RefractionIconShape._(
    'fileAlert',
    strokes: ['M2 12a10 10 0 1 0 20 0a10 10 0 1 0 -20 0z', 'M12 8v4M12 16h.01'],
    strokeWidth: 1.75,
  );

  /// A picture file.
  static const fileImage = RefractionIconShape._(
    'fileImage',
    strokes: [
      'M5 3h14a2 2 0 0 1 2 2v14a2 2 0 0 1 -2 2h-14a2 2 0 0 1 -2 -2v-14a2 2 0 0 1 2 -2z',
      'M7 9a2 2 0 1 0 4 0a2 2 0 1 0 -4 0z',
      'm21 15-3.1-3.1a2 2 0 0 0-2.8 0L6 21',
    ],
    strokeWidth: 1.75,
  );

  /// A video file.
  static const fileVideo = RefractionIconShape._(
    'fileVideo',
    strokes: [
      'M4 6h10a2 2 0 0 1 2 2v8a2 2 0 0 1 -2 2h-10a2 2 0 0 1 -2 -2v-8a2 2 0 0 1 2 -2z',
      'm22 8-6 4 6 4z',
    ],
    strokeWidth: 1.75,
  );

  /// A sound file.
  static const fileAudio = RefractionIconShape._(
    'fileAudio',
    strokes: [
      'M9 18V5l12-2v13',
      'M3 18a3 3 0 1 0 6 0a3 3 0 1 0 -6 0z',
      'M15 16a3 3 0 1 0 6 0a3 3 0 1 0 -6 0z',
    ],
    strokeWidth: 1.75,
  );

  /// A PDF file.
  static const filePdf = RefractionIconShape._(
    'filePdf',
    strokes: [
      'M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z',
      'M14 2v6h6',
      'M8 13h2a1.5 1.5 0 0 1 0 3H8v-3zM8 16v2',
    ],
    strokeWidth: 1.75,
  );

  /// An archive.
  static const fileArchive = RefractionIconShape._(
    'fileArchive',
    strokes: [
      'M3 3h18a1 1 0 0 1 1 1v3a1 1 0 0 1 -1 1h-18a1 1 0 0 1 -1 -1v-3a1 1 0 0 1 1 -1z',
      'M4 8v11a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8M10 12h4',
    ],
    strokeWidth: 1.75,
  );

  /// A file of code.
  static const fileCode = RefractionIconShape._(
    'fileCode',
    strokes: ['m16 18 6-6-6-6', 'm8 6-6 6 6 6'],
    strokeWidth: 1.75,
  );

  /// A spreadsheet.
  static const fileSpreadsheet = RefractionIconShape._(
    'fileSpreadsheet',
    strokes: [
      'M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z',
      'M14 2v6h6',
      'M8 13h8M8 17h8M12 11v8',
    ],
    strokeWidth: 1.75,
  );

  /// A written document.
  static const fileDocument = RefractionIconShape._(
    'fileDocument',
    strokes: [
      'M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z',
      'M14 2v6h6',
      'M8 13h8M8 17h5',
    ],
    strokeWidth: 1.75,
  );

  /// A presentation.
  static const filePresentation = RefractionIconShape._(
    'filePresentation',
    strokes: ['M2 3h20M4 3v11a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V3M12 16v5M8 21h8'],
    strokeWidth: 1.75,
  );

  /// A text file.
  static const fileText = RefractionIconShape._(
    'fileText',
    strokes: [
      'M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z',
      'M14 2v6h6',
      'M8 12h8M8 15h8M8 18h4',
    ],
    strokeWidth: 1.75,
  );

  /// Any other file.
  static const fileOther = RefractionIconShape._(
    'fileOther',
    strokes: [
      'M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z',
      'M14 2v6h6',
    ],
    strokeWidth: 1.75,
  );

  /// A folder.
  static const folder = RefractionIconShape._(
    'folder',
    strokes: [
      'M3 7a2 2 0 0 1 2-2h4l2 2.5h8a2 2 0 0 1 2 2V17a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z',
    ],
    strokeWidth: 1.75,
  );

  /// An open folder.
  static const folderOpen = RefractionIconShape._(
    'folderOpen',
    strokes: [
      'M5.5 19 8 12.2a1.8 1.8 0 0 1 1.7-1.2h11.1a1 1 0 0 1 .95 1.3l-1.9 5.4A1.9 1.9 0 0 1 18.05 19H5a2 2 0 0 1-2-2V7a2 2 0 0 1 2-2h4l2 2.5h7a2 2 0 0 1 2 2V11',
    ],
    strokeWidth: 1.75,
  );

  /// Sent.
  static const messageSent = RefractionIconShape._(
    'messageSent',
    strokes: ['M5 12.5l4.5 4.5L19 7.5'],
    strokeWidth: 1.75,
  );

  /// Sent, beside its words.
  static const messageSentLabelled = RefractionIconShape._(
    'messageSentLabelled',
    strokes: ['M5 12.5l4.5 4.5L19 7.5'],
  );

  /// Delivered or read.
  static const messageRead = RefractionIconShape._(
    'messageRead',
    strokes: ['M1.5 12.5L6 17l9.5-9.5M12 16l1 1 9.5-9.5'],
    strokeWidth: 1.75,
  );

  /// Delivered or read, beside its words.
  static const messageReadLabelled = RefractionIconShape._(
    'messageReadLabelled',
    strokes: ['M1.5 12.5L6 17l9.5-9.5M12 16l1 1 9.5-9.5'],
  );

  /// Not sent.
  static const messageFailed = RefractionIconShape._(
    'messageFailed',
    strokes: ['M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM12 8v4.5M12 16h.01'],
    strokeWidth: 1.75,
  );

  /// Not sent, beside its words.
  static const messageFailedLabelled = RefractionIconShape._(
    'messageFailedLabelled',
    strokes: ['M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM12 8v4.5M12 16h.01'],
  );

  /// A picture in a message.
  static const messageImage = RefractionIconShape._(
    'messageImage',
    strokes: [
      'M5 3h14a2 2 0 0 1 2 2v14a2 2 0 0 1 -2 2h-14a2 2 0 0 1 -2 -2v-14a2 2 0 0 1 2 -2z',
      'M7 9a2 2 0 1 0 4 0a2 2 0 1 0 -4 0z',
      'M21 15l-3.1-3.1a2 2 0 0 0-2.8 0L6 21',
    ],
    strokeWidth: 1.75,
  );

  /// A picture that did not load.
  static const messageBrokenImage = RefractionIconShape._(
    'messageBrokenImage',
    strokes: [
      'M10.4 3H19a2 2 0 0 1 2 2v8.6M3 5v14a2 2 0 0 0 2 2h14M2 2l20 20M13.5 13.5L6 21M18 12l3 3',
    ],
    strokeWidth: 1.75,
  );

  /// Plays what a message holds.
  static const messagePlay = RefractionIconShape._(
    'messagePlay',
    fills: ['M8 5.5v13l10.5-6.5z'],
  );

  /// A video in a message.
  static const messageVideo = RefractionIconShape._(
    'messageVideo',
    strokes: [
      'M4 6h10a2 2 0 0 1 2 2v8a2 2 0 0 1 -2 2h-10a2 2 0 0 1 -2 -2v-8a2 2 0 0 1 2 -2z',
      'M22 8l-6 4 6 4z',
    ],
    strokeWidth: 1.75,
  );

  /// A recording in a message.
  static const messageSound = RefractionIconShape._(
    'messageSound',
    strokes: ['M3 10v4M7.5 7v10M12 4v16M16.5 7v10M21 10v4'],
    strokeWidth: 1.75,
  );

  /// Answers in a thread.
  static const replyBubble = RefractionIconShape._(
    'replyBubble',
    strokes: ['M7.9 20A9 9 0 1 0 4 16.1L2 22Z'],
  );

  /// Answers.
  static const reply = RefractionIconShape._(
    'reply',
    strokes: ['m15 10 5 5-5 5M4 4v7a4 4 0 0 0 4 4h12'],
  );

  /// Attaches a file.
  static const paperclip = RefractionIconShape._(
    'paperclip',
    strokes: [
      'm21.44 11.05-9.19 9.19a6 6 0 0 1-8.49-8.49l8.57-8.57A4 4 0 1 1 17.93 8.81l-8.59 8.57a2 2 0 0 1-2.83-2.83l8.49-8.48',
    ],
  );

  /// Stops.
  static const stop = RefractionIconShape._(
    'stop',
    fills: [
      'M8 6h8a2 2 0 0 1 2 2v8a2 2 0 0 1 -2 2h-8a2 2 0 0 1 -2 -2v-8a2 2 0 0 1 2 -2z',
    ],
  );

  /// Text waiting to be sent.
  static const chipText = RefractionIconShape._(
    'chipText',
    strokes: [
      'M15 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V7Z',
      'M14 2v4a2 2 0 0 0 2 2h4',
      'M8 13h8',
      'M8 17h5',
    ],
  );

  /// A picture waiting to be sent.
  static const chipImage = RefractionIconShape._(
    'chipImage',
    strokes: [
      'M5 3h14a2 2 0 0 1 2 2v14a2 2 0 0 1 -2 2h-14a2 2 0 0 1 -2 -2v-14a2 2 0 0 1 2 -2z',
      'M7 9a2 2 0 1 0 4 0a2 2 0 1 0 -4 0z',
      'm21 15-3.1-3.1a2 2 0 0 0-2.8 0L6 21',
    ],
  );

  /// A video waiting to be sent.
  static const chipVideo = RefractionIconShape._(
    'chipVideo',
    strokes: [
      'M4 6h10a2 2 0 0 1 2 2v8a2 2 0 0 1 -2 2h-10a2 2 0 0 1 -2 -2v-8a2 2 0 0 1 2 -2z',
      'm16 13 5.2 3.5a.5.5 0 0 0 .8-.4V7.9a.5.5 0 0 0-.8-.4L16 10.5',
    ],
  );

  /// A sound waiting to be sent.
  static const chipAudio = RefractionIconShape._(
    'chipAudio',
    strokes: [
      'M9 18V5l12-2v13',
      'M3 18a3 3 0 1 0 6 0a3 3 0 1 0 -6 0z',
      'M15 16a3 3 0 1 0 6 0a3 3 0 1 0 -6 0z',
    ],
  );

  /// A file waiting to be sent.
  static const chipFile = RefractionIconShape._(
    'chipFile',
    strokes: [
      'M15 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V7Z',
      'M14 2v4a2 2 0 0 0 2 2h4',
    ],
  );

  /// A face.
  static const smile = RefractionIconShape._(
    'smile',
    strokes: [
      'M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0z',
      'M8 14s1.5 2 4 2 4-2 4-2',
      'M9 9h.01M15 9h.01',
    ],
  );

  /// Adds a reaction.
  static const addReaction = RefractionIconShape._(
    'addReaction',
    strokes: [
      'M22 11v1a10 10 0 1 1-9-10M8 14s1.5 2 4 2 4-2 4-2M9 9h.01M15 9h.01M16 5h6M19 2v6',
    ],
  );

  /// Heavy text.
  static const bold = RefractionIconShape._(
    'bold',
    strokes: [
      'M6 12h9a4 4 0 0 1 0 8H7a1 1 0 0 1-1-1V5a1 1 0 0 1 1-1h7a4 4 0 0 1 0 8',
    ],
  );

  /// Slanted text.
  static const italic = RefractionIconShape._(
    'italic',
    strokes: ['M19 4h-9M14 20H5M15 4 9 20'],
  );

  /// Heavy text, on the message composer.
  static const chatBold = RefractionIconShape._(
    'chatBold',
    strokes: ['M6 4h8a4 4 0 0 1 0 8H6z', 'M6 12h9a4 4 0 0 1 0 8H6z'],
  );

  /// A quotation, on the message composer.
  static const chatQuote = RefractionIconShape._(
    'chatQuote',
    strokes: [
      'M3 21c3 0 7-1 7-8V5c0-1.25-.756-2.017-2-2H4c-1.25 0-2 .75-2 1.972V11c0 1.25.75 2 2 2 1 0 1 0 1 1v1c0 1-1 2-2 2s-1 .008-1 1.031V20c0 1 0 1 1 1z',
      'M15 21c3 0 7-1 7-8V5c0-1.25-.757-2.017-2-2h-4c-1.25 0-2 .75-2 1.972V11c0 1.25.75 2 2 2h.75c0 2.25.25 4-2.75 4v3c0 1 0 1 1 1z',
    ],
  );

  /// A list, on the message composer.
  static const chatBulletList = RefractionIconShape._(
    'chatBulletList',
    strokes: ['M8 6h13M8 12h13M8 18h13M3 6h.01M3 12h.01M3 18h.01'],
  );

  /// Struck through text.
  static const strikethrough = RefractionIconShape._(
    'strikethrough',
    strokes: ['M16 4H9a3 3 0 0 0-2.83 4M14 12a4 4 0 0 1 0 8H6M4 12h16'],
  );

  /// Code.
  static const code = RefractionIconShape._(
    'code',
    strokes: ['m16 18 6-6-6-6M8 6l-6 6 6 6'],
  );

  /// A link.
  static const link = RefractionIconShape._(
    'link',
    strokes: [
      'M10 13a5 5 0 0 0 7.54.54l3-3a5 5 0 0 0-7.07-7.07l-1.72 1.71M14 11a5 5 0 0 0-7.54-.54l-3 3a5 5 0 0 0 7.07 7.07l1.71-1.71',
    ],
  );

  /// A heading.
  static const heading = RefractionIconShape._(
    'heading',
    strokes: ['M6 12h12M6 20V4M18 20V4'],
  );

  /// A quotation.
  static const blockquote = RefractionIconShape._(
    'blockquote',
    strokes: [
      'M16 3a2 2 0 0 0-2 2v6a2 2 0 0 0 2 2 1 1 0 0 1 1 1v1a2 2 0 0 1-2 2 1 1 0 0 0-1 1v2a1 1 0 0 0 1 1 6 6 0 0 0 6-6V5a2 2 0 0 0-2-2zM5 3a2 2 0 0 0-2 2v6a2 2 0 0 0 2 2 1 1 0 0 1 1 1v1a2 2 0 0 1-2 2 1 1 0 0 0-1 1v2a1 1 0 0 0 1 1 6 6 0 0 0 6-6V5a2 2 0 0 0-2-2z',
    ],
  );

  /// A list.
  static const bulletList = RefractionIconShape._(
    'bulletList',
    strokes: ['M3.5 6h.01M3.5 12h.01M3.5 18h.01M8 6h13M8 12h13M8 18h13'],
  );

  /// A numbered list.
  static const orderedList = RefractionIconShape._(
    'orderedList',
    strokes: [
      'M10 6h11M10 12h11M10 18h11M4 6h1v4M4 10h2M6 18H4c0-1 2-2 2-3s-1-1.5-2-1',
    ],
  );

  /// Takes back.
  static const undo = RefractionIconShape._(
    'undo',
    strokes: ['M9 14 4 9l5-5M4 9h10.5a5.5 5.5 0 0 1 0 11H11'],
  );

  /// Does again.
  static const redo = RefractionIconShape._(
    'redo',
    strokes: ['m15 14 5-5-5-5M20 9H9.5a5.5 5.5 0 0 0 0 11H13'],
  );

  /// Changes.
  static const edit = RefractionIconShape._(
    'edit',
    strokes: ['M12 20h9', 'M16.5 3.5a2.12 2.12 0 0 1 3 3L7 19l-4 1 1-4Z'],
  );

  /// Copies.
  static const copy = RefractionIconShape._(
    'copy',
    strokes: [
      'M10 8h10a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H10a2 2 0 0 1-2-2V10a2 2 0 0 1 2-2ZM4 16a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2',
    ],
  );

  /// Shows what is hidden.
  static const eye = RefractionIconShape._(
    'eye',
    strokes: [
      'M2 12s3-7 10-7 10 7 10 7-3 7-10 7-10-7-10-7Z',
      'M9 12a3 3 0 1 0 6 0a3 3 0 1 0 -6 0z',
    ],
  );

  /// Hides it.
  static const eyeOff = RefractionIconShape._(
    'eyeOff',
    strokes: [
      'M9.88 9.88a3 3 0 1 0 4.24 4.24',
      'M10.73 5.08A10.43 10.43 0 0 1 12 5c7 0 10 7 10 7a13.16 13.16 0 0 1-1.67 2.68',
      'M6.61 6.61A13.526 13.526 0 0 0 2 12s3 7 10 7a9.74 9.74 0 0 0 5.39-1.61',
      'M2 2L22 22',
    ],
  );

  /// Pins.
  static const pin = RefractionIconShape._(
    'pin',
    strokes: [
      'M12 17v5M9 10.8V4h6v6.8l2.6 2.6c.3.3.4.6.4 1V16H6v-1.6c0-.4.1-.7.4-1z',
    ],
  );

  /// Puts a video first.
  static const videoPin = RefractionIconShape._(
    'videoPin',
    strokes: [
      'M12 17L12 22',
      'M5 17h14v-1.76a2 2 0 0 0-1.11-1.79l-1.78-.9A2 2 0 0 1 15 10.76V6h1a2 2 0 0 0 0-4H8a2 2 0 0 0 0 4h1v4.76a2 2 0 0 1-1.11 1.79l-1.78.9A2 2 0 0 0 5 15.24Z',
    ],
  );

  /// No longer first.
  static const videoPinOff = RefractionIconShape._(
    'videoPinOff',
    strokes: [
      'M2 2L22 22',
      'M12 17L12 22',
      'M9 9v1.76a2 2 0 0 1-1.11 1.79l-1.78.9A2 2 0 0 0 5 15.24V17h12',
      'M15 9.34V6h1a2 2 0 0 0 0-4H7.89',
    ],
  );

  /// Shows the whole list.
  static const openList = RefractionIconShape._(
    'openList',
    strokes: ['M8 6h13M8 12h13M8 18h13M3 6h.01M3 12h.01M3 18h.01'],
  );

  /// Not bookmarked.
  static const bookmark = RefractionIconShape._(
    'bookmark',
    strokes: ['M18 21l-6-4-6 4V5a2 2 0 0 1 2-2h8a2 2 0 0 1 2 2z'],
  );

  /// Bookmarked.
  static const bookmarked = RefractionIconShape._(
    'bookmarked',
    strokes: ['M18 21l-6-4-6 4V5a2 2 0 0 1 2-2h8a2 2 0 0 1 2 2z'],
    fills: ['M18 21l-6-4-6 4V5a2 2 0 0 1 2-2h8a2 2 0 0 1 2 2z'],
  );

  /// The light theme.
  static const sun = RefractionIconShape._(
    'sun',
    strokes: [
      'M7 12a5 5 0 1 0 10 0a5 5 0 1 0 -10 0z',
      'M12 1v2M12 21v2M4.22 4.22l1.42 1.42M18.36 18.36l1.42 1.42M1 12h2M21 12h2M4.22 19.78l1.42-1.42M18.36 5.64l1.42-1.42',
    ],
  );

  /// The dark theme.
  static const moon = RefractionIconShape._(
    'moon',
    strokes: ['M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z'],
  );

  /// The system's theme.
  static const monitor = RefractionIconShape._(
    'monitor',
    strokes: [
      'M4 3h16a2 2 0 0 1 2 2v10a2 2 0 0 1 -2 2h-16a2 2 0 0 1 -2 -2v-10a2 2 0 0 1 2 -2z',
      'M8 21h8M12 17v4',
    ],
  );

  /// The microphone.
  static const mic = RefractionIconShape._(
    'mic',
    strokes: [
      'M12 2a3 3 0 0 0-3 3v7a3 3 0 0 0 6 0V5a3 3 0 0 0-3-3Z',
      'M19 10v2a7 7 0 0 1-14 0v-2',
      'M12 19v3',
    ],
  );

  /// The microphone is off.
  static const micOff = RefractionIconShape._(
    'micOff',
    strokes: [
      'm2 2 20 20',
      'M18.89 13.23A7.12 7.12 0 0 0 19 12v-2',
      'M5 10v2a7 7 0 0 0 12 5',
      'M15 9.34V5a3 3 0 0 0-5.68-1.33',
      'M9 9v3a3 3 0 0 0 5.12 2.12',
      'M12 19v3',
    ],
  );

  /// A raised hand.
  static const hand = RefractionIconShape._(
    'hand',
    strokes: [
      'M18 11V6a2 2 0 0 0-4 0',
      'M14 10V4a2 2 0 0 0-4 0v2',
      'M10 10.5V6a2 2 0 0 0-4 0v8',
      'M18 8a2 2 0 1 1 4 0v6a8 8 0 0 1-8 8h-2c-2.8 0-4.5-.86-5.99-2.34l-3.6-3.6a2 2 0 0 1 2.83-2.82L7 15',
    ],
  );

  /// Muted, on the badge of a face.
  static const roomMicOff = RefractionIconShape._(
    'roomMicOff',
    strokes: [
      'm2 2 20 20',
      'M18.89 13.23A7.12 7.12 0 0 0 19 12v-2',
      'M5 10v2a7 7 0 0 0 12 5',
      'M15 9.34V5a3 3 0 0 0-5.68-1.33',
      'M9 9v3a3 3 0 0 0 5.12 2.12',
      'M12 19v3',
    ],
    strokeWidth: 2.25,
  );

  /// A raised hand, on the badge of a face.
  static const roomHand = RefractionIconShape._(
    'roomHand',
    strokes: [
      'M18 11V6a2 2 0 0 0-4 0',
      'M14 10V4a2 2 0 0 0-4 0v2',
      'M10 10.5V6a2 2 0 0 0-4 0v8',
      'M18 8a2 2 0 1 1 4 0v6a8 8 0 0 1-8 8h-2c-2.8 0-4.5-.86-5.99-2.34l-3.6-3.6a2 2 0 0 1 2.83-2.82L7 15',
    ],
    strokeWidth: 2.25,
  );

  /// The camera.
  static const camera = RefractionIconShape._(
    'camera',
    strokes: [
      'm16 13 5.223 3.482a.5.5 0 0 0 .777-.416V7.87a.5.5 0 0 0-.752-.432L16 10.5',
      'M4 6h10a2 2 0 0 1 2 2v8a2 2 0 0 1 -2 2h-10a2 2 0 0 1 -2 -2v-8a2 2 0 0 1 2 -2z',
    ],
  );

  /// The camera is off.
  static const cameraOff = RefractionIconShape._(
    'cameraOff',
    strokes: [
      'M10.66 6H14a2 2 0 0 1 2 2v2.5l5.248-3.062A.5.5 0 0 1 22 7.87v8.196',
      'M16 16a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h2',
      'm2 2 20 20',
    ],
  );

  /// The camera, before a call.
  static const lobbyCamera = RefractionIconShape._(
    'lobbyCamera',
    strokes: [
      'm16 13 5.22 3.48a.5.5 0 0 0 .78-.42V7.87a.5.5 0 0 0-.75-.43L16 10.5',
      'M4 6h10a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2Z',
    ],
  );

  /// The camera is off, before a call.
  static const lobbyCameraOff = RefractionIconShape._(
    'lobbyCameraOff',
    strokes: [
      'M10.66 6H14a2 2 0 0 1 2 2v2.5l5.25-3.06a.5.5 0 0 1 .75.43v8.2',
      'M16 16a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h2',
      'm2 2 20 20',
    ],
  );

  /// A call.
  static const call = RefractionIconShape._(
    'call',
    strokes: [
      'M22 16.92v3a2 2 0 0 1-2.18 2 19.79 19.79 0 0 1-8.63-3.07 19.5 19.5 0 0 1-6-6 19.79 19.79 0 0 1-3.07-8.67A2 2 0 0 1 4.11 2h3a2 2 0 0 1 2 1.72 12.84 12.84 0 0 0 .7 2.81 2 2 0 0 1-.45 2.11L8.09 9.91a16 16 0 0 0 6 6l1.27-1.27a2 2 0 0 1 2.11-.45 12.84 12.84 0 0 0 2.81.7A2 2 0 0 1 22 16.92z',
    ],
  );

  /// Declines a call.
  static const hangUp = RefractionIconShape._(
    'hangUp',
    strokes: [
      'M22 16.92v3a2 2 0 0 1-2.18 2 19.79 19.79 0 0 1-8.63-3.07 19.5 19.5 0 0 1-6-6 19.79 19.79 0 0 1-3.07-8.67A2 2 0 0 1 4.11 2h3a2 2 0 0 1 2 1.72 12.84 12.84 0 0 0 .7 2.81 2 2 0 0 1-.45 2.11L8.09 9.91a16 16 0 0 0 6 6l1.27-1.27a2 2 0 0 1 2.11-.45 12.84 12.84 0 0 0 2.81.7A2 2 0 0 1 22 16.92z',
    ],
    turn: 135,
  );

  /// A video call.
  static const callVideo = RefractionIconShape._(
    'callVideo',
    strokes: [
      'm22 8-6 4 6 4V8Z',
      'M4 6h10a2 2 0 0 1 2 2v8a2 2 0 0 1 -2 2h-10a2 2 0 0 1 -2 -2v-8a2 2 0 0 1 2 -2z',
    ],
  );

  /// Leaves a call.
  static const leave = RefractionIconShape._(
    'leave',
    strokes: [
      'M10.68 13.31a16 16 0 0 0 3.41 2.6l1.27-1.27a2 2 0 0 1 2.11-.45 12.84 12.84 0 0 0 2.81.7 2 2 0 0 1 1.72 2v3a2 2 0 0 1-2.18 2 19.79 19.79 0 0 1-8.63-3.07 19.42 19.42 0 0 1-3.33-2.67m-2.67-3.34a19.79 19.79 0 0 1-3.07-8.63A2 2 0 0 1 4.11 2h3a2 2 0 0 1 2 1.72 12.84 12.84 0 0 0 .7 2.81 2 2 0 0 1-.45 2.11L8.09 9.91',
      'M22 2 2 22',
    ],
  );

  /// Shows the screen to the others.
  static const screenShare = RefractionIconShape._(
    'screenShare',
    strokes: [
      'm9 10 3-3 3 3',
      'M12 13V7',
      'M4 3h16a2 2 0 0 1 2 2v10a2 2 0 0 1 -2 2h-16a2 2 0 0 1 -2 -2v-10a2 2 0 0 1 2 -2z',
      'M12 17v4',
      'M8 21h8',
    ],
  );

  /// Reactions in a call.
  static const reactions = RefractionIconShape._(
    'reactions',
    strokes: [
      'M2 12a10 10 0 1 0 20 0a10 10 0 1 0 -20 0z',
      'M8 14s1.5 2 4 2 4-2 4-2',
      'M9 9h.01',
      'M15 9h.01',
    ],
  );

  /// Captions.
  static const captions = RefractionIconShape._(
    'captions',
    strokes: [
      'M5 5h14a2 2 0 0 1 2 2v10a2 2 0 0 1 -2 2h-14a2 2 0 0 1 -2 -2v-10a2 2 0 0 1 2 -2z',
      'M7 15h4',
      'M15 15h2',
      'M7 11h2',
      'M13 11h4',
    ],
  );

  /// The call in a small window.
  static const pictureInPicture = RefractionIconShape._(
    'pictureInPicture',
    strokes: [
      'M21 9V6a2 2 0 0 0-2-2H4a2 2 0 0 0-2 2v10a2 2 0 0 0 2 2h4',
      'M14 13h6a2 2 0 0 1 2 2v3a2 2 0 0 1 -2 2h-6a2 2 0 0 1 -2 -2v-3a2 2 0 0 1 2 -2z',
    ],
  );

  /// Records.
  static const record = RefractionIconShape._(
    'record',
    strokes: [
      'M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0z',
      'M8 12a4 4 0 1 0 8 0a4 4 0 1 0 -8 0z',
    ],
    fills: ['M8 12a4 4 0 1 0 8 0a4 4 0 1 0 -8 0z'],
  );

  /// The chat of a call.
  static const chat = RefractionIconShape._(
    'chat',
    strokes: ['M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z'],
  );

  /// Who is in a call.
  static const people = RefractionIconShape._(
    'people',
    strokes: [
      'M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2',
      'M5 7a4 4 0 1 0 8 0a4 4 0 1 0 -8 0z',
      'M22 21v-2a4 4 0 0 0-3-3.87',
      'M16 3.13a4 4 0 0 1 0 7.75',
    ],
  );

  /// Is speaking.
  static const tileSpeaking = RefractionIconShape._(
    'tileSpeaking',
    strokes: ['M4 10v4', 'M9 6v12', 'M14 3v18', 'M19 8v8'],
    strokeWidth: 2.5,
  );

  /// A shared screen.
  static const tileScreen = RefractionIconShape._(
    'tileScreen',
    strokes: [
      'M4 3h16a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2Z',
      'M8 21h8',
      'M12 17v4',
    ],
  );

  /// Cannot be heard.
  static const tileMuted = RefractionIconShape._(
    'tileMuted',
    strokes: [
      'M2 2l20 20',
      'M18.89 13.23A7.12 7.12 0 0 0 19 12v-2',
      'M5 10v2a7 7 0 0 0 12 5',
      'M15 9.34V5a3 3 0 0 0-5.68-1.33',
      'M9 9v3a3 3 0 0 0 5.12 2.12',
      'M12 19v3',
    ],
  );

  /// A raised hand, on a video.
  static const tileHand = RefractionIconShape._(
    'tileHand',
    strokes: [
      'M18 11V6a2 2 0 0 0-4 0v5',
      'M14 10V4a2 2 0 0 0-4 0v2',
      'M10 10.5V6a2 2 0 0 0-4 0v8',
      'M18 8a2 2 0 1 1 4 0v6a8 8 0 0 1-8 8h-2c-2.8 0-4.5-.86-5.99-2.34l-3.6-3.6a2 2 0 0 1 2.83-2.82L7 15',
    ],
  );

  /// Pinned.
  static const tilePin = RefractionIconShape._(
    'tilePin',
    strokes: [
      'M12 17v5',
      'M5 17h14v-1.76a2 2 0 0 0-1.11-1.79l-1.78-.9A2 2 0 0 1 15 10.76V6h1a2 2 0 0 0 0-4H8a2 2 0 0 0 0 4h1v4.76a2 2 0 0 1-1.11 1.79l-1.78.9A2 2 0 0 0 5 15.24Z',
    ],
  );

  /// Fills the stage.
  static const maximize = RefractionIconShape._(
    'maximize',
    strokes: ['M15 3h6v6', 'M9 21H3v-6', 'M21 3L14 10', 'M3 21L10 14'],
  );

  /// Back among the others.
  static const minimize = RefractionIconShape._(
    'minimize',
    strokes: ['M4 14h6v6', 'M20 10h-6V4', 'M14 10L21 3', 'M3 21L10 14'],
  );

  /// Plays.
  static const play = RefractionIconShape._(
    'play',
    fills: [
      'M8 5.1v13.8a1 1 0 0 0 1.54.84l10.7-6.9a1 1 0 0 0 0-1.68l-10.7-6.9A1 1 0 0 0 8 5.1Z',
    ],
  );

  /// Pauses.
  static const pause = RefractionIconShape._(
    'pause',
    fills: [
      'M8.25 5A1.75 1.75 0 0 0 6.5 6.75v10.5a1.75 1.75 0 1 0 3.5 0V6.75A1.75 1.75 0 0 0 8.25 5Z',
      'M15.75 5A1.75 1.75 0 0 0 14 6.75v10.5a1.75 1.75 0 1 0 3.5 0V6.75A1.75 1.75 0 0 0 15.75 5Z',
    ],
  );

  /// Plays a recording.
  static const voicePlay = RefractionIconShape._(
    'voicePlay',
    fills: [
      'M8 5.5v13a1 1 0 0 0 1.5.86l10.5-6.5a1 1 0 0 0 0-1.72L9.5 4.64A1 1 0 0 0 8 5.5z',
    ],
  );

  /// Pauses a recording.
  static const voicePause = RefractionIconShape._(
    'voicePause',
    fills: [
      'M7 5h2a1 1 0 0 1 1 1v12a1 1 0 0 1 -1 1h-2a1 1 0 0 1 -1 -1v-12a1 1 0 0 1 1 -1z',
      'M15 5h2a1 1 0 0 1 1 1v12a1 1 0 0 1 -1 1h-2a1 1 0 0 1 -1 -1v-12a1 1 0 0 1 1 -1z',
    ],
  );

  /// The sound is on.
  static const sound = RefractionIconShape._(
    'sound',
    strokes: [
      'M11 4.7a.7.7 0 0 0-1.2-.5L6.41 7.59A1.4 1.4 0 0 1 5.42 8H3a1 1 0 0 0-1 1v6a1 1 0 0 0 1 1h2.42a1.4 1.4 0 0 1 .99.41l3.39 3.39a.7.7 0 0 0 1.2-.5Z',
      'M16 9a5 5 0 0 1 0 6',
      'M19.36 18.36a9 9 0 0 0 0-12.72',
    ],
  );

  /// The sound is off.
  static const soundOff = RefractionIconShape._(
    'soundOff',
    strokes: [
      'M11 4.7a.7.7 0 0 0-1.2-.5L6.41 7.59A1.4 1.4 0 0 1 5.42 8H3a1 1 0 0 0-1 1v6a1 1 0 0 0 1 1h2.42a1.4 1.4 0 0 1 .99.41l3.39 3.39a.7.7 0 0 0 1.2-.5Z',
      'm22 9-6 6',
      'm16 9 6 6',
    ],
  );

  /// A voice that is heard.
  static const voiceOn = RefractionIconShape._(
    'voiceOn',
    strokes: [
      'M4 9v6h4l5 4V5L8 9H4Z',
      'M16 8.5a4 4 0 0 1 0 7',
      'M18.5 6a7 7 0 0 1 0 12',
    ],
  );

  /// A voice that is muted.
  static const voiceMuted = RefractionIconShape._(
    'voiceMuted',
    strokes: ['M4 9v6h4l5 4V5L8 9H4Z', 'm19 9-4 4', 'm15 9 4 4'],
  );

  /// Plays again.
  static const replay = RefractionIconShape._(
    'replay',
    strokes: ['M3 12a9 9 0 1 0 9-9 9.75 9.75 0 0 0-6.74 2.74L3 8', 'M3 3v5h5'],
  );

  /// There is no video.
  static const noVideo = RefractionIconShape._(
    'noVideo',
    strokes: [
      'm16 13 5.22 3.48a.5.5 0 0 0 .78-.41V7.87a.5.5 0 0 0-.75-.43L16 10.5',
      'M4 6h10a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2Z',
    ],
  );

  /// A picture that did not load.
  static const brokenPicture = RefractionIconShape._(
    'brokenPicture',
    strokes: [
      'M21 13.5V19a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-5l4-4 5 5 3-3 2 1.5 4-1.5V5a2 2 0 0 0-2-2H5a2 2 0 0 0-2 2v4',
    ],
  );
}

/// Every shape, for the tests of the set.
@visibleForTesting
const List<RefractionIconShape> debugRefractionIcons = [
  RefractionIcons.chevronDown,
  RefractionIcons.chevronUp,
  RefractionIcons.chevronLeft,
  RefractionIcons.chevronRight,
  RefractionIcons.treeChevron,
  RefractionIcons.panelChevronDown,
  RefractionIcons.panelChevronUp,
  RefractionIcons.railForward,
  RefractionIcons.railBack,
  RefractionIcons.arrowUp,
  RefractionIcons.arrowDown,
  RefractionIcons.sortAscending,
  RefractionIcons.check,
  RefractionIcons.checkBold,
  RefractionIcons.stepCheck,
  RefractionIcons.pillCheck,
  RefractionIcons.priceTick,
  RefractionIcons.close,
  RefractionIcons.closeThin,
  RefractionIcons.snackbarClose,
  RefractionIcons.removeThin,
  RefractionIcons.plus,
  RefractionIcons.dot,
  RefractionIcons.more,
  RefractionIcons.moreSmall,
  RefractionIcons.moreTile,
  RefractionIcons.menu,
  RefractionIcons.menuWide,
  RefractionIcons.panelGrip,
  RefractionIcons.cardGrip,
  RefractionIcons.search,
  RefractionIcons.pickerSearch,
  RefractionIcons.commandSearch,
  RefractionIcons.zoomIn,
  RefractionIcons.zoomOut,
  RefractionIcons.resetZoom,
  RefractionIcons.canvasZoomIn,
  RefractionIcons.canvasZoomOut,
  RefractionIcons.canvasFit,
  RefractionIcons.clock,
  RefractionIcons.recent,
  RefractionIcons.pending,
  RefractionIcons.pendingLabelled,
  RefractionIcons.calendar,
  RefractionIcons.errorCircle,
  RefractionIcons.successCircle,
  RefractionIcons.warningTriangle,
  RefractionIcons.infoCircle,
  RefractionIcons.alertCircle,
  RefractionIcons.stepAlert,
  RefractionIcons.chipError,
  RefractionIcons.overLimit,
  RefractionIcons.feedbackSuccess,
  RefractionIcons.uploadComplete,
  RefractionIcons.uploadError,
  RefractionIcons.voiceError,
  RefractionIcons.searching,
  RefractionIcons.loading,
  RefractionIcons.upload,
  RefractionIcons.uploadFile,
  RefractionIcons.uploadRetry,
  RefractionIcons.retry,
  RefractionIcons.download,
  RefractionIcons.fileAlert,
  RefractionIcons.fileImage,
  RefractionIcons.fileVideo,
  RefractionIcons.fileAudio,
  RefractionIcons.filePdf,
  RefractionIcons.fileArchive,
  RefractionIcons.fileCode,
  RefractionIcons.fileSpreadsheet,
  RefractionIcons.fileDocument,
  RefractionIcons.filePresentation,
  RefractionIcons.fileText,
  RefractionIcons.fileOther,
  RefractionIcons.folder,
  RefractionIcons.folderOpen,
  RefractionIcons.messageSent,
  RefractionIcons.messageSentLabelled,
  RefractionIcons.messageRead,
  RefractionIcons.messageReadLabelled,
  RefractionIcons.messageFailed,
  RefractionIcons.messageFailedLabelled,
  RefractionIcons.messageImage,
  RefractionIcons.messageBrokenImage,
  RefractionIcons.messagePlay,
  RefractionIcons.messageVideo,
  RefractionIcons.messageSound,
  RefractionIcons.replyBubble,
  RefractionIcons.reply,
  RefractionIcons.paperclip,
  RefractionIcons.stop,
  RefractionIcons.chipText,
  RefractionIcons.chipImage,
  RefractionIcons.chipVideo,
  RefractionIcons.chipAudio,
  RefractionIcons.chipFile,
  RefractionIcons.smile,
  RefractionIcons.addReaction,
  RefractionIcons.bold,
  RefractionIcons.italic,
  RefractionIcons.chatBold,
  RefractionIcons.chatQuote,
  RefractionIcons.chatBulletList,
  RefractionIcons.strikethrough,
  RefractionIcons.code,
  RefractionIcons.link,
  RefractionIcons.heading,
  RefractionIcons.blockquote,
  RefractionIcons.bulletList,
  RefractionIcons.orderedList,
  RefractionIcons.undo,
  RefractionIcons.redo,
  RefractionIcons.edit,
  RefractionIcons.copy,
  RefractionIcons.eye,
  RefractionIcons.eyeOff,
  RefractionIcons.pin,
  RefractionIcons.videoPin,
  RefractionIcons.videoPinOff,
  RefractionIcons.openList,
  RefractionIcons.bookmark,
  RefractionIcons.bookmarked,
  RefractionIcons.sun,
  RefractionIcons.moon,
  RefractionIcons.monitor,
  RefractionIcons.mic,
  RefractionIcons.micOff,
  RefractionIcons.hand,
  RefractionIcons.roomMicOff,
  RefractionIcons.roomHand,
  RefractionIcons.camera,
  RefractionIcons.cameraOff,
  RefractionIcons.lobbyCamera,
  RefractionIcons.lobbyCameraOff,
  RefractionIcons.call,
  RefractionIcons.hangUp,
  RefractionIcons.callVideo,
  RefractionIcons.leave,
  RefractionIcons.screenShare,
  RefractionIcons.reactions,
  RefractionIcons.captions,
  RefractionIcons.pictureInPicture,
  RefractionIcons.record,
  RefractionIcons.chat,
  RefractionIcons.people,
  RefractionIcons.tileSpeaking,
  RefractionIcons.tileScreen,
  RefractionIcons.tileMuted,
  RefractionIcons.tileHand,
  RefractionIcons.tilePin,
  RefractionIcons.maximize,
  RefractionIcons.minimize,
  RefractionIcons.play,
  RefractionIcons.pause,
  RefractionIcons.voicePlay,
  RefractionIcons.voicePause,
  RefractionIcons.sound,
  RefractionIcons.soundOff,
  RefractionIcons.voiceOn,
  RefractionIcons.voiceMuted,
  RefractionIcons.replay,
  RefractionIcons.noVideo,
  RefractionIcons.brokenPicture,
];
