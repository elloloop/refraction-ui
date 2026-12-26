import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui_media/src/internal/video_stage_logic.dart';

StageEntry entry(
  String id, {
  bool speaking = false,
  bool screenShare = false,
  bool local = false,
}) => (id: id, speaking: speaking, screenShare: screenShare, local: local);

void main() {
  test('shapes the grid by count and shape of the stage', () {
    const wide = Size(1000, 600);
    const tall = Size(400, 800);
    expect(stageGridShape(1, wide), StageGridShape.single);
    expect(stageGridShape(2, wide), StageGridShape.pairSide);
    expect(stageGridShape(2, tall), StageGridShape.pairStacked);
    expect(stageGridShape(4, tall), StageGridShape.quad);
    expect(stageGridShape(5, tall), StageGridShape.pagedVertical);
    expect(stageGridShape(5, wide), StageGridShape.pagedHorizontal);
    expect(stageGridShape(5, const Size(800, 327)), StageGridShape.pagedStrip);
  });

  test('puts the rail beside only a wide landscape stage', () {
    expect(stageRailAtSide(const Size(900, 500)), isTrue);
    expect(stageRailAtSide(const Size(599, 500)), isFalse);
    expect(stageRailAtSide(const Size(700, 900)), isFalse);
  });

  test('keeps the last remote speaker while still in the call', () {
    final entries = [
      entry('me', speaking: true, local: true),
      entry('a'),
      entry('b', speaking: true),
    ];
    expect(nextActiveSpeaker(null, entries), 'b');
    expect(nextActiveSpeaker('a', [entry('a'), entry('b')]), 'a');
    expect(nextActiveSpeaker('gone', [entry('a')]), isNull);
    expect(nextActiveSpeaker('me', [entry('me', local: true)]), isNull);
  });

  test('chooses the pinned, then a screen, then the speaker', () {
    final entries = [
      entry('me', local: true),
      entry('a'),
      entry('s', screenShare: true),
    ];
    String? focus({
      bool always = false,
      bool follow = false,
      String? pinned,
      String? speaker,
      List<StageEntry>? of,
    }) => stageFocus(
      of ?? entries,
      alwaysStage: always,
      followSpeaker: follow,
      pinned: pinned,
      speaker: speaker,
    );
    final plain = entries.take(2).toList();

    expect(focus(of: []), isNull);
    expect(focus(pinned: 'a'), 'a');
    expect(focus(pinned: 'gone'), 's');
    expect(focus(of: plain, speaker: 'a'), isNull);
    expect(focus(of: plain, speaker: 'a', follow: true), 'a');
    expect(focus(of: plain, always: true), 'a');
    expect(focus(of: [entries.first], always: true), 'me');
  });

  test('sizes the scroll thumb, and has none where everything fits', () {
    expect(stageScrollThumb(0, 0, 100), isNull);
    expect(stageScrollThumb(0, 100, 101), isNull);
    expect(stageScrollThumb(0, 100, 200), (
      offset: 0.0,
      size: 0.5,
      back: false,
      forward: true,
    ));
    expect(stageScrollThumb(500, 100, 200), (
      offset: 0.5,
      size: 0.5,
      back: true,
      forward: false,
    ));
    expect(stageScrollThumb(0, 100, 10000)!.size, stageThumbMin);
  });

  test('goes on by the lines that are whole in view', () {
    // Two halves with the gap between them fill the view.
    expect(stagePage(760, 384, 8), 2);
    expect(stagePage(332.8, 113.6, 8), 3);
    // Two and two thirds: the third comes to the start.
    expect(stagePage(400, 150, 8), 2);
    expect(stagePage(100, 150, 8), 1);
  });
}
