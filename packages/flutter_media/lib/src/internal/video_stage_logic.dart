/// The layout choices of the video stage, with no widgets in them.
library;

import 'dart:math' as math;
import 'dart:ui' show Size;

/// Participant count from which the grid pages instead of shrinking tiles.
const int stagePagedMinCount = 5;

/// A stage narrower than this is narrow: the rail moves below it.
const double stageNarrowWidth = 600;

/// A landscape stage too short for two rows of this height pages one row.
const double stageMinRowHeight = 160;

/// The gap between tiles.
const double stageGap = 8;

/// The smallest share of its track that a scroll thumb takes.
const double stageThumbMin = 0.18;

/// How the grid arranges its tiles.
enum StageGridShape {
  single,
  pairStacked,
  pairSide,
  quad,
  pagedVertical,
  pagedHorizontal,
  pagedStrip,
}

bool stageIsPortrait(Size size) => size.width < size.height;

bool stageIsNarrow(Size size) => size.width < stageNarrowWidth;

/// Whether the rail stands beside the stage, not below it.
bool stageRailAtSide(Size size) =>
    !stageIsPortrait(size) && !stageIsNarrow(size);

/// Up to four tiles fill the stage; from five the grid pages.
StageGridShape stageGridShape(int count, Size size) {
  if (count <= 1) return StageGridShape.single;
  if (count == 2) {
    return stageIsPortrait(size)
        ? StageGridShape.pairStacked
        : StageGridShape.pairSide;
  }
  if (count < stagePagedMinCount) return StageGridShape.quad;
  if (stageIsPortrait(size)) return StageGridShape.pagedVertical;
  return size.height < 2 * stageMinRowHeight + stageGap
      ? StageGridShape.pagedStrip
      : StageGridShape.pagedHorizontal;
}

/// The fields the choices read from a participant.
typedef StageEntry = ({String id, bool speaking, bool screenShare, bool local});

/// The first remote participant speaking now, else the previous speaker while
/// still in the call. The viewer and shared screens never qualify.
String? nextActiveSpeaker(String? previous, List<StageEntry> entries) {
  bool qualifies(StageEntry e) => !e.local && !e.screenShare;
  for (final e in entries) {
    if (e.speaking && qualifies(e)) return e.id;
  }
  return entries.any((e) => e.id == previous && qualifies(e)) ? previous : null;
}

/// Who takes the stage, or null for the grid: the pinned participant, else a
/// shared screen, else the speaker (when [followSpeaker] or [alwaysStage]),
/// else with [alwaysStage] the first remote participant.
String? stageFocus(
  List<StageEntry> entries, {
  required bool alwaysStage,
  required bool followSpeaker,
  String? pinned,
  String? speaker,
}) {
  if (entries.isEmpty) return null;
  bool present(String? id) => entries.any((e) => e.id == id);
  if (present(pinned)) return pinned;
  for (final e in entries) {
    if (e.screenShare) return e.id;
  }
  if ((followSpeaker || alwaysStage) && present(speaker)) return speaker;
  if (!alwaysStage) return null;
  return entries.firstWhere((e) => !e.local, orElse: () => entries.first).id;
}

/// The scroll thumb of content [content] long seen through [viewport], both as
/// shares of the track, or null where everything fits.
({double offset, double size, bool back, bool forward})? stageScrollThumb(
  double position,
  double viewport,
  double content,
) {
  if (viewport <= 0 || content <= viewport + 1) return null;
  final size = math.max(stageThumbMin, viewport / content);
  final max = content - viewport;
  final at = position.clamp(0.0, max);
  return (
    offset: at / max * (1 - size),
    size: size,
    back: at > 1,
    forward: at < max - 1,
  );
}

/// How many lines of tiles one press of a scroll button goes on: those that are
/// whole in view, so that nobody is passed over.
///
/// [step] is from the start of one line to the start of the next, of which [gap]
/// is empty.
int stagePage(double viewport, double step, double gap) =>
    // A little more than is there, for sums that end just below a whole.
    math.max(1, (viewport + gap + 0.01) ~/ step);
